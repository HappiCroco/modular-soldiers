-- =============================================================================
-- DRAWING: a live soldier's parts.svg, a piece at a time, beside the man it makes. Shapes are
-- dragged by their points, coloured, put over each other and added; a limb shows below bent
-- as far as it goes. svgedit.lua makes the changes, in the text itself, so a drawing that was
-- written by hand or by a script stays the way it was written wherever nobody touched it.
-- =============================================================================
local U, E, B, V = require("ui"), require("svgedit"), require("beside"), nil
local P = require("partsview")
local lg = love.graphics
local M = { id = "drawing", name = "Drawing" }

-- Kept between soldiers
local s = { reach = 3, bend = 0, lying = false, next = true, shades = true, everywhere = false, split = 0.55, pose = "idle" }
M.state = s
local cam, grid = U.camera(1, 90), {}
local doc, drag, cur
local LIMB = { upperArm = "forearm", thigh = "shin", deadUpperArm = "deadForearm", deadThigh = "deadShin" }
local ON = { { "torso", "Body" }, { "head", "Head" }, { "hips", "Hips, when he has fallen" }, { "leftArm", "Left upper arm" }, { "leftForearm", "Left forearm" }, { "leftHand", "Left hand" },
    { "rightArm", "Right upper arm" }, { "rightForearm", "Right forearm" }, { "rightHand", "Right hand" }, { "leftThigh", "Left thigh" }, { "leftShin", "Left shin" },
    { "rightThigh", "Right thigh" }, { "rightShin", "Right shin" } }
local ANGLES = { 0, 30, 60, 90, 120, 150 }

function M.use(viewer) V = viewer B.use(viewer) end
function M.open(d)
    doc, drag, cur = d, nil, nil
    cam.free, s.piece, s.thing, s.point, s.over = false, nil, nil, nil, nil
    B.open(d)
end
local function drawing() return doc.data.drawing end
local function limb(name) -- "upperArm", "Left", "forearm": the half, its side and the other half; far: it is the lower one
    local half, side = name:match("^(%a-)(Left)$")
    if not half then half, side = name:match("^(%a-)(Right)$") end
    if not half then return nil end
    if LIMB[half] then return half, side, LIMB[half] .. side, false end
    for up, low in pairs(LIMB) do if low == half then return half, side, up .. side, true end end
end
local function label(name) local at = doc.live[name] and doc.live[name].at return at and at["data-on"] and name or P.label(name) end

-- ------------------------------------------------------------------ the piece that is open
local function current()
    local p = s.piece and drawing() and drawing().pieces[s.piece]
    if not p then cur = nil return nil end
    if not cur or cur.name ~= s.piece or cur.inner ~= p.inner then
        local root = E.open(p.inner)
        cur = { name = s.piece, inner = p.inner, root = root, things = E.things(root), number = {} }
        for _, t in ipairs(cur.things) do cur.number[t.node.number] = t.node end
        if s.thing and not cur.number[s.thing] then s.thing, s.point = nil, nil end
    end
    return cur
end
local function thing() local c = current() return c and s.thing and c.number[s.thing] or nil end
local function choose(name)
    if name == s.piece then return end
    s.piece, s.thing, s.point, cam.free = name, nil, nil, false
end
M.choose = choose
local function pickAt(from) -- what begins there, or first after it
    local c = current()
    for _, t in ipairs(c.things) do if t.node.from >= from then s.thing, s.point = t.node.number, nil return end end
end
local function numbers(name) return soldierSvg.numbers(doc.live[name] and doc.live[name].at["data-values"]) end
local function put(inner, run) return doc:draw(s.piece, inner, run and run .. " " .. s.piece .. " " .. (s.thing or "")) end
local function change(edits, run) put(E.apply(current().inner, edits), run) end

-- Its shapes with where their points lie in the piece
local function shapes(node)
    if node.shapes then return node.shapes end
    node.shapes = {}
    for _, own in ipairs(E.own(node)) do
        local make = soldierSvg.SHAPES[own.tag]
        local box = own.tag == "image" and soldierSvg.SHAPES.rect(own.at)
        node.shapes[#node.shapes + 1] = { node = own, m = E.matrix(own), d = make and make(own.at) or box, path = make ~= nil, fixed = own.at["data-d"] ~= nil or box ~= false,
            full = own.parent.tag == "defs" or (own.at.fill or "") ~= "none", half = tonumber(own.at["stroke-width"]) and (own.at.stroke or "none") ~= "none" and tonumber(own.at["stroke-width"]) / 2 or 0 }
    end
    return node.shapes
end
local function runs(shape)
    shape.runs = shape.runs or shape.d and soldierSvg.flatten(soldierSvg.path(shape.d), shape.m, 8) or {}
    return shape.runs
end
local function hits(node, x, y, near)
    for _, shape in ipairs(shapes(node)) do
        local inside, best = false, 1e9
        for _, run in ipairs(runs(shape)) do
            local px, py = run[#run - 1], run[#run]
            for i = 1, #run, 2 do
                local qx, qy = run[i], run[i + 1]
                if (py <= y) ~= (qy <= y) and x < px + (qx - px) * (y - py) / (qy - py) then inside = not inside end
                if i > 1 then
                    local dx, dy = qx - px, qy - py
                    local t = math.max(0, math.min(1, ((x - px) * dx + (y - py) * dy) / math.max(1e-6, dx * dx + dy * dy)))
                    best = math.min(best, math.sqrt((px + dx * t - x) ^ 2 + (py + dy * t - y) ^ 2))
                end
                px, py = qx, qy
            end
        end
        if inside and shape.full or best <= shape.half + near then return true end
    end
    return false
end
local function under(x, y) -- the topmost thing there
    local c = current()
    for i = #c.things, 1, -1 do if hits(c.things[i].node, x, y, 3 / cam.z) then return c.things[i].node end end
end
-- The shape the piece itself is made of. It sits on the joint, so it isn't moved by a careless drag.
local function isBody(node)
    if node.body == nil then
        local function size(of)
            local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
            for _, shape in ipairs(shapes(of)) do for _, run in ipairs(runs(shape)) do for i = 1, #run, 2 do x0, y0, x1, y1 = math.min(x0, run[i]), math.min(y0, run[i + 1]), math.max(x1, run[i]), math.max(y1, run[i + 1]) end end end
            return math.max(0, x1 - x0) * math.max(0, y1 - y0)
        end
        local most = 0
        for _, t in ipairs(current().things) do most = math.max(most, size(t.node)) end
        node.body = size(node) > most * 0.6
    end
    return node.body
end
-- What can be dragged of a thing: { x, y, on, what }. A fold has its two ends and its middle.
local function handles(node)
    if node.handles then return node.handles end
    local out, seen = {}, {}
    node.handles = out
    local own = shapes(node)
    if node.at["data-name"] == "fold" and #own > 0 and own[#own].path then
        local shape = own[#own]
        local leaf = E.leaf(shape.d)
        if leaf then
            for i, what in ipairs({ "a", "middle", "b" }) do
                local x, y = E.into(shape.m, leaf[i * 2 - 1], leaf[i * 2])
                out[i] = { x = x, y = y, on = true, what = what }
            end
            return out
        end
    end
    for _, shape in ipairs(own) do
        if shape.path and not shape.fixed then
            local all = E.points(E.path(shape.d))
            local made = {}
            for _, p in ipairs(all) do
                local x, y = E.into(shape.m, p.x, p.y)
                local key = ("%.1f %.1f %s"):format(x, y, tostring(p.on))
                if not seen[key] then
                    seen[key] = { x = x, y = y, on = p.on }
                    out[#out + 1] = seen[key]
                end
                made[p] = seen[key]
            end
            for _, p in ipairs(all) do if not p.on then made[p].of, made[p].to = made[p].of or p.of and made[p.of], made[p].to or p.to and made[p.to] end end
        end
    end
    return out
end
local function chosenPoint(node)
    if not s.point then return nil end
    for _, h in ipairs(handles(node)) do if math.abs(h.x - s.point[1]) + math.abs(h.y - s.point[2]) < 0.05 and (h.on or false) == s.point[3] then return h end end
end
local function shown(h, point) -- a curve's handles show for the point that is picked
    return h.on or point and (h == point or h.of == point or h.to == point or point.of and not point.on and (h.of == point.of)) or false
end

-- ------------------------------------------------------------------ the canvas
local seen = {} -- the picture on the screen: image, where it lies, and what it was drawn from
local perPixel = 2e-6 -- seconds
local function render(region)
    local c = current()
    local name, now = s.piece, love.timer.getTime()
    local key = table.concat({ s.bend, tostring(s.lying), doc.live[name] and doc.live[name].at["data-values"] or "" }, " ")
    local moved = seen.name ~= name or seen.x ~= region[1] or seen.y ~= region[2] or seen.w ~= region[3] or seen.h ~= region[4] or seen.z ~= cam.z
    local other = seen.inner ~= c.inner or seen.key ~= key or seen.name ~= name
    if moved or other then seen.since = seen.wants == c.inner .. key .. cam.z .. region[1] .. region[2] and seen.since or now seen.wants = c.inner .. key .. cam.z .. region[1] .. region[2] end
    local still = now - (seen.since or 0) > 0.15
    if not other and (seen.fine and not moved or not still) then return end
    local w, h = region[3], region[4]
    if w <= 0 or h <= 0 then return end
    local k = cam.z
    local most = (still and 0.3 or 0.02) / perPixel
    if w * h * k * k > most then k = math.sqrt(most / (w * h)) end
    local tree = soldierSvg.piece(doc.shared .. c.inner)
    soldierSvg.live({ bend = s.bend, lying = s.lying and 1 or 0, side = name:find("Right$") and -1 or 1 }, (numbers(name)))
    local C = soldierSvg.canvas(region[1], region[2], w, h, k)
    soldierSvg.draw(C, tree)
    local pixels = soldierSvg.pixels(C)
    soldierSvg.live()
    if seen.image then seen.image:release() end
    seen.image = lg.newImage(pixels)
    seen.image:setFilter("linear", "nearest")
    perPixel = math.max(3e-7, math.min(2e-5, (love.timer.getTime() - now) / (C.w * C.h)))
    seen.name, seen.inner, seen.key, seen.x, seen.y, seen.w, seen.h, seen.z, seen.k, seen.fine = name, c.inner, key, region[1], region[2], w, h, cam.z, C.w / w, still
end
local function outline(node, colour, a)
    U.color(colour, a)
    for _, shape in ipairs(shapes(node)) do
        for _, run in ipairs(runs(shape)) do
            local line = {}
            for i = 1, #run, 2 do line[i], line[i + 1] = cam:to(run[i], run[i + 1]) end
            if #line >= 4 then lg.line(line) end
        end
    end
end
local function cross(x, y, color)
    x, y = cam:to(x, y)
    lg.setLineWidth(3) lg.setColor(0, 0, 0, 0.7)
    lg.line(x - 6, y, x + 6, y) lg.line(x, y - 6, x, y + 6)
    lg.setLineWidth(1) lg.setColor(color)
    lg.line(x - 6, y, x + 6, y) lg.line(x, y - 6, x, y + 6)
end
local function drawPiece(r)
    cam.r = r
    local name, box = s.piece, doc.data.boxes[s.piece]
    soldierSvg.live(nil, (numbers(name)))
    local x0, y0, x1, y1 = soldierSvg.bounds(soldierSvg.piece(doc.shared .. current().inner))
    soldierSvg.live()
    if not cam.free then -- fitted once: the view holds still while something in it is dragged
        cam:show(x0 - 2, y0 - 2, x1 - x0 + 4, y1 - y0 + 4)
        cam.free = true
    end
    lg.setScissor(r.x, r.y, r.w, r.h)
    U.ground(r)
    local half, _, other, far = limb(name)
    local rest = half and s.next and doc.kit.images[other]
    local length = box and box[8] and box[8] - box[6]
    if rest and length then -- the other half where it is joined
        local ob = doc.data.boxes[other]
        local x, y = cam:to(0, far and -(ob[8] - ob[6]) or length)
        lg.setColor(1, 1, 1, 0.35)
        lg.draw(rest.image, x, y, 0, cam.z, cam.z, rest.ax, rest.ay)
    end
    local ax, ay = cam:from(r.x, r.y)
    local bx, by = cam:from(r.x + r.w, r.y + r.h)
    ax, ay, bx, by = math.max(ax, x0 - 1), math.max(ay, y0 - 1), math.min(bx, x1 + 1), math.min(by, y1 + 1)
    render({ ax, ay, bx - ax, by - ay })
    if seen.image and seen.name == name then
        local x, y = cam:to(seen.x, seen.y)
        lg.setColor(1, 1, 1)
        lg.draw(seen.image, x, y, 0, cam.z / seen.k, cam.z / seen.k)
    end
    cross(0, 0, { 1, 0.3, 0.3 })
    if length then cross(0, length, { 1, 0.75, 0.2 }) end
    local node = thing()
    if s.over and not drag then
        local over = current().number[s.over]
        if over and over ~= node then outline(over, "text", 0.7) end
    end
    if node then
        outline(node, "info", 1)
        if not drag or drag.kind ~= "thing" then
            local point = chosenPoint(node)
            for _, h in ipairs(handles(node)) do
                if shown(h, point) then
                    local x, y = cam:to(h.x, h.y)
                    for _, of in ipairs({ h.of or false, h.to or false }) do
                        if of and not h.on then local qx, qy = cam:to(of.x, of.y) U.color("info", 0.6) lg.line(x, y, qx, qy) end
                    end
                    lg.setColor(0, 0, 0, 0.8)
                    if h.on then lg.rectangle("fill", x - 4, y - 4, 8, 8) else lg.circle("fill", x, y, 4.5) end
                    if h == point then lg.setColor(1, 0.85, 0.2) else lg.setColor(1, 1, 1) end
                    if h.on then lg.rectangle("fill", x - 2.5, y - 2.5, 5, 5) else lg.circle("fill", x, y, 3) end
                end
            end
        end
    end
    U.label(label(name), r.x + U.px(6), r.y + U.px(6))
    lg.setScissor()
end

-- The limb bent, from straight to folded
local bent = { r = nil }
local function drawBent(r, name)
    bent.r = r
    U.color("canvas")
    lg.rectangle("fill", r.x, r.y, r.w, r.h)
    local half, side, other, far = limb(name)
    local upper, lower = doc.kit.images[far and other or name], doc.kit.images[far and name or other]
    if not (upper and lower) then bent.r = nil return end
    local wide = r.w / #ANGLES
    bent.wide = wide
    local arm = half:find("rm$")
    local W, H = arm and 52 or 66, arm and 64 or 84
    local la, lb = upper.by - upper.ay, lower.by - lower.ay - (arm and 4 or 0)
    local boot = not arm and doc.kit.images.bootDown
    local z = math.min(wide / W, r.h / H)
    local drawn = false
    for i, angle in ipairs(ANGLES) do
        local it = bent[i]
        local key = table.concat({ doc.id or "", name:gsub("^.*(Left)$", "%1"):gsub("^.*(Right)$", "%1"), half, z, doc.version }, " ")
        if (not it or it.key ~= key) and not drawn and (not it or not drag or i == (s.bendAt or 4)) then -- one of them at a time
            drawn = true
            local ok, canvas = pcall(lg.newCanvas, W, H, { msaa = 4, dpiscale = z })
            if not ok then canvas = lg.newCanvas(W, H, { dpiscale = z }) end
            lg.push("all")
            lg.setCanvas({ canvas, stencil = true })
            lg.clear(0, 0, 0, 0)
            lg.origin()
            local way = side == "Left" and 1 or -1
            local a = math.rad(angle) * way
            local J = { W / 2 - way * math.abs(math.sin(a)) * lb / 2, H * 0.53 - math.max(0, -math.cos(a)) * 5 }
            local S_ = { J[1], J[2] - la * 0.9 }
            local T = { J[1] + math.sin(a) * lb, J[2] + math.cos(a) * lb }
            local low = side:lower()
            local done, why = pcall(soldierRig.outlined, doc.data.line or 1.5, 1, function()
                if boot and boot.live then
                    lg.push()
                    lg.translate(T[1], T[2])
                    lg.rotate(-a)
                    soldierLive.draw(boot)
                    lg.pop()
                end
                if doc.data.pads and arm then
                    soldierLive.plate(lower, J, T, lower.mirrored, 1, 1, low)
                    soldierLive.plate(upper, S_, J, upper.mirrored, 1, 1, low)
                else soldierLive.limb({ from = S_, joint = J, to = T, upper = upper, lower = lower, upperWidth = { 1, 1 }, lowerWidth = { 1, 1 }, side = low }) end
            end)
            lg.pop()
            if it and it.image then it.image:release() end
            it = { key = key, image = done and canvas or nil, why = why }
            bent[i] = it
        end
        local x = r.x + (i - 1) * wide
        lg.setColor(0.36, 0.38, 0.30)
        lg.rectangle("fill", x + 1, r.y + 1, wide - 2, r.h - 2)
        if it and it.image then
            lg.setColor(1, 1, 1)
            lg.draw(it.image, math.floor(x + (wide - W * z) / 2), r.y + math.floor((r.h - H * z) / 2), 0, z, z)
        end
        local on = s.bend == angle
        U.label(angle .. "°", x + U.px(4), r.y + U.px(3), 10)
        if on then U.color("info") lg.rectangle("line", x + 1.5, r.y + 1.5, wide - 3, r.h - 3) end
    end
end

-- All pieces, to pick one
local thumbs = {}
local function thumb(name)
    local inner, it = drawing().pieces[name].inner, thumbs[name]
    if it and it.inner == inner and it.doc == doc or thumbs.busy then return it and it.doc == doc and it or nil end
    thumbs.busy = true
    local tree = soldierSvg.piece(doc.shared .. inner)
    soldierSvg.live(nil, (numbers(name)))
    local x0, y0, x1, y1 = soldierSvg.bounds(tree)
    local z = U.px(70) / math.max(x1 - x0, y1 - y0, 1)
    local C = soldierSvg.canvas(x0, y0, x1 - x0, y1 - y0, z)
    soldierSvg.draw(C, tree)
    soldierSvg.live()
    if it and it.image then it.image:release() end
    thumbs[name] = { inner = inner, doc = doc, image = lg.newImage(soldierSvg.pixels(C)) }
    return thumbs[name]
end

local rects = {}
local function split(w, h)
    local bar = U.px(5)
    local left = math.floor(w * s.split)
    rects = { bar = { x = left, y = 0, w = bar, h = h }, left = { x = 0, y = 0, w = left, h = h } }
    local rw = w - left - bar
    local high = math.floor(math.min(rw, h * 0.55))
    rects.man = { x = left + bar, y = 0, w = rw, h = high }
    rects.grid = { x = left + bar, y = high + 1, w = rw, h = h - high - 1 }
end
function M.draw(w, h)
    split(w, h)
    thumbs.busy = false
    if current() then
        local low = limb(s.piece) and math.floor(math.min(h * 0.3, rects.left.w / #ANGLES * 1.25)) or 0
        rects.piece = { x = 0, y = 0, w = rects.left.w, h = h - low }
        drawPiece(rects.piece)
        if low > 0 then drawBent({ x = 0, y = h - low, w = rects.left.w, h = low }, s.piece) else bent.r = nil end
    else
        grid.text = label
        U.color("canvas")
        lg.rectangle("fill", 0, 0, rects.left.w, h)
        U.grid(rects.left, drawing().order, grid, U.px(90), function(name, x, y)
            local it = thumb(name)
            if it then lg.setColor(1, 1, 1) lg.draw(it.image, x, y, 0, 1, 1, it.image:getWidth() / 2, it.image:getHeight() / 2) end
        end)
    end
    U.color("border")
    lg.rectangle("fill", rects.bar.x, 0, rects.bar.w, h)
    B.man(rects.man, s.pose, not drag and (s.shown or s.piece and love.keyboard.isDown("space") and s.piece) or nil)
    B.poses(rects.grid, s.pose)
end
function M.first() return s.pose end

-- ------------------------------------------------------------------ changing a thing
local function points(what) -- "add" or "take": the picked point
    local node, p = thing(), s.point
    if not (node and p) then return end
    local edits = {}
    for _, shape in ipairs(shapes(node)) do
        if shape.path and not shape.fixed then
            local x, y = E.back(shape.m, p[1], p[2])
            local d = what == "add" and E.divide(shape.d, x + 0.01, y, 2.5) or what == "take" and E.without(shape.d, x, y)
            if d and shape.node.tag == "path" then edits[#edits + 1] = E.set(cur.inner, shape.node, { d = d }) end
        end
    end
    if #edits > 0 then change(edits) s.point = nil else qm.say(what == "take" and "A shape needs three points, and its first one stays." or "There is no line here to put a point on.") end
end
local function siblings(node) -- the things beside it, from the bottom to the top
    local out, at = {}, nil
    for _, t in ipairs(current().things) do
        if t.node.parent == node.parent then out[#out + 1] = t.node if t.node == node then at = #out end end
    end
    return out, at
end
local function reorder(way)
    local node = thing()
    if not node then return end
    local list, at = siblings(node)
    local other = list[at + way]
    if not other then return end
    local low, high = way > 0 and node or other, way > 0 and other or node
    local a, b = cur.inner:sub(low.from, low.last), cur.inner:sub(high.from, high.last)
    local from = way > 0 and high.from + #b - #a or low.from
    change({ { low.from, low.last, b }, { high.from, high.last, a } })
    pickAt(from)
end
local function remove()
    local node = thing()
    if not node then return end
    s.thing, s.point = nil, nil
    change({ { node.from, node.last, "" } })
end
local function insert(pos, text)
    local inner = current().inner
    s.thing, s.point = nil, nil
    put(inner:sub(1, pos - 1) .. text .. inner:sub(pos))
    pickAt(pos)
end
local function duplicate()
    local node = thing()
    if not node then return end
    local text = cur.inner:sub(node.from, node.last)
    text = E.rename(text, nil, E.free(cur.inner, "n"):sub(1, -2))
    local pos = node.last + 1
    insert(pos, text)
    local new = thing()
    if new then change(E.shift(cur.inner, new, 1.5, 1.5)) end
end
local function add(what)
    local c = current()
    local node = thing()
    local pos, into = #c.inner + 1, c.root
    if node then
        local host = node
        if what ~= "shape" and node.at["data-name"] ~= nil and node.parent and node.parent.at and node.parent.at["clip-path"] then pos, into = node.last + 1, node.parent
        else pos, into = E.place(c.inner, host) end
        if what == "shape" then pos, into = node.last + 1, node.parent end
    end
    local color = node and E.color(node) or s.color or "8a8468"
    if node and node.at["data-name"] == "fold" and #node > 1 then color = s.color or color end
    -- in the middle of what is seen
    local x, y = cam:from(cam.r.x + cam.r.w / 2, cam.r.y + cam.r.h / 2)
    if node and #shapes(node) > 0 then
        local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
        for _, shape in ipairs(shapes(node)) do for _, run in ipairs(runs(shape)) do for i = 1, #run, 2 do x0, y0, x1, y1 = math.min(x0, run[i]), math.min(y0, run[i + 1]), math.max(x1, run[i]), math.max(y1, run[i + 1]) end end end
        x, y = math.max(x0, math.min(x1, x)), math.max(y0, math.min(y1, y))
        if x == x0 or x == x1 then x = (x0 + x1) / 2 end
        if y == y0 or y == y1 then y = (y0 + y1) / 2 end
    end
    if into and into.parent then x, y = E.back(E.matrix(into), x, y) end
    local n = E.number
    if what == "shape" then insert(pos, E.solid(E.free(c.inner, "n"):sub(1, -2), "shape", E.oval(x, y, 3.5, 3), color, 0.5, 1.6, 0.7))
    elseif what == "fold" then insert(pos, E.fold(x, y, 7, color))
    elseif what == "line" then insert(pos, E.line(("M%s %sC%s %s %s %s %s %s"):format(n(x - 4), n(y), n(x - 1.5), n(y - 1), n(x + 1.5), n(y + 1), n(x + 4), n(y)), E.shade(color, "808080", "404040"), 0.8))
    else insert(pos, ('\n<path data-name="patch" d="%s" fill="#%s" opacity="0.7"/>'):format(E.oval(x, y, 2.5, 2), color)) end
end
local function recolor(now)
    local node = thing()
    local was = node and E.color(node)
    if not (was and now) then return end
    now = now:gsub("#", ""):lower()
    if not now:match("^%x%x%x%x%x%x$") or now == was then return end
    s.color = now
    if not s.everywhere then return change(E.recolor(cur.inner, node, was, now, s.shades), "colour") end
    doc:edit(function(d)
        for _, name in ipairs(d.drawing.order) do
            local p = d.drawing.pieces[name]
            if p.inner:lower():find("#" .. was, 1, true) then
                local edits = {}
                for _, t in ipairs(E.things(E.open(p.inner))) do
                    if E.color(t.node) == was then for _, e in ipairs(E.recolor(p.inner, t.node, was, now, s.shades)) do edits[#edits + 1] = e end end
                end
                p.inner = E.apply(p.inner, edits)
            end
        end
    end, "colour everywhere")
end
local function across() -- the same drawing for the limb of the other side
    local name = s.piece
    local half, side = limb(name)
    if not half then half, side = name:match("^(.-)(Left)$") if not half then half, side = name:match("^(.-)(Right)$") end end
    if not half then return nil end
    local other = half .. (side == "Left" and "Right" or "Left")
    if not drawing().pieces[other] then return nil end
    return other, function()
        local open = drawing().pieces[other].open
        local at = doc.live[name].at
        for _, k in ipairs({ "data-folds", "data-point", "data-squeeze", "data-crease" }) do open = E.tag(open, k, at[k]) end
        doc:draw(other, E.mirror(current().inner, name, other), nil, open)
    end
end

-- ------------------------------------------------------------------ the mouse
local function grab(x, y) -- a handle of the picked thing under the mouse
    local node = thing()
    if not node then return nil end
    local best, far, point = nil, 8, chosenPoint(node)
    for _, h in ipairs(handles(node)) do
        if shown(h, point) then
            local hx, hy = cam:to(h.x, h.y)
            local off = math.max(math.abs(hx - x), math.abs(hy - y)) + (h == point and -1 or 0)
            if off < far then best, far = h, off end
        end
    end
    return best
end
function M.mousepressed(x, y, button)
    if U.inside(rects.bar, x, y) then drag = { kind = "split" } return end
    if U.inside(rects.grid, x, y) then s.pose = B.cell(x, y) or s.pose return end
    if U.inside(rects.man, x, y) then
        if button > 1 then drag = { kind = "pan", cam = B.cam } return end
        local name = B.at(s.pose, x, y)
        if name and drawing().pieces[name] then choose(name) end
        return
    end
    if not current() then
        local name = U.cell(grid, x, y)
        if name then choose(name) end
        return
    end
    if bent.r and U.inside(bent.r, x, y) then
        s.bendAt = math.min(#ANGLES, math.floor((x - bent.r.x) / bent.wide) + 1)
        s.bend = ANGLES[s.bendAt]
        return
    end
    if button > 1 or love.keyboard.isDown("space") then drag = { kind = "pan", cam = cam } return end
    local ux, uy = cam:from(x, y)
    local h = grab(x, y)
    if h then
        s.point = { h.x, h.y, h.on or false }
        local node, base = thing(), cur.inner
        -- circles and boxes get points of their own once one is dragged
        local edits = {}
        for _, shape in ipairs(shapes(node)) do if shape.path and shape.node.tag ~= "path" then edits[#edits + 1] = E.asPath(base, shape.node) end end
        if #edits > 0 then base = E.apply(base, edits) end
        drag = { kind = "point", h = h, x = ux, y = uy, sx = x, sy = y, base = base, n = (M.drags or 0) + 1 }
        M.drags = drag.n
        return
    end
    local node = thing()
    local over = under(ux, uy)
    if not (node and hits(node, ux, uy, 3 / cam.z) and (over == node or U.held("shift"))) then
        s.thing, s.point = over and over.number, nil
        node = thing()
    end
    if node then
        s.color = node.at["data-name"] ~= "fold" and E.color(node) or s.color
        drag = { kind = isBody(node) and not U.held("shift") and "body" or "thing", x = ux, y = uy, sx = x, sy = y, base = cur.inner, n = (M.drags or 0) + 1 }
        M.drags = drag.n
    end
end
function M.mousemoved(x, y, dx, dy)
    if not drag then
        s.over, s.shown = nil, nil
        if rects.piece and current() and U.inside(rects.piece, x, y) then
            local node = under(cam:from(x, y))
            s.over = node and node.number
        elseif U.inside(rects.man, x, y) then s.shown = B.at(s.pose, x, y)
        elseif not current() then s.shown = U.cell(grid, x, y) end
        return
    end
    if drag.kind == "split" then s.split = math.max(0.25, math.min(0.8, x / lg.getWidth())) return end
    if drag.kind == "pan" then return drag.cam:pan(dx, dy) end
    if not drag.going and math.abs(x - drag.sx) + math.abs(y - drag.sy) < 4 then return end
    drag.going = true
    if drag.kind == "body" then return end
    local ux, uy = cam:from(x, y)
    local ox, oy = ux - drag.x, uy - drag.y
    if U.held("ctrl") then if math.abs(ox) > math.abs(oy) then oy = 0 else ox = 0 end end
    -- always from how it was when the button went down
    local root = drag.root or E.open(drag.base)
    drag.root = root
    local node = root.nodes[s.thing]
    if not node then return end
    local edits
    if drag.kind == "thing" then edits = E.shift(drag.base, node, ox, oy)
    else
        edits = {}
        local h = drag.h
        for _, shape in ipairs(shapes(node)) do
            if shape.path and not shape.fixed and shape.node.tag == "path" then
                local px, py = E.back(shape.m, h.x, h.y)
                local lx, ly = E.back(shape.m, ox, oy, true)
                local d = h.what and E.leaf(shape.d) and E.bendLeaf(shape.d, h.what, lx, ly) or E.pull(shape.d, px, py, lx, ly, h.what and 0 or s.reach, not h.on)
                edits[#edits + 1] = E.set(drag.base, shape.node, { d = d })
            end
        end
        s.point = { h.x + ox, h.y + oy, h.on or false }
    end
    put(E.apply(drag.base, edits), "drag " .. drag.n)
end
function M.mousereleased() drag = nil end
function M.wheelmoved(dy, x, y)
    if U.inside(rects.grid, x, y) then return B.scroll(dy) end
    if U.inside(rects.man, x, y) then return B.cam:wheel(x, y, dy) end
    if not current() then return U.scroll(grid, dy) end
    if rects.piece and U.inside(rects.piece, x, y) then cam:wheel(x, y, dy) end
end
function M.keypressed(key)
    if key == "home" or key == "0" then cam.free, B.cam.free = false, false return true end
    if key == "escape" and s.piece then
        if s.point then s.point = nil elseif s.thing then s.thing = nil else s.piece = nil end
        return true
    end
    local node = thing()
    if node then
        if key == "delete" or key == "backspace" then if s.point and key == "delete" and node.at["data-name"] ~= "fold" then points("take") else remove() end return true end
        if key == "d" and U.held("ctrl") then duplicate() return true end
        if key == "pageup" or key == "]" then reorder(1) return true end
        if key == "pagedown" or key == "[" then reorder(-1) return true end
        local by = U.held("shift") and 1 or 0.2
        local dx, dy = key == "left" and -by or key == "right" and by or 0, key == "up" and -by or key == "down" and by or 0
        if dx ~= 0 or dy ~= 0 then change(E.shift(cur.inner, node, dx, dy), "nudge") return true end
    end
    local name = B.step(key, s.pose)
    if name then s.pose = name return true end
end

-- ------------------------------------------------------------------ panels
function M.top(p)
    if doc.engine or not current() then return end
    p:buttons({ { "add shape", "Add shape", function() add("shape") end, tip = "A lit body with an outline of its own: a pad, a pouch, a plate" },
        { "add fold", "Fold", function() add("fold") end, tip = "A crease with its light side. On a shape it stays inside its outline" },
        { "add line", "Line", function() add("line") end, tip = "A seam, a strap's edge, a cord" },
        { "add patch", "Patch", function() add("patch") end, tip = "A flat colour: a stain, a badge, a shade" } })
    p:number("reach", "Takes along", s.reach, function(v) s.reach = v end, { step = 0.5, low = 0, high = 20, tip = "How far around a dragged point the line comes along. 0: only the point" })
    if limb(s.piece) then
        p:number("bend", "Bent", s.bend, function(v) s.bend, s.bendAt = v, nil end, { step = 10, low = 0, high = 170, unit = "°", tip = "What only shows on a bent limb is seen here at this angle" })
        p:check("next", "Other half", s.next, function(v) s.next = v end, "Shows the half it is joined to")
    end
end

-- What a panel's row does is meant for what was picked when the row was made: a value that was typed arrives after the
-- click that left its field, and that click may have picked something else.
local function bound(fn)
    local piece, number = s.piece, s.thing
    return function(v)
        local p, t, q = s.piece, s.thing, s.point
        local same = p == piece and t == number
        if not same then s.piece, s.thing, s.point = piece, number, nil end
        local node = thing()
        if current() and (node or not number) then fn(node, v) end
        if not same then s.piece, s.thing, s.point = p, t, q end
    end
end

local function title(node)
    local name = node.at["data-name"]
    if name then return name:sub(1, 1):upper() .. name:sub(2) end
    return node.tag == "image" and "Picture" or node.tag == "g" and "Group" or "Shape"
end
local function begin(name, box) -- a first shape for a part that has none
    local long = box[8] and box[8] - box[6]
    doc:addPiece(name, ('<g id="%s" transform="translate(%s %s)">'):format(name, E.number(box[1] + box[5]), E.number(box[2] + box[6])),
        E.solid(name .. "1", "shape", E.oval(0, long and long / 2 or 0, long and 6 or 7, long and long / 2 + 5 or 7), s.color or "8a8468", 0, 3.2, 1.4))
    choose(name)
end
-- The engine's own drawing of a thing he holds becomes his, to be changed.
local engines
local function own(name)
    engines = engines or soldierSvg.read(soldierItems).pieces
    local x, y = 0, 0
    for _, b in pairs(doc.data.boxes) do x, y = math.max(x, b[1] + b[3]), math.max(y, b[2] + b[4]) end
    local n = 0
    for _, it in pairs(doc.live) do if P.ITEMS[it.name] then n = n + 1 end end
    doc:addPiece(name, ('<g id="%s" transform="translate(%d %d)">'):format(name, 50 + n % 5 * 100, y + 60 + math.floor(n / 5) * 100), engines[name].text)
    choose(name)
end
function M.side(p)
    local function one(name)
        if not drawing().pieces[name] then
            local box = doc.data.boxes[name]
            if box and not doc.kit.images[name] then
                p:item("piece " .. name, label(name), false, function() begin(name, box) end, { right = "empty", dim = true, tip = "Not drawn, so Modular Soldiers draws this part. Click to begin one" })
            end
            return
        end
        local empty = not doc.data.boxes[name] and not P.ITEMS[name] and not (doc.live[name] and doc.live[name].at["data-on"])
        p:item("piece " .. name, label(name), s.piece == name, function() if s.piece == name then s.piece = nil else choose(name) end end,
            { right = empty and "no place" or nil, dim = empty, tip = empty and "parts.lua has no box with this name, so it is left out" or nil })
        if s.piece ~= name or not current() then return end
        -- what it is made of, the topmost first
        local kids, tops = {}, {}
        for _, t in ipairs(cur.things) do
            local up, host = t.node.parent, nil
            while up and up.parent do if cur.number[up.number] then host = up break end up = up.parent end
            local list = host and (kids[host] or {}) or tops
            if host then kids[host] = list end
            table.insert(list, 1, t.node)
        end
        local function go(list, deep)
            for _, node in ipairs(list) do
                local color = E.color(node)
                p:item("thing " .. node.number, title(node), s.thing == node.number, function() s.thing, s.point = s.thing ~= node.number and node.number or nil, nil end,
                    { deep = deep, right = E.alive(node) and "moves" or color and "#" .. color or nil })
                go(kids[node] or {}, deep + 1)
            end
        end
        go(tops, 1)
    end
    local done = {}
    for _, g in ipairs(P.GROUPS) do
        local any = false
        for i = 2, #g do any = any or drawing().pieces[g[i]] ~= nil or doc.data.boxes[g[i]] ~= nil end
        if any then p:head(g[1]) end
        for i = 2, #g do done[g[i]] = true one(g[i]) end
    end
    local hands, his = {}, {}
    for _, name in ipairs(drawing().order) do
        if not done[name] then local at = doc.live[name] and doc.live[name].at or {} local list = at["data-on"] and his or P.ITEMS[name] and {} or hands list[#list + 1] = name end
    end
    for name in pairs(doc.data.boxes) do if not done[name] and not drawing().pieces[name] then hands[#hands + 1] = name end end -- not drawn yet
    table.sort(hands) table.sort(his)
    if #his > 0 then p:head("Parts of his own") for _, name in ipairs(his) do one(name) end end
    if #hands > 0 then p:head("Hands of single poses") for _, name in ipairs(hands) do one(name) end end
    if not doc.kit.joined then return end
    p:head("What he holds")
    engines = engines or soldierSvg.read(soldierItems).pieces
    for _, name in ipairs(soldierProps.NAMES) do
        if drawing().pieces[name] then one(name)
        elseif engines[name] and P.used(name) > 0 then
            local picture = doc.items_kit and doc.items_kit[name]
            p:item("piece " .. name, label(name), false, function() if not picture then own(name) end end, { dim = true, right = picture and "a picture" or doc.data.items == false and "left off" or "ready-made",
                tip = picture and name .. ".png in his folder" or "Drawn by Modular Soldiers in the place of the game's own. Click to change it for him alone" })
        end
    end
end

-- What shows only in some poses: { what it says, the formula, k is how strong it is otherwise }
local WHEN = { { "always", "Always" }, { "ramp(bend,20,90)", "When the limb is bent" }, { "1-ramp(bend,10,70)", "When the limb is straight" }, { "lying", "When he lies down" },
    { "1-lying", "When he is up" }, { "own", "By a formula" } }
local function when(node)
    local live = node.at["data-opacity"]
    if not live then return "always", 1 end
    local k, f = live:match("^{([%d.]+)%*%((.*)%)}$")
    if not k then k, f = 1, live:match("^{(.*)}$") end
    for _, w in ipairs(WHEN) do if w[1] == f then return f, tonumber(k) end end
    return "own", 1
end
local function live(value) -- a formula somebody typed, or nil and what is wrong with it
    if value == "" then return false end
    if not value:find("{", 1, true) then value = "{" .. value .. "}" end
    local own, names = numbers(s.piece)
    soldierSvg.live(nil, own)
    local ok, _, wrong = pcall(soldierSvg.fill, value)
    soldierSvg.live()
    if not ok or wrong then return nil, "That formula can't be worked out. Values: bend, short, turn, side, lying, head, raised, out" .. (names[1] and ", and its own: " .. table.concat(names, ", ") or "") .. ". Functions: min, max, abs, floor, sqrt, sin, cos, clamp, ramp." end
    return value
end

local function thingPanel(p, node)
    local name = node.at["data-name"]
    p:title(title(node), label(s.piece))
    p:field("name", "Name", name or "", bound(function(node, v) change({ E.set(cur.inner, node, { ["data-name"] = v ~= "" and v or false }) }) end), "Only for you: how it is listed")
    local color = E.color(node)
    if color then
        p:color("colour", "Colour", "#" .. color, bound(function(_, v) recolor(v) end))
        p:check("shades", "Its shades follow", s.shades, function(v) s.shades = v end, "Light, rim, folds and seams on it change with it")
        p:check("everywhere", "Everywhere", s.everywhere, function(v) s.everywhere = v end, "Everything of this colour in all his pieces")
    end
    local widest = 0
    for _, shape in ipairs(shapes(node)) do widest = math.max(widest, shape.half * 2) end
    if widest > 0 then
        p:number("width", "Width", widest, bound(function(node, v)
            local edits = {}
            for _, shape in ipairs(shapes(node)) do if shape.half > 0 then edits[#edits + 1] = E.set(cur.inner, shape.node, { ["stroke-width"] = E.number(shape.half * 2 * v / widest) }) end end
            change(edits, "width")
        end), { step = 0.1, low = 0.1, high = 30 })
    end
    local shows, k = when(node)
    if shows ~= "own" then
        local strong = shows == "always" and (tonumber(node.at.opacity) or 1) or k
        local function strength(formula, v) return { opacity = formula == "always" and v < 1 and E.number(v) or false, ["data-opacity"] = formula ~= "always" and ("{%s*(%s)}"):format(E.number(v), formula) or false } end
        p:number("strength", "Strength", strong * 100, bound(function(node, v) change({ E.set(cur.inner, node, strength(shows, v / 100)) }, "strength") end), { step = 5, low = 0, high = 100, unit = "%" })
        p:choice("when", "Shows", shows, WHEN, bound(function(node, v)
            if v == "own" then change({ E.set(cur.inner, node, { ["data-opacity"] = "{1*(ramp(bend,30,120))}" }) }) s.formula = node.number
            else change({ E.set(cur.inner, node, strength(v, strong)) }) end
        end), "Something that is only there on a bent elbow, or on a man lying down")
    end
    if shows == "own" or s.formula == node.number or node.at["data-transform"] then
        local function formula(attribute, text, tip)
            p:field("live " .. attribute, text, node.at["data-" .. attribute] or "", bound(function(node, v)
                local value, why = live(v)
                if value == nil then return qm.say(why) end
                change({ E.set(cur.inner, node, { ["data-" .. attribute] = value }) })
            end), tip)
        end
        formula("opacity", "Strength by", "0 to 1, for example {ramp(bend, 30, 120)}")
        formula("transform", "Moves by", "For example translate(0 {bend / 60}) rotate({bend / 10})")
        p:text("bend: how far the limb is bent. short: 0 to 1, how much of it is seen end-on. turn: which way the piece points. lying: 1 when he lies. head: how far his head is turned.")
    elseif shows ~= "always" then p:buttons({ { "formula", "Use a formula", function() s.formula = node.number end } }) end
    local _, at = siblings(node)
    local count = #siblings(node)
    p:buttons({ { "up", "Higher", function() reorder(1) end, off = at == count, tip = "Over the next one (])" }, { "down", "Lower", function() reorder(-1) end, off = at == 1, tip = "Under the one below ([)" },
        { "copy", "Copy", duplicate, tip = "Ctrl D" }, { "remove", "Take out", remove, tip = "Backspace" } })
    if s.point and name ~= "fold" then p:buttons({ { "more", "Add a point here", function() points("add") end }, { "less", "Take the point out", function() points("take") end, tip = "Delete" } }) end
    p:head("Its code")
    local text = cur.inner:sub(node.from, node.last)
    if #text > 20000 then p:text("A picture, kept inside the drawing.") return end
    p:field("code", "SVG", (text:gsub("%s*\n%s*", " ")), bound(function(node, v)
        if v == "" or cur.inner:sub(node.from, node.last) ~= text then return end
        local new = cur.inner:sub(1, node.from - 1) .. v .. cur.inner:sub(node.last + 1)
        if not E.sound(v) then return qm.say("That isn't whole: every element has to be closed.") end
        local wrong = soldierSvg.piece(doc.shared .. new).wrong
        if #wrong > #soldierSvg.piece(doc.shared .. cur.inner).wrong then return qm.say(wrong[#wrong]) end
        put(new)
    end), "Can be copied out, changed and put back")
end

local function openTag(values, run) -- what is written on the piece's own group
    local open = drawing().pieces[s.piece].open
    for name, value in pairs(values) do open = E.tag(open, name, value or nil) end
    doc:draw(s.piece, nil, run and run .. s.piece, open)
end
local function piecePanel(p)
    local name, at, box = s.piece, doc.live[s.piece].at, doc.data.boxes[s.piece]
    p:title(label(name), at["data-on"] and "a part of his own" or name)
    if P.ITEMS[name] then
        local n, first = P.used(name)
        p:text(("In his hands in %d of his poses. The red cross is the point where the pose puts it; where that is can be changed in the Poses view."):format(n))
        p:check("lined", "Dark line round it", at["data-line"] ~= "none", function(v) openTag({ ["data-line"] = not v and "none" or false }) end)
        p:buttons({ first and { "see", "Show one", function() s.pose = first end } or nil, { "drop", "Take the ready-made one again", function() s.piece, s.thing = nil, nil doc:dropPiece(name) end } })
    elseif at["data-on"] then
        p:choice("on", "Goes with", at["data-on"], ON, bound(function(_, v) openTag({ ["data-on"] = v }) end), "The part of him it moves with. The red cross is that part's joint")
        p:number("layer", "Layer", tonumber(at["data-order"]) or soldierRig.ORDER.extra, bound(function(_, v) openTag({ ["data-order"] = E.number(v) }, "layer ") end),
            { step = 1, low = -5, high = 70, tip = "Legs 10, arms 20, body 30, head 40, a hand on his helmet 45. A pose can give it another one" })
        local poses = at["data-poses"] or "upright hunched lying"
        for _, w in ipairs({ { "upright", "Upright" }, { "hunched", "Hunched" }, { "lying", "Lying down" } }) do
            p:check("in " .. w[1], w[2], poses:find(w[1], 1, true) ~= nil, function(v)
                local list = {}
                for _, o in ipairs({ "upright", "hunched", "lying" }) do if o == w[1] and v or o ~= w[1] and poses:find(o, 1, true) then list[#list + 1] = o end end
                openTag({ ["data-poses"] = #list < 3 and #list > 0 and table.concat(list, " ") or false })
            end)
        end
        p:check("lined", "Dark line round it", at["data-line"] ~= "none", function(v) openTag({ ["data-line"] = not v and "none" or false }) end)
        local own, names = numbers(name)
        if names[1] then p:head("Its shape") end
        for _, it in ipairs(names) do
            p:number("own " .. it, it:sub(1, 1):upper() .. it:sub(2):gsub("_", " "), own[it], bound(function(_, v)
                own[it] = v
                local list = {}
                for i, n in ipairs(names) do list[i] = n .. ":" .. E.number(own[n]) end
                doc:draw(name, E.plain(current().inner, own), "own " .. it .. name, E.tag(drawing().pieces[name].open, "data-values", table.concat(list, " ")))
            end), { step = math.abs(own[it]) < 3 and 0.05 or 0.5, low = -200, high = 200, tip = "A number of its own that its shapes are worked out from, in every pose" })
        end
        p:buttons({ { "drop", "Take it off him", function() s.piece, s.thing = nil, nil doc:dropPiece(name) end } })
    else
        local n, first = P.used(name)
        p:text(n == 0 and "No pose of his uses it." or ("In %d of his poses"):format(n))
        local other, mirror = across()
        local row = {}
        if first then row[1] = { "see", "Show one", function() s.pose = first end } end
        if other then row[#row + 1] = { "across", "Copy to the other side", mirror, tip = "Mirrored, in place of " .. label(other):lower() } end
        if #row > 0 then p:buttons(row) end
    end
    local half, _, other, far = limb(name)
    if half and box and box[8] then
        local arm = half:find("rm$")
        p:head(arm and "Elbow" or "Knee")
        p:number("length", "Length", box[8] - box[6], function(v)
            doc:edit(function(d) d.boxes[name][8] = d.boxes[name][6] + v end, "length " .. name)
            doc.live[name] = nil
            doc:redraw()
        end, { step = 0.5, low = 5, high = box[4] - box[6], tip = (far and (arm and "Elbow to wrist" or "Knee to ankle") or arm and "Shoulder to elbow" or "Hip to knee") .. ". The next joint is the orange cross" })
        if not far then
            local function own(id, attribute, text, tip)
                local v = tonumber(at[attribute])
                p:number(id, text, (v or 1) * 100, bound(function(_, new) openTag({ [attribute] = new ~= 100 and E.number(new / 100) or false }, id) end),
                    { step = 10, low = 0, high = 300, unit = "%", tip = tip, changed = v ~= nil, clear = function() openTag({ [attribute] = false }) end })
            end
            own("folds", "data-folds", "Creases", "In the crook, drawn from the angle. Thick cloth has more, a plate or bare skin next to none")
            own("point", "data-point", arm and "Pointed elbow" or "Pointed knee", "How far the bone pushes the cloth out when it is bent")
        else p:text("Its folds and how pointed it is are set on the half above.") end
        p:text("One outline runs over both halves, and their shapes go round the corner with it. The pictures below show it bent.")
    end
end

local function newPart(p)
    local n = s.new
    p:title("A part of his own")
    p:field("part name", "Name", n.name, function(v) n.name, n.wrong = v, nil end, "satchel, cape, holster")
    p:choice("part on", "Goes with", n.on, ON, function(v) n.on = v end)
    if n.wrong then p:text(n.wrong, "bad") end
    p:buttons({ { "part make", "Add it", on = true, function()
        local id = n.name:gsub("[^%w_%-]+", "_"):gsub("^_+", ""):gsub("_+$", "")
        if id == "" or not id:find("^%a") then n.wrong = "It needs a name that begins with a letter." return end
        if drawing().pieces[id] or doc.data.boxes[id] then n.wrong = "He has a part with that name." return end
        -- in the file it stands beside the others, where another program shows it
        local x, y = 0, 0
        for _, b in pairs(doc.data.boxes) do x = math.max(x, b[1] + b[3]) end
        for _, it in pairs(doc.live) do if it.at["data-on"] then y = y + 60 end end
        doc:addPiece(id, ('<g id="%s" data-on="%s" transform="translate(%d %d)">'):format(id, n.on, x + 40, y + 40), E.solid(id .. "1", "shape", E.oval(0, 0, 6, 5), s.color or "8a8468", 0, 2.4, 1.1))
        s.new = nil
        choose(id)
    end }, { "part cancel", "Cancel", function() s.new = nil end } })
end

function M.inspector(p, plugin)
    if s.new then return newPart(p) end
    if thing() or current() then
        if thing() then thingPanel(p, thing()) else piecePanel(p) end
        p:line()
        p:buttons({ plugin.openers() })
        return
    end
    plugin.about(p)
    if doc.engine then return end
    p:head("The drawing")
    p:text(("%s/parts.svg has %d pieces. Each is drawn at the size and angle it is seen at."):format(doc.path, #drawing().order))
    p:buttons({ { "new part", "New part", function() s.new = { name = "", on = "torso" } end, tip = "Something the game's soldiers don't have: a satchel, a cape, a holster" },
        { "text", "See its text", function() qm.show(doc.path .. "/parts.svg") end } })
    p:buttons({ plugin.openers() })
    for name, it in pairs(doc.live) do for _, what in ipairs(it.wrong) do p:text(label(name) .. ": " .. what, "warn") end end
    P.together(p)
end

function M.hint()
    local node = thing()
    if drag and drag.kind == "body" and drag.going then return "This is the piece itself, and it sits on its joint. Hold Shift to move it all the same.", "set" end
    if drag and drag.kind == "point" then return "Hold Ctrl to keep it straight. How much of the line comes along is set above." end
    if node then
        return node.at["data-name"] == "fold" and "Drag its ends or its middle, or all of it. Arrow keys nudge it." or "Drag a point, or the whole shape. Delete takes the picked point out, Backspace the shape."
    end
    if current() then return "Click a shape to change it. Wheel zooms, right button moves, Esc goes back to all pieces." end
    if s.shown then return label(s.shown) .. ": click to open its drawing." end
    return "Pick a piece here or on the man. What you change shows in every pose at once."
end

return M
