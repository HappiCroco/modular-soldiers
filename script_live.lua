-- =========================================================
-- MODULAR SOLDIERS: LIVE SOLDIERS
-- A soldier whose folder holds parts.svg is drawn from that drawing, not from pictures of it. Every piece is
-- worked out at the size and the angle it is seen at, so nothing gets soft when it turns, and a limb is one
-- piece of cloth: one outline runs from the shoulder over the bent elbow to the cuff, the shading follows it,
-- and folds, seams and stripes go round the corner with it.
--
-- script_svg.lua reads and draws the file. script_rig.lua says where a piece goes and calls:
--   soldierLive.draw(p)      a piece at the place LOVE's own transform says
--   soldierLive.limb(o)      two halves, bent at their joint
--   soldierLive.plate(...)   half a limb in armour, which keeps its shape
-- docs/live-soldiers.md is the guide.
-- =========================================================
local L = {}
soldierLive = L
local V, lg = soldierSvg, love.graphics
local min, max, floor, ceil, abs, sqrt = math.min, math.max, math.floor, math.ceil, math.abs, math.sqrt
local function smooth(x, a, b) local t = max(0, min(1, (x - a) / (b - a))) return t * t * (3 - 2 * t) end

-- ---------------------------------------------------------
-- Pieces
-- ---------------------------------------------------------
-- A piece of the sheet out of its drawing. box: its numbers in parts.lua. Whoever asks for its picture (the engine's
-- older ways to draw, the editor's lists) gets one of the size a sheet would have.
function L.piece(drawn, box, detail)
    local p = { live = V.piece(drawn.text), name = drawn.name, ax = box[5], ay = box[6], bx = box[7], by = box[8], w = box[3], h = box[4],
        angle = box.angle, mirrored = box.mirrored, state = box.state, completeCrouch = box.completeCrouch == true,
        -- on the group of a limb's upper half: how strong the folds in its crook are, and how pointed its elbow or knee (1: as usual)
        folds = tonumber(drawn.at and drawn.at["data-folds"]), point = tonumber(drawn.at and drawn.at["data-point"]),
        squeeze = tonumber(drawn.at and drawn.at["data-squeeze"]),
        -- "333333" or "333333 1.8": the fold in its crook is one line in that colour and width, as men drawn in ink have it
        crease = drawn.at and drawn.at["data-crease"] }
    if #p.live == 0 then return nil end
    return setmetatable(p, { __index = function(t, k)
        if k ~= "image" and k ~= "edges" and k ~= "pivot" then return nil end
        local pixels = L.pixels(t, detail)
        t.image = lg.newImage(pixels, { dpiscale = detail })
        t.edges = (box[7] or t.name and t.name:find("^hand")) and soldierLive.edgesOf(pixels, box, detail) or false
        t.pivot = { pixels:getPixel(max(0, min(pixels:getWidth() - 1, floor(box[5] * detail))), max(0, min(pixels:getHeight() - 1, floor(box[6] * detail)))) }
        return rawget(t, k)
    end })
end

-- The piece alone, in its box, as a sheet has it.
function L.pixels(p, detail, values)
    V.live(values, p.own)
    local C = V.canvas(-p.ax, -p.ay, p.w, p.h, detail)
    V.draw(C, p.live)
    return V.pixels(C)
end

-- Set to a function(piece) -> { r, g, b }, every piece is drawn in one colour: the editor finds out so which lies where.
L.flat = nil
local function flat(p) return L.flat and L.flat(p) or nil end

-- What the live values of the piece being drawn are; the rig sets what it knows about the whole man.
L.man = {}
local function values(more)
    local out = {}
    for name in pairs(V.REST) do out[name] = more and more[name] or L.man[name] end
    return out
end
local function valuesKey(tree, v)
    if not tree.alive then return "" end
    local out = {}
    for name in pairs(V.REST) do out[#out + 1] = name .. ("%.1f"):format(v[name] or V.REST[name]) end
    table.sort(out)
    return table.concat(out, " ")
end

-- Pictures that are drawn already. A pose being changed redraws one arm and takes the rest from here.
local kept, count, turnNow = {}, 0, 0
L.KEEP = 220
local function keep(key, made)
    turnNow = turnNow + 1
    local it = kept[key]
    if not it then
        it = made()
        kept[key] = it
        count = count + 1
        if count > L.KEEP then -- the older half goes
            local old = {}
            for k, v in pairs(kept) do old[#old + 1] = { k, v.used or turnNow } end
            table.sort(old, function(a, b) return a[2] < b[2] end)
            for i = 1, floor(#old / 2) do
                local gone = kept[old[i][1]]
                if gone ~= it then
                    for _, image in pairs(gone.images or {}) do if image then image[1]:release() end end
                    kept[old[i][1]] = nil
                    count = count - 1
                end
            end
        end
    end
    it.used = turnNow
    return it
end
function L.forget()
    for _, it in pairs(kept) do for _, image in pairs(it.images or {}) do if image then image[1]:release() end end end
    kept, count = {}, 0
end

-- From the units of the drawing to the pixels that are drawn on; and how many of them a unit has.
local function onScreen()
    local target = lg.getCanvas()
    local k = target and target:getDPIScale() or lg.getDPIScale()
    local x, y = lg.transformPoint(0, 0)
    local x1, y1 = lg.transformPoint(1, 0)
    local x2, y2 = lg.transformPoint(0, 1)
    local m = { (x1 - x) * k, (y1 - y) * k, (x2 - x) * k, (y2 - y) * k, x * k, y * k }
    return m, sqrt(abs(m[1] * m[4] - m[2] * m[3])), k
end
-- Whole pixels are left out, so that a man who only moves is not drawn anew.
local function settle(m)
    local ix, iy = floor(m[5]), floor(m[6])
    m[5], m[6] = floor((m[5] - ix) * 4 + 0.5) / 4, floor((m[6] - iy) * 4 + 0.5) / 4
    return ix, iy
end
local function show(image, ix, iy, k)
    if not image then return end
    lg.push()
    lg.origin()
    lg.setColor(1, 1, 1, 1)
    lg.draw(image[1], (ix + image[2]) / k, (iy + image[3]) / k, 0, 1 / k, 1 / k)
    lg.pop()
end
local function picture(C)
    -- without a dpiscale: LOVE rounds a picture's size to whole units, and one of 61 pixels at 2 would be stretched to 62
    local image = lg.newImage(V.pixels(C), { dpiscale = 1 })
    image:setFilter("nearest", "nearest") -- its pixels are the ones it is drawn on
    return { image, C.x, C.y }
end
local function matKey(m) return ("%.3f %.3f %.3f %.3f %.2f %.2f"):format(m[1], m[2], m[3], m[4], m[5], m[6]) end
local ids, nextId = setmetatable({}, { __mode = "k" }), 0
local function idOf(tree)
    if not ids[tree] then nextId = nextId + 1 ids[tree] = nextId end
    return ids[tree]
end

-- Draws a piece where LOVE's transform puts it. warp: { key, f(x, y) } changes its own points first (a boot at another angle).
function L.draw(p, more, warp)
    local m, q, k = onScreen()
    if q < 0.01 then return end
    local ix, iy = settle(m)
    local v = values(more)
    v.turn = math.deg(math.atan2(m[2], m[1]))
    local tree = p.live
    local plain = flat(p)
    local key = (plain and "flat " .. table.concat(plain, " ") or "") .. idOf(tree) .. " " .. matKey(m) .. k .. (warp and warp.key or "") .. valuesKey(tree, v) .. (p.values or "")
    local it = keep(key, function()
        V.live(v, p.own)
        local x0, y0, x1, y1 = V.bounds(tree)
        local a0, b0, a1, b1 = 1e9, 1e9, -1e9, -1e9
        for i = 0, warp and 24 or 3 do
            local x, y = i % 2 == 0 and x0 or x1, i < 2 and y0 or y1
            if warp then x, y = warp.f(x0 + (x1 - x0) * (i % 5) / 4, y0 + (y1 - y0) * floor(i / 5) / 4) end
            local a, b = m[1] * x + m[3] * y + m[5], m[2] * x + m[4] * y + m[6]
            a0, b0, a1, b1 = min(a0, a), min(b0, b), max(a1, a), max(b1, b)
        end
        a0, b0 = floor(a0) - 1, floor(b0) - 1
        local C = V.canvas(a0, b0, ceil(a1) + 1 - a0, ceil(b1) + 1 - b0, 1)
        if warp then
            V.draw(C, tree, { q, 0, 0, q, 0, 0 }, { flat = plain, bend = function(x, y)
                x, y = warp.f(x / q, y / q)
                return m[1] * x + m[3] * y + m[5], m[2] * x + m[4] * y + m[6]
            end, unbend = function(x, y)
                local det = m[1] * m[4] - m[2] * m[3]
                x, y = x - m[5], y - m[6]
                x, y = warp.back((m[4] * x - m[3] * y) / det, (m[1] * y - m[2] * x) / det)
                return x * q, y * q
            end })
        else V.draw(C, tree, m, { flat = plain }) end
        return { images = { picture(C) } }
    end)
    show(it.images[1], ix, iy, k)
end

-- ---------------------------------------------------------
-- Limbs
-- ---------------------------------------------------------
-- The body of a half: the shape its silhouette comes from. data-body="1" names it; without that it is the first filled
-- shape that is nearly as large as the largest.
local function bodyOf(p)
    local tree = p.live
    if tree.body ~= nil then return tree.body end
    local found, most = {}, 0
    V.walk(tree, function(path, m, half, node, d)
        local at = node.at
        if node.tag == "image" or at.fill == "none" and not at["data-body"] or #path == 0 then return end
        local runs, x0, y0, x1, y1 = V.flatten(path, m, 8), 1e9, 1e9, -1e9, -1e9
        for _, run in ipairs(runs) do for i = 1, #run, 2 do x0, y0, x1, y1 = min(x0, run[i]), min(y0, run[i + 1]), max(x1, run[i]), max(y1, run[i + 1]) end end
        local size = (x1 - x0) * (y1 - y0) * (at["data-body"] and 100 or 1)
        most = max(most, size)
        found[#found + 1] = { d = d, runs = runs, y0 = y0, y1 = y1, size = size, fill = at.fill }
    end)
    tree.body = false
    for _, f in ipairs(found) do
        if f.size > most * 0.6 then
            -- how far it reaches to both sides, every half unit
            f.rows, f.STEP = {}, 0.5
            local n = ceil((f.y1 - f.y0) / f.STEP)
            f.n = n
            for i = 0, n do
                local y = max(f.y0 + 0.02, min(f.y1 - 0.02, f.y0 + i * f.STEP))
                local l, r
                for _, run in ipairs(f.runs) do
                    local px, py = run[#run - 1], run[#run]
                    for j = 1, #run, 2 do
                        local qx, qy = run[j], run[j + 1]
                        if (py <= y) ~= (qy <= y) then
                            local x = px + (qx - px) * (y - py) / (qy - py)
                            l, r = min(l or x, x), max(r or x, x)
                        end
                        px, py = qx, qy
                    end
                end
                f.rows[i] = { l or 0, r or 0 }
            end
            f.runs = nil
            tree.body = f
            break
        end
    end
    return tree.body
end
-- side: 1 to +x, -1 to -x; how far the body reaches there in row y
local function reach(body, side, y)
    local i = max(0, min(body.n, (y - body.y0) / body.STEP))
    local a, b = body.rows[floor(i)], body.rows[min(body.n, floor(i) + 1)]
    local n = side > 0 and 2 or 1
    return (a[n] + (b[n] - a[n]) * (i % 1)) * side
end

function L.canBend(upper, lower)
    return upper and lower and rawget(upper, "live") and rawget(lower, "live") and upper.by and lower.by and bodyOf(upper) and bodyOf(lower) and true or false
end

L.PRESSED = 6 -- units: a slit in the crook of a tightly folded limb that is no wider at its mouth is closed

-- Where cloth is pressed together no slit is left open. points: the edge of a limb on the side of the crook, the first `upper` of them on
-- its near half; way: 1 or -1, the sense in which the limb lies to them. Leaves out what lies behind the best place to close it.
local function pressed(points, upper, way, wide)
    local n, sum = #points, { 0 }
    for i = 2, n do sum[i] = sum[i - 1] + points[i - 1][1] * points[i][2] - points[i][1] * points[i - 1][2] end
    local most, from, to = 0.01, nil, nil
    for i = 1, upper do
        local a = points[i]
        for j = upper + 1, n do
            local b = points[j]
            if (b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2 < wide * wide then
                local open = (sum[j] - sum[i] + b[1] * a[2] - a[1] * b[2]) * way
                if open > most then most, from, to = open, i, j end
            end
        end
    end
    if not from then return points end
    local out = {}
    for i = 1, from do out[i] = points[i] end
    for j = to, n do out[#out + 1] = points[j] end
    return out
end

L.HEM = 4 -- units: so much of a sleeve goes along with the hand
L.BLEND = 7 -- units on both sides of the joint in which two halves take the same width

-- Two halves on one line that turns at a joint. o:
--   from, joint, to     points of the pose
--   far, near           { p, mirror, toLine(y) -> l, toRow(l) -> y, scale(l) }: l runs along the limb, 0 at the joint
--   first, last         where on that line it begins and ends
--   cap                 it begins in a round, for a shoulder or a hip
--   soft                over how many units one half goes over into the other
--   straight            it has no joint: no elbow, no folds
--   hem                 how far the hand is turned against the forearm, in radians: the end of the sleeve goes half of the way with it
local function build(o, m, q, k, v)
    local J = o.joint
    local ux, uy, wx, wy = J[1] - o.from[1], J[2] - o.from[2], o.to[1] - J[1], o.to[2] - J[2]
    local la, lb = max(0.01, sqrt(ux * ux + uy * uy)), max(0.01, sqrt(wx * wx + wy * wy))
    ux, uy, wx, wy = ux / la, uy / la, wx / lb, wy / lb
    local turn = math.acos(max(-1, min(1, ux * wx + uy * wy)))
    local way = ux * wy - uy * wx >= 0 and 1 or -1 -- which way it turns on the screen
    local inner = -way -- the side of the limb where the crook is
    local acrossX, acrossY = ux + wx, uy + wy -- over the line where the halves meet, towards the far one
    local n = sqrt(acrossX * acrossX + acrossY * acrossY)
    if n < 0.02 then acrossX, acrossY = -uy * way, ux * way else acrossX, acrossY = acrossX / n, acrossY / n end
    local crookX, crookY = acrossY * inner, -acrossX * inner -- along that line, into the crook
    local bodyU, bodyL = bodyOf(o.near.p), bodyOf(o.far.p)

    local function own(half, body, side, y) return max(0.05, reach(body, half.mirror and -side or side, y)) end
    local atJoint, offU, offL = {}, {}, {}
    for side = -1, 1, 2 do
        local a = own(o.near, bodyU, side, o.near.toRow(0)) * o.near.scale(0)
        local b = own(o.far, bodyL, side, o.far.toRow(0)) * o.far.scale(0)
        atJoint[side] = (a + b) / 2
        offU[side], offL[side] = atJoint[side] - a, atJoint[side] - b
    end
    local radius = (atJoint[1] + atJoint[-1]) / 2
    local blend = o.blend or L.BLEND
    -- how wide the limb is at l, on one side
    local function wide(side, l)
        local s = max(0, 1 - abs(l) / blend)
        s = s * s * (3 - 2 * s)
        if l <= 0 then return own(o.near, bodyU, side, o.near.toRow(l)) * o.near.scale(l) + offU[side] * s end
        return own(o.far, bodyL, side, o.far.toRow(l)) * o.far.scale(l) + offL[side] * s
    end

    local bent = o.straight and 0 or smooth(turn, 0.45, 1.3)
    local bow = o.straight and 0 or max(2.5, min(8, radius * turn * 0.6, la * 0.45, lb * 0.45)) -- units before and after the joint that go round it
    local start = math.atan2(uy, ux)
    local half = max(0.15, math.cos(turn / 2))
    local sharp = smooth(turn, 1.9, 2.8)
    -- from the straight limb (t across, l along) to the pose. The outside goes round the joint like cloth over an elbow, a
    -- little pointed; on the inside both halves run on until they meet, and what is too much gathers in the crook.
    local hem = (o.hem or 0) / 2
    local hemX, hemY = wx * math.cos(hem) - wy * math.sin(hem), wx * math.sin(hem) + wy * math.cos(hem) -- where the sleeve's end faces
    local function straight(t, l)
        local dx, dy = ux, uy
        if l > 0 then dx, dy = wx, wy end
        if turn < 0.01 then return J[1] + dx * l + dy * t, J[2] + dy * l - dx * t end
        local into = t * inner
        local m_ = smooth(into, 0, 0.5 * radius)
        local fx, fy, rx, ry
        if m_ < 1 then
            if abs(l) < bow then
                local s = (l + bow) / (2 * bow)
                s = s * s * (3 - 2 * s)
                local a = start + way * turn * s
                local c, sn = math.cos(a), math.sin(a)
                local t_ = t
                if into < 0 then t_ = t * (1 + soldierRig.JOINT_POINT * (o.near.p.point or 1) * bent * (1 - (l / bow) ^ 2) ^ 2) end
                fx, fy = J[1] + c * l + sn * t_, J[2] + sn * l - c * t_
            else fx, fy = J[1] + dx * l + dy * t, J[2] + dy * l - dx * t end
        end
        if m_ > 0 then
            rx, ry = dx * l + dy * t, dy * l - dx * t
            local over = rx * acrossX + ry * acrossY + 0.45 * radius * sharp * smooth(into, 0, radius) -- folded further, the far half lies on the near one
            if l <= 0 and over > 0 or l > 0 and over < 0 then
                local back = over / half
                if l <= 0 then back = min(back, la + l) else back = max(back, l - lb) end
                rx, ry = rx - dx * back, ry - dy * back
            end
            rx, ry = rx + J[1], ry + J[2]
        end
        if m_ >= 1 then return rx, ry elseif m_ <= 0 then return fx, fy end
        return fx + (rx - fx) * m_, fy + (ry - fy) * m_
    end
    local function place(t, l)
        local x, y = straight(t, l)
        if hem == 0 or l <= lb - L.HEM then return x, y end
        local a = hem * smooth(l, lb - L.HEM, lb + 1)
        local c, s = math.cos(a), math.sin(a)
        x, y = x - o.to[1], y - o.to[2]
        return o.to[1] + c * x - s * y, o.to[2] + s * x + c * y
    end
    local function toPixel(x, y) return m[1] * x + m[3] * y + m[5], m[2] * x + m[4] * y + m[6] end

    -- the outline: down one side, round the end, up the other
    local line = { closed = true }
    local boxU, boxL = { 1e9, 1e9, -1e9, -1e9 }, { 1e9, 1e9, -1e9, -1e9 }
    local rows = {}
    if o.cap then
        local r = (wide(1, o.first) + wide(-1, o.first)) / 2
        for i = 0, 8 do local a = math.pi / 2 * (1 - i / 8) rows[#rows + 1] = { o.first - r * math.sin(a), math.cos(a) } end
    end
    local l = o.first
    while l < o.last do
        rows[#rows + 1] = { l, 1 }
        l = l + ((abs(l) < bow + 1 or l > o.last - 2 or hem ~= 0 and l > lb - L.HEM - 1 or l < o.first + 2) and 0.35 or 0.9)
    end
    rows[#rows + 1] = { o.last, 1 }
    local function point(side, row)
        local at = max(o.first, row[1])
        local x, y = place(side * wide(side, at) * row[2], row[1])
        x, y = toPixel(x, y)
        for _, box in ipairs({ row[1] <= 4 and boxU or false, row[1] >= -4 and boxL or false }) do
            if box then box[1], box[2], box[3], box[4] = min(box[1], x), min(box[2], y), max(box[3], x), max(box[4], y) end
        end
        return { x, y }
    end
    local sides, upper = { {}, {} }, 0
    for i = 1, #rows do
        sides[1][i], sides[2][i] = point(1, rows[i]), point(-1, rows[i])
        if rows[i][1] <= 0 then upper = i end
    end
    if sharp > 0 and not o.straight then
        local s = inner > 0 and 1 or 2
        sides[s] = pressed(sides[s], upper, (m[1] * m[4] - m[2] * m[3] > 0 and 1 or -1) * -inner, L.PRESSED * min(1, sharp * 4) * q)
    end
    line.x, line.y = sides[1][1][1], sides[1][1][2]
    for i = 2, #sides[1] do line[#line + 1] = sides[1][i] end
    for i = #sides[2], 1, -1 do line[#line + 1] = sides[2][i] end
    local outline = { line, ready = true }

    -- anything that hangs over the outline (a strap's end, a pad) is drawn too
    local x0, y0 = min(boxU[1], boxL[1]), min(boxU[2], boxL[2])
    local x1, y1 = max(boxU[3], boxL[3]), max(boxU[4], boxL[4])
    local more = 4 * q
    x0, y0, x1, y1 = floor(x0 - more), floor(y0 - more), ceil(x1 + more), ceil(y1 + more)
    local C = V.canvas(x0, y0, x1 - x0, y1 - y0, 1)

    -- which half a pixel belongs to
    local det = m[1] * m[4] - m[2] * m[3]
    local function toUnit(px, py)
        px, py = px + x0 + 0.5 - m[5], py + y0 + 0.5 - m[6]
        return (m[4] * px - m[3] * py) / det, (m[1] * py - m[2] * px) / det
    end
    -- how much of the point belongs to the far half; past the end and beside that one the near half shows again
    local function farShare(x, y)
        x, y = x - J[1], y - J[2]
        local d, into = x * acrossX + y * acrossY, x * crookX + y * crookY
        d = d + 0.45 * radius * sharp * smooth(into, 0, radius)
        local soft = o.soft or 2 + (0.35 - 2) * bent * smooth(into, -0.3 * radius, 0.6 * radius)
        if d <= -soft then return 0 end
        local c = smooth(d, -soft, soft)
        if turn < 1 then return c end
        return c * (1 - smooth(abs(x * wy - y * wx), radius * 1.3 + 1, radius * 1.3 + 2)) * (1 - smooth(lb + (x - wx * lb) * hemX + (y - wy * lb) * hemY, o.last - 0.2, o.last + 0.2))
    end
    local function share(box, near) -- near: a plate that is shorter than it was drawn, whose near half would stick out past its end
        local b = { max(0, floor(box[1] - x0 - more)), max(0, floor(box[2] - y0 - more)), min(C.w, ceil(box[3] - x0 + more)), min(C.h, ceil(box[4] - y0 + more)) }
        local w = b[3] - b[1]
        local cov = {}
        for py = b[2], b[4] - 1 do
            for px = b[1], b[3] - 1 do
                local x, y = toUnit(px, py)
                cov[(py - b[2]) * w + px - b[1]] = near and ((x - J[1]) * acrossX + (y - J[2]) * acrossY < o.soft + 0.5 and 1 or 0) or not near and farShare(x, y) or 0
            end
        end
        b.v = cov
        return b
    end

    local shared = {}
    local function draw(C, half, body, isFar, clip)
        v.turn = math.deg(isFar and math.atan2(wy, wx) or start) - 90
        v.cut = half.cut or 0
        V.live(v)
        V.draw(C, half.p.live, { q, 0, 0, q, 0, 0 }, {
            clip = clip, swap = { [body.d] = outline }, last = shared, flat = flat(half.p),
            bend = function(x, y)
                x, y = x / q, y / q
                if half.mirror then x = -x end
                local l_ = half.toLine(y)
                local side = x >= 0 and 1 or -1
                local at = isFar and max(0.01, l_) or min(0, l_)
                local wants = wide(side, max(o.first, min(o.last, at)))
                local has = own(half, body, side, o.cap and not isFar and max(y, half.toRow(o.first)) or y) -- the round of the shoulder stays round
                return toPixel(place(x * max(0.6, min(1.7, wants / max(0.5, has))), l_))
            end,
            unbend = function(px, py) -- a picture on a sleeve stays flat on its half
                local x, y = toUnit(px - x0 - 0.5, py - y0 - 0.5)
                x, y = x - J[1], y - J[2]
                local dx, dy = ux, uy
                if isFar then dx, dy = wx, wy end
                local l_, t = x * dx + y * dy, x * dy - y * dx
                return (half.mirror and -t or t) * q, half.toRow(l_) * q
            end,
        })
    end
    draw(C, o.near, bodyU, false, o.straight and share(boxU, true) or nil)
    -- the far half by itself first and then over the near one: shape by shape, what lies lowest on it would show where they go over into each other
    local part, whole, D = share(boxL), {}, V.canvas(C.x, C.y, C.w, C.h, 1)
    for i, c in pairs(part.v) do whole[i] = c > 0 and 1 or 0 end
    draw(D, o.far, bodyL, true, { part[1], part[2], part[3], part[4], v = whole })
    for py = part[2], part[4] - 1 do
        local from = (py - part[2]) * (part[3] - part[1]) - part[1]
        for px = part[1], part[3] - 1 do
            local c, i = part.v[from + px], py * C.w + px
            if c > 0 and D.a[i] > 0 then
                local under = 1 - D.a[i] * c
                C.r[i], C.g[i], C.b[i], C.a[i] = D.r[i] * c + C.r[i] * under, D.g[i] * c + C.g[i] * under, D.b[i] * c + C.b[i] * under, D.a[i] * c + C.a[i] * under
            end
        end
    end

    -- the crook: the line where the halves press on each other, and two folds that run out of it
    local strong = bent * soldierRig.JOINT_FOLD * (o.near.p.folds or 1)
    if strong > 0.02 and not L.flat then
        local out = min(radius / max(0.2, math.cos(turn / 2)), radius * 1.5)
        local function at(into, over) -- into the crook, over the line
            return ("%.2f %.2f"):format(J[1] + crookX * into + acrossX * over, J[2] + crookY * into + acrossY * over)
        end
        local shift = -0.45 * radius * sharp
        local text = { ('<defs><filter id="s"><feGaussianBlur stdDeviation=".25"/></filter><filter id="w"><feGaussianBlur stdDeviation=".9"/></filter></defs>'
            .. '<path d="M%sL%sL%sZ" fill="#000" opacity="%.3f" filter="url(#w)"/><path d="M%sL%sL%sZ" fill="#000" opacity="%.3f" filter="url(#s)"/>'
            .. '<path d="M%sL%s" fill="none" stroke="#fff" stroke-width=".9" opacity="%.3f" filter="url(#s)"/>'):format(
            at(out + 1, shift - 3.2), at(-0.1 * radius, -0.4), at(out + 1, shift + 0.4), 0.3 * strong,
            at(out + 1, shift - 0.8), at(-0.15 * radius, 0), at(out + 1, shift + 0.7), 0.62 * strong,
            at(out, shift + 1.6), at(0.35 * radius, 1.1), 0.12 * strong) }
        for side = -1, 1, 2 do
            local c, s = math.cos(0.62), math.sin(0.62) * side
            local wayX, wayY = -(crookX * c - crookY * s), -(crookX * s + crookY * c)
            local function along(f, off) -- f units out of the corner, off to its side; it curves like a fold of cloth
                off = off - 0.035 * f * f * side
                return ("%.2f %.2f"):format(J[1] + crookX * out + wayX * f + wayY * off, J[2] + crookY * out + wayY * f - wayX * off)
            end
            local far = radius * 1.5
            text[#text + 1] = ('<path d="M%sQ%s %sQ%s %sZ" fill="#000" opacity="%.3f" filter="url(#s)"/><path d="M%sQ%s %s" fill="none" stroke="#fff" stroke-width=".6" opacity="%.3f" filter="url(#s)"/>'):format(
                along(0, 0), along(far * 0.5, 0.95), along(far, 0), along(far * 0.5, -0.55), along(0, 0), 0.4 * strong,
                along(1.5, 1.1), along(far * 0.5, 1.35), along(far * 0.85, 1), 0.12 * strong)
        end
        local shape = V.piece('<defs><clipPath id="limb"><path d="limb"/></clipPath></defs><g clip-path="url(#limb)">' .. table.concat(text) .. "</g>")
        V.draw(C, shape, m, { swap = { limb = outline }, last = shared })
    end

    -- the same as a line of ink: from the crook across the elbow, bowed towards the shoulder, longer the more it is bent
    local ink, thick = (o.near.p.crease or ""):match("^#?(%x%x%x%x%x%x)%s*([%d.]*)")
    if ink and bent > 0.02 and not L.flat then
        local out = min(radius / max(0.2, math.cos(turn / 2)), radius * 1.5)
        local function at(into, over) return ("%.2f %.2f"):format(J[1] + crookX * into + acrossX * over, J[2] + crookY * into + acrossY * over) end
        local shift, deep = -0.45 * radius * sharp, radius * (0.7 - 1.05 * bent)
        thick = tonumber(thick) or soldierRig.LINE
        V.draw(C, V.piece(('<defs><clipPath id="limb"><path d="limb"/></clipPath></defs><g clip-path="url(#limb)"><path d="M%sQ%s %s" fill="none" stroke="#%s" stroke-width="%.2f" stroke-linecap="round"/></g>'):format(
            at(out + 1, shift), at((out + deep) * 0.5, shift * 0.6 - 0.12 * radius), at(deep, -0.42 * radius * bent), ink, thick)), m, { swap = { limb = outline }, last = shared })
    end

    return { C = C, x0 = x0, y0 = y0, J = J, u = { ux, uy }, w = { wx, wy }, hem = { hemX, hemY }, la = la, lb = lb, radius = radius, turn = turn,
        root = (wide(1, o.first) + wide(-1, o.first)) / 2, toUnit = toUnit, farShare = farShare, images = {}, outline = outline, k = k }
end

-- A canvas's part with f(x, y) -> how much of a pixel shows, how dark it gets
local function masked(it, box, f)
    local C, w, h = it.C, box[3] - box[1], box[4] - box[2]
    if w <= 0 or h <= 0 then return false end
    local out = { x = C.x + box[1], y = C.y + box[2], k = 1, w = w, h = h, r = {}, g = {}, b = {}, a = {} }
    for y = 0, h - 1 do
        local from = (y + box[2]) * C.w + box[1]
        for x = 0, w - 1 do
            local i, j = y * w + x, from + x
            local a = C.a[j]
            local c, dark = 0, 0
            if a > 0 then c, dark = f(it.toUnit(x + box[1], y + box[2])) end
            local s = c * (1 - (dark or 0))
            out.r[i], out.g[i], out.b[i], out.a[i] = C.r[j] * s, C.g[j] * s, C.b[j] * s, a * c
        end
    end
    return picture(out)
end

local function halfKey(h)
    local plain = flat(h.p)
    return idOf(h.p.live) .. (h.mirror and "m" or "") .. (h.p.folds or "") .. "," .. (h.p.point or "") .. "," .. (h.p.squeeze or "") .. (h.p.crease or "") .. (plain and table.concat(plain, " ") or "")
end
-- Draws a limb, or a part of it. only = "end": the rim of its cuff, "lower": the far half. grown: with the seam where a sleeve is sewn on, and what
-- is inside of it left to the torso; "over": the forearm shows there too.
local function limb(o, key, more)
    local m, q, k = onScreen()
    if q < 0.01 then return end
    local ix, iy = settle(m)
    local v = values(more)
    local J, A, B = o.joint, o.from, o.to
    key = ("%s %s %s %.2f %.2f %.2f %.2f %.2f %.2f %.2f %s"):format(key, halfKey(o.near), halfKey(o.far), A[1], A[2], J[1], J[2], B[1], B[2], o.hem or 0, matKey(m)) .. k
        .. valuesKey(o.near.p.live, v) .. valuesKey(o.far.p.live, v)
    local it = keep(key, function() return build(o, m, q, k, v) end)
    local out = o.outward or it.u
    local what = o.only or o.grown and ("grown %s %.2f %.2f"):format(tostring(o.grown), out[1], out[2]) or "whole"
    if it.images[what] == nil then
        if what == "whole" then it.images.whole = picture(it.C)
        elseif what == "lower" then it.images.lower = masked(it, { 0, 0, it.C.w, it.C.h }, it.farShare)
        elseif what == "end" then
            local w = it.hem
            local bx, by = B[1] - w[1] * 0.6, B[2] - w[2] * 0.6
            local px, py = m[1] * bx + m[3] * by + m[5] - it.x0, m[2] * bx + m[4] * by + m[6] - it.y0
            local r = 14 * q
            it.images["end"] = masked(it, { max(0, floor(px - r)), max(0, floor(py - r)), min(it.C.w, ceil(px + r)), min(it.C.h, ceil(py + r)) }, function(x, y)
                return smooth((x - bx) * w[1] + (y - by) * w[2], -0.25, 0.25) * it.farShare(x, y)
            end)
        else
            local u, r, seam = it.u, it.root, soldierRig.JOINT_SEAM * min(1, o.near.p.folds or 1)
            it.images[what] = masked(it, { 0, 0, it.C.w, it.C.h }, function(x, y)
                local sx, sy = x - A[1], y - A[2]
                local e = sx * out[1] + sy * out[2]
                local rx, ry = sx - out[1] * e, sy - out[2] * e
                e = e + 1 + 0.035 * min(49, rx * rx + ry * ry)
                local f = sx * u[1] + sy * u[2] - r * 0.6
                local g = max(e, f)
                local near = max(0, 3 - abs(e - f))
                g = g + 0.25 * near * near / 3
                local c, dark = smooth(g, 0, 3), g > 0 and g < 5 and seam * math.exp(-(g - 1.8) ^ 2 / 0.2025) or 0
                if c < 1 then -- his hand lies over him, and so does the cuff it comes out of
                    local free = it.farShare(x, y)
                    if o.grown ~= "over" then free = free * smooth((x - J[1]) * it.w[1] + (y - J[2]) * it.w[2], it.lb - 9, it.lb - 5) end
                    c, dark = max(c, free), dark * (1 - free)
                end
                return c, dark
            end)
        end
    end
    show(it.images[what] or nil, ix, iy, k)
end

-- Two painted halves that bend at a joint. The same words as script_rig.lua's limbHalves.
function L.limb(o)
    local A, J, B = o.from, o.joint, o.to
    local la, lb = max(0.01, sqrt((J[1] - A[1]) ^ 2 + (J[2] - A[2]) ^ 2)), max(0.01, sqrt((B[1] - J[1]) ^ 2 + (B[2] - J[2]) ^ 2))
    local function halfOf(p, mirror, length, widths, far)
        local P = max(1, p.by - p.ay)
        -- seen end-on it is shorter than it was drawn: pushed together a little, and the rest goes in at the end nearer to the body
        local c = max(p.squeeze or soldierRig.LIMB_SQUEEZE, min(1.15, length / P))
        local y0 = P - length / c
        local base = far and length or 0 -- where row P lies on the line
        return { p = p, mirror = mirror, P = P, cut = max(0, y0),
            toLine = function(y)
                if y > P then return base + (y - P) * (far and 1 or 0.45) end
                if y >= y0 then return base + (y - P) * c end
                if far then return base - length + (y - y0) * 0.45 end
                -- the rows that went in lie at the joint, and the round of the shoulder keeps its shape: all of a sleeve over a
                -- bare arm would stick out behind him otherwise
                return base - length + min(0, y - max(0, min(y0, 0)))
            end,
            toRow = function(l)
                l = l - base
                if l > 0 then return P + l / (far and 1 or 0.45) end
                return max(y0, P + l / c)
            end,
            scale = function(l) return widths[1] + (widths[2] - widths[1]) * max(0, min(1, 1 + (l - base) / length)) end }
    end
    local near = halfOf(o.upper, o.upperMirror, la, o.upperWidth, false)
    local far = halfOf(o.lower, o.lowerMirror, lb, o.lowerWidth, true)
    local u1, u2, w1, w2 = J[1] - A[1], J[2] - A[2], B[1] - J[1], B[2] - J[2]
    local turn = math.deg(math.acos(max(-1, min(1, (u1 * w1 + u2 * w2) / la / lb))))
    limb({ from = A, joint = J, to = B, near = near, far = far, first = -la, last = lb + bodyOf(o.lower).y1 - far.P, cap = true, grown = o.grown, only = o.only, outward = o.outward, hem = o.hem },
        ("%.2f %.2f %.2f %.2f"):format(o.upperWidth[1], o.upperWidth[2], o.lowerWidth[1], o.lowerWidth[2]),
        { bend = turn, short = 1 - min(1, la / near.P), side = o.side == "right" and -1 or 1 })
end

-- Half an arm in armour. It keeps its shape: seen end-on its two ends stay whole and the middle is left out.
function L.plate(p, from, to, mirror, near, far, side)
    local dx, dy = to[1] - from[1], to[2] - from[2]
    local length = max(1, sqrt(dx * dx + dy * dy))
    local P = max(1, p.by - p.ay)
    local c = max(0.9, length / P)
    local band = max(2, min(8, length * 0.45))
    local start = min(length - 0.5, length * 0.3 + band / 2)
    local body = bodyOf(p)
    local function scale(l) return near + (far - near) * max(0, min(1, (l + start) / length)) end
    local function halfOf(isFar)
        local zero, row = isFar and length or 0, isFar and P or 0 -- this end stays where it is
        return { p = p, mirror = mirror, scale = scale,
            toLine = function(y) local off = y - row return zero - start + ((isFar and off < 0 or not isFar and off > 0) and off * c or off) end,
            toRow = function(l) local off = l + start - zero return row + ((isFar and off < 0 or not isFar and off > 0) and off / c or off) end }
    end
    local J = { from[1] + dx * start / length, from[2] + dy * start / length }
    limb({ from = from, joint = J, to = to, near = halfOf(false), far = halfOf(true), first = body.y0 - start, last = length + body.y1 - P - start,
        soft = P * 0.9 > length and band / 2 or 0.6, blend = band, straight = true }, ("p%.2f %.2f"):format(near, far),
        { short = 1 - min(1, length / P), side = side == "right" and -1 or 1 })
end

-- ---------------------------------------------------------
-- The file
-- ---------------------------------------------------------
-- Pieces of his own beside the engine's, each a group with data-on:
--   <g id="satchel" data-on="torso" data-order="34" data-poses="upright hunched" transform="..."> ... </g>
-- data-on: torso, head, or leftArm, leftForearm, leftHand, leftThigh, leftShin and the same for right. The group's own place on
-- the sheet is the joint of that part. data-order: script_rig.lua's R.ORDER. data-line="none": no dark line round it.
-- data-values="size:1 skirt:11": numbers of its own that its sums can use, and the editor shows.
function L.extras(doc)
    local out
    for _, name in ipairs(doc.order) do
        local drawn = doc.pieces[name]
        local on = drawn.at["data-on"]
        local tree = on and V.piece(drawn.text)
        if tree and #tree > 0 then
            out = out or {}
            out[#out + 1] = { name = name, on = on, order = tonumber(drawn.at["data-order"]), poses = drawn.at["data-poses"], line = drawn.at["data-line"] ~= "none",
                piece = { live = tree, name = name, ax = 0, ay = 0, own = (V.numbers(drawn.at["data-values"])), values = drawn.at["data-values"] } }
        end
    end
    return out
end

-- The things he holds, by the names script_props.lua gives them: { mortar = piece, ... }. They are groups like a piece's,
-- drawn round the point where the pose puts them; data-line="none" leaves the dark line off.
function L.items(doc, names)
    local out
    for _, name in ipairs(names) do
        local drawn = doc.pieces[name]
        local tree = drawn and V.piece(drawn.text)
        if tree and #tree > 0 then
            out = out or {}
            out[name] = { live = tree, name = name, ax = 0, ay = 0, line = drawn.at["data-line"] ~= "none" }
        end
    end
    return out
end

-- Reads parts.svg. Returns what script_paint.lua makes pieces of: pieces by name, their order, and what can't be drawn.
function L.read(text)
    local doc = V.read(text)
    for _, name in ipairs(doc.order) do
        local drawn = doc.pieces[name]
        if doc.shared ~= "" then drawn.text = doc.shared .. drawn.text end
        for _, what in ipairs(V.piece(drawn.text).wrong) do doc.wrong[#doc.wrong + 1] = name .. ": " .. what end
    end
    return doc
end

return L
