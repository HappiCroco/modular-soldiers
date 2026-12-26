-- =========================================================
-- MODULAR SOLDIERS: RIG
-- A top-down soldier built from parts instead of one baked sprite per pose.
-- Measured from the game's allied sprites (reference only), every pose is
-- built the same way:
--   * the helmet, a big oval, stays where the pose puts it;
--   * the body group (torso, pack band + flap, two straps, two light shoulder
--     caps) is always the same and turns around the helmet's centre;
--   * the arms are a few parts placed directly by the pose (sleeve ellipses,
--     forearm pieces, hands): position + angle, no IK.
-- Parts are ellipses/bands with a 2 px dark outline and flat fills, like the
-- game's art. A faction is a kit (script_kits.lua): colours and part sizes.
-- A pose (script_poses.lua) is the helmet spot, the body turn and the arm
-- parts.
--
-- Space: the game's body sprites are 100x100, drawn at half size, centred on
-- the soldier, facing down (+y). We draw in that same space with the origin
-- at its centre, so a baked canvas can stand in for e.g. allied_idle.
-- =========================================================
soldierRig = soldierRig or {}
local R = soldierRig

R.SIZE = 100

-- What a pose changes, on top of the pose it starts from, as a new table: a table goes into
-- the one that is there, a point or a list replaces it, and false takes one away.
function R.merge(base, diff)
    local out = {}
    for k, v in pairs(base) do out[k] = type(v) == "table" and R.merge(v, {}) or v end
    for k, v in pairs(diff) do
        if type(v) == "table" then out[k] = R.merge(v[1] == nil and type(out[k]) == "table" and out[k][1] == nil and out[k] or {}, v)
        elseif v == false and type(out[k]) == "table" then out[k] = nil
        else out[k] = v end
    end
    return out
end
local lg = love.graphics

function R.hex(s)
    return tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255
end
local function color(s)
    local r, g, b = R.hex(s)
    lg.setColor(r, g, b, 1)
end

-- kit colour for a tone name ("uniform", "uniformLight", "gear"...) or a raw hex
local function tone(kit, t)
    return kit.colors[t] or t
end

-- ---------------------------------------------------------
-- Painted pieces (script_paint.lua): a kit may carry kit.images, hand-painted
-- pictures of its body parts cut from a parts sheet. Each is
-- { image, ax, ay [, bx, by] }: (ax, ay) the pivot the piece hangs from, and
-- for limbs (bx, by) the far joint. Where a piece is painted the rig draws the
-- picture in that part's place; every other part is still drawn by the rig.
-- ---------------------------------------------------------
local function piece(kit, name)
    local images = kit.images
    return images and images[name] or nil
end
R.piece = piece

local function drawPiece(p, x, y, angle, sx, sy)
    if rawget(p, "live") then -- drawn anew where it lies (script_live.lua)
        lg.push()
        lg.translate(x, y)
        lg.rotate(angle or 0)
        lg.scale(sx or 1, sy or 1)
        soldierLive.draw(p)
        lg.pop()
        return
    end
    lg.setColor(1, 1, 1, 1)
    lg.draw(p.image, x, y, angle or 0, sx or 1, sy or 1, p.ax, p.ay)
end
R.drawPiece = drawPiece

-- Legs can have cropped shins with the ankle outside the box.
local function drawLimb(p, A, B, mirror)
    local dx, dy = B[1] - A[1], B[2] - A[2]
    local natural = math.max(1, (p.by or p.ay) - p.ay)
    local scale = math.max(0.4, math.sqrt(dx * dx + dy * dy) / natural)
    drawPiece(p, A[1], A[2], math.atan2(dy, dx) - math.pi / 2, mirror and -1 or 1, scale)
end

-- Keep the ends full size on a reach. On short arms reserve at least
-- 40% of the span for the middle, with more space for cuff than elbow.
-- Round ends outside the joints stay round even when the joints coincide.
R.LIMB_CAP = 0.25
local function drawSleeve(p, from, hand, mirror, elbowScale, wristScale, joined)
    local w, h = p.image:getDimensions()
    if not p.by or p.ay < 0 or p.by <= p.ay or p.by > h then return drawLimb(p, from, hand, mirror) end
    local dx, dy = hand[1] - from[1], hand[2] - from[2]
    local length = math.sqrt(dx * dx + dy * dy)
    local natural = p.by - p.ay
    local vertices = {}
    local cap = natural * R.LIMB_CAP
    local inner = math.min(cap, length * 0.22)
    local cuff = math.min(cap, length * 0.38)
    local taperBy = (wristScale - elbowScale) * R.LIMB_CAP
    local function row(y, xScale, distance, alpha)
        vertices[#vertices + 1] = { -p.ax * xScale, distance, 0, y / h, 1, 1, 1, alpha }
        vertices[#vertices + 1] = { (w - p.ax) * xScale, distance, 1, y / h, 1, 1, 1, alpha }
    end
    row(0, elbowScale, -p.ay, joined and 0 or 1)
    row(p.ay, elbowScale, 0, joined and 0.25 or 1)
    row(p.ay + cap, elbowScale + taperBy, inner, 1)
    row(p.by - cap, wristScale - taperBy, length - cuff, 1)
    row(p.by, wristScale, length, 1)
    row(h, wristScale, length + h - p.by, 1)
    local mesh = lg.newMesh(vertices, "strip", "stream")
    mesh:setTexture(p.image)
    lg.setColor(1, 1, 1, 1)
    lg.draw(mesh, from[1], from[2], math.atan2(dy, dx) - math.pi / 2, mirror and -1 or 1, 1)
    mesh:release()
end

-- The toe turns around the ankle while the shaft stays aligned to the shin.
-- A small mesh blends the turn through the instep of the single painted boot.
local function drawSideBoot(p, ankle, shinAngle, mode, footAngle)
    local paintedAngle = p.angle or 58
    if footAngle == paintedAngle then return drawPiece(p, ankle[1], ankle[2], shinAngle, mode, 1) end
    local fx, fy = -math.sin(math.rad(paintedAngle)), math.cos(math.rad(paintedAngle))
    local delta = math.rad(footAngle - paintedAngle)
    if rawget(p, "live") then
        local function turned(way)
            return function(x, y)
                local turn = way * delta * math.max(0, math.min(1, (x * fx + y * fy) / 6))
                local c, s = math.cos(turn), math.sin(turn)
                return x * c - y * s, x * s + y * c
            end
        end
        lg.push()
        lg.translate(ankle[1], ankle[2])
        lg.rotate(shinAngle)
        lg.scale(mode, 1)
        soldierLive.draw(p, nil, { key = "foot" .. footAngle, f = turned(1), back = turned(-1) })
        lg.pop()
        return
    end
    local w, h = p.image:getDimensions()
    local cols, rows = math.ceil(w / 4), math.ceil(h / 4)
    local vertices, indices = {}, {}
    for row = 0, rows do
        for col = 0, cols do
            local u, v = col / cols, row / rows
            local x, y = u * w - p.ax, v * h - p.ay
            local turn = delta * math.max(0, math.min(1, (x * fx + y * fy) / 6))
            local c, s = math.cos(turn), math.sin(turn)
            vertices[#vertices + 1] = { x * c - y * s, x * s + y * c, u, v, 1, 1, 1, 1 }
            if row < rows and col < cols then
                local i = #vertices
                local below = i + cols + 1
                for _, j in ipairs({ i, i + 1, below, i + 1, below + 1, below }) do indices[#indices + 1] = j end
            end
        end
    end
    local mesh = lg.newMesh(vertices, "triangles", "stream")
    mesh:setVertexMap(indices)
    mesh:setTexture(p.image)
    lg.setColor(1, 1, 1, 1)
    lg.draw(mesh, ankle[1], ankle[2], shinAngle, mode, 1)
    mesh:release()
end

-- A side's piece: "upperArm" -> upperArmLeft / upperArmRight. A side left
-- unpainted borrows the other side's, mirrored.
local function sidePiece(kit, name, side)
    local own = side == "left" and "Left" or "Right"
    local other = side == "left" and "Right" or "Left"
    local p = piece(kit, name .. own)
    if p then return p, false end
    p = piece(kit, name .. other)
    if p then return p, true end
    return nil
end

-- ---------------------------------------------------------
-- Shapes (all centred on 0,0; the caller translates and rotates)
-- ---------------------------------------------------------
-- Soft shading: the game's parts are darker at the rim and lighter in the
-- middle, blended smoothly. Shade colours are worked out from the fill.
local function mix(hex, toward, t)
    local r, g, b = R.hex(hex)
    return r + (toward - r) * t, g + (toward - g) * t, b + (toward - b) * t
end
-- (ours looked a bit brighter and more polished than the game's, so the
-- light core is kept low)
R.SHADE = { rimDark = 0.18, coreLight = 0.1, steps = 5 }
-- a kit's shading may set `light` (hex): the core then blends toward that
-- colour (coreLight = how far) instead of toward white
local function lightMix(fill, S, t)
    if not S.light then return mix(fill, 1, S.coreLight * t) end
    local r, g, b = R.hex(fill)
    local lr, lgr, lb = R.hex(S.light)
    local k = S.coreLight * t
    return r + (lr - r) * k, g + (lgr - g) * k, b + (lb - b) * k
end

local function ellipse(kit, rx, ry, fill, edge, flat)
    local S = kit.shading or R.SHADE
    color(edge or kit.colors.outline)
    lg.ellipse("fill", 0, 0, rx + kit.ow, ry + kit.ow)
    if flat then
        color(fill)
        lg.ellipse("fill", 0, 0, rx, ry)
        return
    end
    lg.setColor(mix(fill, 0, S.rimDark))
    lg.ellipse("fill", 0, 0, rx, ry)
    -- from the base colour at ~85% size to a light core, nudged up-left
    for i = 0, S.steps do
        local t = i / S.steps
        lg.setColor(lightMix(fill, S, t))
        local k = 0.86 - 0.5 * t
        lg.ellipse("fill", -rx * 0.12 * t, -ry * 0.12 * t, rx * k, ry * k)
    end
end

-- band: a rectangle with rounded ends, half-length rx, half-height ry
-- (round = corner radius, default ry: fully round ends)
local function band(kit, rx, ry, fill, round)
    local r = math.min(round or ry, ry)
    color(kit.colors.outline)
    lg.rectangle("fill", -rx - kit.ow, -ry - kit.ow, 2 * (rx + kit.ow), 2 * (ry + kit.ow), r + kit.ow, r + kit.ow)
    color(fill)
    lg.rectangle("fill", -rx, -ry, 2 * rx, 2 * ry, r, r)
end

-- stripes along a band (a rolled cloth's folds): n lines along its length, each
-- a dark fold with a light edge
local function stripes(kit, rx, ry, n, col, light, w)
    w = w or 1.2
    for i = 1, n do
        local y = -ry + 2 * ry * i / (n + 1)
        color(col or kit.colors.outline)
        lg.rectangle("fill", -rx * 0.95, y - w / 2, rx * 1.9, w, w / 2, w / 2)
        if light then
            color(light)
            lg.rectangle("fill", -rx * 0.9, y + 0.6, rx * 1.8, 1)
        end
    end
end

-- arc: a strap curving round a centre (0,0) at radius r, from a1 to a2 (degrees,
-- 0 = +x, 90 = +y), width w, outlined
local function arc(kit, r, a1, a2, w, fill)
    local pts = {}
    local n = 16
    for i = 0, n do
        local a = math.rad(a1 + (a2 - a1) * i / n)
        pts[#pts + 1] = r * math.cos(a)
        pts[#pts + 1] = r * math.sin(a)
    end
    lg.setLineJoin("bevel")
    color(kit.colors.outline)
    lg.setLineWidth(w + 2)
    lg.line(pts)
    color(fill)
    lg.setLineWidth(w)
    lg.line(pts)
    lg.setLineWidth(1)
end

-- helmet: oval with a soft darker middle, like the game's
local function helmet(kit, rx, ry)
    local c = kit.colors
    local painted = piece(kit, "head")
    if painted then return drawPiece(painted, 0, 0) end
    -- a unit mod's own headgear (italianBlackshirts' bustina): it draws it
    -- here, centred on the head, facing +y
    if kit.parts.helmet.draw then return kit.parts.helmet.draw(kit, rx, ry) end
    if kit.parts.helmet.style == "uncovered" then
        -- Crown and ears seen from above, with the uncovered forehead facing +y.
        for _, side in ipairs({ -1, 1 }) do
            color(c.hairShade)
            lg.ellipse("fill", side * 6.6, 1.9, 2.3, 3.15)
            color(c.skinShade)
            lg.ellipse("fill", side * 7.05, 2.1, 1.2, 2.05)
        end
        color(c.hairShade)
        lg.ellipse("fill", 0, 1, rx, ry)
        color(c.skin)
        lg.ellipse("fill", 0, 1.6, rx - 0.8, ry - 1)
        R.meshShape(kit.parts.helmet.crown,
            { fill = c.hair, light = c.hairLight, edge = c.hairShade, edgeW = 1.25, cx = -2.2, cy = -3.1 })
        color(c.hairLight)
        lg.setLineWidth(1.1)
        lg.line(-5, -2, -3.6, -5.3, -0.6, -7)
        lg.line(-1.7, 0.6, 0.1, -3.3, 3.3, -5.9)
        lg.setLineWidth(1)
        return
    end
    if kit.parts.helmet.style == "sidecap" then
        -- Crew side cap: tapered front, with ochre piping along the fold.
        R.meshShape({ -8.5, -3.6, -6.1, -7.9, -2.5, -9.2, 3.8, -8.5, 7.7, -5.1,
            8.5, -0.2, 7.5, 4.5, 3.4, 8.6, 0.7, 11.5, -4.7, 8.2, -7.8, 4.1 },
            { fill = c.helmetDark, light = c.helmet, edge = c.helmetOutline, edgeW = 1.7,
                cx = 0, cy = 3.4 })
        local piping = { -6.4, -1.8, -4.6, -4.6, -1.1, -6.4, 2.7, -5.8, 5.6, -3.8, 6.5, -1.2 }
        lg.setLineJoin("bevel")
        color(c.helmetOutline)
        lg.setLineWidth(2.7)
        lg.line(piping)
        color(c.capPiping)
        lg.setLineWidth(1.55)
        lg.line(piping)
        lg.setLineWidth(1)
        return
    end
    if kit.parts.helmet.style == "felt" then
        -- (volks_idle / proneAim: a soft grey felt brim and a pinched crown.)
        color(c.helmetOutline)
        lg.ellipse("fill", 0, 0.8, rx + 3.8, ry + 3.7)
        color(c.hatBrim)
        lg.ellipse("fill", 0, 0.8, rx + 2.3, ry + 2.4)
        color(c.hatBand)
        lg.ellipse("fill", 0, -0.3, rx + 0.6, ry + 0.65)
        for i = 0, 5 do
            local t = i / 5
            local s = 0.94 - 0.45 * t
            lg.setColor(mix(c.helmet, 1, t * 0.16))
            lg.ellipse("fill", -0.4 * t, 1.0 * t, rx * s, ry * s)
        end
        color(c.helmetDark)
        lg.setLineStyle("smooth")
        lg.setLineWidth(1.8)
        lg.setLineJoin("bevel")
        lg.line(-4.1, -4, -3.4, -1.8, -3.6, 1.2, -4.8, 3.9)
        lg.line(4.3, -4.6, 3.6, -1.5, 3.7, 1.2, 4.8, 3.2)
        lg.setLineWidth(1)
        return
    end
    if kit.parts.helmet.style == "peaked" then
        -- the officer's peaked cap (luminance dumps of officer_idle / rally3):
        -- a big grey crown with only a black edge round the sides and back (no
        -- brim ring shows there), and one black visor at the front (+y) that
        -- narrows to a blunt point ~5.5 px past the crown. The crown is lightest
        -- a little behind its middle, away from the visor.
        local b = kit.parts.helmet.brim
        -- the visor has a curved, blunt lip facing +y
        local tip, w0, y0 = b.tip, b.w, b.base
        local vis = {
            -w0, y0, -w0 * 0.88, y0 + (tip - y0) * 0.45, -w0 * 0.62, y0 + (tip - y0) * 0.8,
            -w0 * 0.30, tip, w0 * 0.30, tip,
            w0 * 0.62, y0 + (tip - y0) * 0.8, w0 * 0.88, y0 + (tip - y0) * 0.45, w0, y0,
        }
        color(c.helmetOutline or c.outline)
        lg.polygon("fill", vis)
        lg.ellipse("fill", 0, 0, rx + kit.ow, ry + kit.ow)
        color(c.brim) -- the visor's top, a shade off black, inside a 1.4 px edge
        local inner = {}
        local cy = (y0 + tip) * 0.5
        for i = 1, #vis, 2 do
            inner[i] = vis[i] * 0.72
            inner[i + 1] = cy + (vis[i + 1] - cy) * 0.6
        end
        lg.polygon("fill", inner)
        color(c.helmetOutline or c.outline)
        lg.ellipse("fill", 0, 0, rx + 0.6, ry + 0.6)
        -- the crown: a thin dark rim, then flat mid grey, a lighter core set
        -- back from the visor
        local er, eg, eb = R.hex(c.helmetDark)
        local cr, cg, cb = R.hex(c.helmet)
        for i = 0, 7 do
            local t = i / 7
            local s = math.sqrt(t)
            lg.setColor(er + (cr - er) * s, eg + (cg - eg) * s, eb + (cb - eb) * s, 1)
            local k = 1 - t * 0.62
            lg.ellipse("fill", 0, -ry * 0.18 * t, rx * k, ry * k)
        end
        return
    end
    if kit.parts.helmet.style == "beret" then
        -- our commando's beret: a soft round cap pulled down to one side (+x),
        -- over a dark head; a darker rolled rim on the high side, a light
        -- crown fold, and a small brass badge at the front-left
        -- (not helmet-shaped; a flatter, squarer cloth shape) the beret
        -- is a rounded rectangle, wider than long, tipped a little, its corners
        -- soft like cloth
        local b = kit.parts.helmet.beret
        local ow = kit.ow
        color(c.helmetOutline or c.outline)
        lg.ellipse("fill", 0, 0, rx + ow, ry + ow)
        color(c.hair)
        lg.ellipse("fill", 0, 0, rx, ry)
        lg.push()
        lg.translate(b.dx, b.dy)
        lg.rotate(math.rad(b.angle or 0))
        local w, h, r = b.w, b.h, b.round
        color(c.helmetOutline or c.outline)
        lg.rectangle("fill", -w / 2 - ow, -h / 2 - ow, w + 2 * ow, h + 2 * ow, r + ow, r + ow, 12)
        color(c.beretDark)
        lg.rectangle("fill", -w / 2, -h / 2, w, h, r, r, 12)
        local er, eg, eb = R.hex(c.beret)
        local lr, lgr, lb = R.hex(c.beretLight)
        for i = 0, 6 do
            local t = i / 6
            lg.setColor(er + (lr - er) * t * 0.5, eg + (lgr - eg) * t * 0.5, eb + (lb - eb) * t * 0.5, 1)
            -- flat cloth: the light spreads wide, a little up-left
            local k = 0.88 - t * 0.4
            lg.rectangle("fill", -w / 2 * k - t * 0.8, -h / 2 * k - t * 0.8, w * k, h * k, r * k, r * k, 12)
        end
        lg.pop()
        if b.badge then
            color(c.outline)
            lg.circle("fill", b.badge[1], b.badge[2], 1.9)
            color(c.badge)
            lg.circle("fill", b.badge[1], b.badge[2], 1.2)
        end
        return
    end
    color(c.helmetOutline or c.outline)
    lg.ellipse("fill", 0, 0, rx + kit.ow, ry + kit.ow)
    local er, eg, eb = R.hex(c.helmet)
    local cr, cg, cb = R.hex(c.helmetDark)
    local steps = 8
    for i = 0, steps do
        local t = i / steps
        lg.setColor(er + (cr - er) * t, eg + (cg - eg) * t, eb + (cb - eb) * t, 1)
        -- the dark is a soft spot towards the front (+y, where the soldier faces),
        -- as in the game's helmets
        local k = 1 - t * 0.62
        lg.ellipse("fill", 0, t * ry * 0.28, rx * k, ry * k)
    end
end

-- ---------------------------------------------------------
-- Arms: one continuous tapered shape shoulder -> elbow -> hand
-- ---------------------------------------------------------
-- Filled hull of two circles (x1,y1,r1) and (x2,y2,r2): a tapered capsule.
local function taper(x1, y1, r1, x2, y2, r2)
    local dx, dy = x2 - x1, y2 - y1
    local d = math.sqrt(dx * dx + dy * dy)
    lg.circle("fill", x1, y1, r1)
    lg.circle("fill", x2, y2, r2)
    if d <= math.abs(r1 - r2) + 0.01 then return end
    local th = math.atan2(dy, dx)
    local phi = math.acos((r1 - r2) / d)
    local a1, a2 = th + phi, th - phi
    lg.polygon("fill",
        x1 + r1 * math.cos(a1), y1 + r1 * math.sin(a1),
        x2 + r2 * math.cos(a1), y2 + r2 * math.sin(a1),
        x2 + r2 * math.cos(a2), y2 + r2 * math.sin(a2),
        x1 + r1 * math.cos(a2), y1 + r1 * math.sin(a2))
end

local function fillPoly(pts)
    local ok, tris = pcall(love.math.triangulate, pts)
    if ok then for _, t in ipairs(tris) do lg.polygon("fill", t) end else lg.polygon("fill", pts) end
end

-- ---------------------------------------------------------
-- Camouflage (kit.camo): small blotches scattered over the
-- cloth, masked to the shape just drawn. The spots are made once per kit
-- from a fixed seed, in the space the shape is drawn in, so a sleeve keeps
-- its pattern between frames that place it alike.
--   kit.camo = { seed, density (spots per px²), spots = { {tone, share,
--                rMin, rMax}, ... } }
-- ---------------------------------------------------------
local function camoSpots(kit)
    local C = kit.camo
    if C._spots then return C._spots end
    local rng = love.math.newRandomGenerator(C.seed or 1)
    local list, area = {}, 150 * 150
    local total = 0
    for _, s in ipairs(C.spots) do total = total + s[2] end
    for _ = 1, math.floor(area * (C.density or 0.06)) do
        local pick, acc = rng:random() * total, 0
        local s = C.spots[1]
        for _, t in ipairs(C.spots) do
            acc = acc + t[2]
            if pick <= acc then s = t break end
        end
        local r = s[3] + (s[4] - s[3]) * rng:random()
        -- squat, square-ish blots with
        -- round corners, not thin turned ellipses
        list[#list + 1] = { rng:random() * 150 - 75, rng:random() * 150 - 75, r, r * (0.75 + 0.25 * rng:random()),
            0, s[1] }
    end
    C._spots = list
    return list
end

-- spots over the shape drawn by fn, inside the box x0..x1, y0..y1
local function camo(kit, fn, x0, y0, x1, y1)
    if not kit.camo then return end
    lg.stencil(fn, "replace", 1)
    lg.setStencilTest("greater", 0)
    local margin = kit.camo.margin or 3
    for _, s in ipairs(camoSpots(kit)) do
        if s[1] > x0 - margin and s[1] < x1 + margin and s[2] > y0 - margin and s[2] < y1 + margin then
            local r, g, b = R.hex(kit.colors[s[6]] or s[6])
            lg.setColor(r, g, b, 1)
            lg.rectangle("fill", s[1] - s[3], s[2] - s[4], s[3] * 2, s[4] * 2, s[4] * 0.5, s[4] * 0.5)
        end
    end
    lg.setStencilTest()
end
-- a tapered segment's spots
local function camoTaper(kit, p, q)
    if not kit.camo then return end
    local m = math.max(p[3], q[3])
    camo(kit, function() taper(p[1], p[2], p[3], q[1], q[2], q[3]) end,
        math.min(p[1], q[1]) - m, math.min(p[2], q[2]) - m, math.max(p[1], q[1]) + m, math.max(p[2], q[2]) + m)
end

-- ---------------------------------------------------------
-- Hands. Measured from the game's sprites (12x crops): a hand is skin shapes
-- on a #333333 backing that bumps around each of them. Three kinds:
--   fist  separate finger bars (~2 x 5-7 px, light in the middle, darker at
--         the ends), stacked, plus a thumb bar behind them or across the side
--   palm  open hand: narrow wrist, square palm, short finger notches in front
--   hook  curled fingers: one curved bar
-- Local frame: +x = from the wrist towards the fingertips.
-- ---------------------------------------------------------
-- skin bar centred on (x,y), long along local y (length len, thickness th)
local function bar(kit, x, y, len, th, pass, angle)
    lg.push()
    lg.translate(x, y)
    lg.rotate(angle or 0)
    if pass == 1 then
        local e = kit.hand.edge
        color(kit.colors.outline)
        lg.rectangle("fill", -th / 2 - e, -len / 2 - e, th + 2 * e, len + 2 * e, th / 2 + e, th / 2 + e)
    else
        color(kit.colors.skinShade)
        lg.rectangle("fill", -th / 2, -len / 2, th, len, th / 2, th / 2)
        color(kit.colors.skin)
        lg.rectangle("fill", -th / 2, -len * 0.32, th, len * 0.64, th / 2, th / 2)
    end
    lg.pop()
end

-- spec = { bars = n, len = finger length, thumb = "back" | "side" | nil, fan = deg between bars }
local function fist(kit, spec)
    local s = kit.hand
    local n, len, th, gap = spec.bars or 3, spec.len or s.fingerLen, spec.th or s.fingerTh, spec.gap or s.fingerGap
    local step = th + gap
    local x0 = -(n - 1) * step / 2
    -- the fist's dark mass behind the fingers (the game's fists are a solid
    -- dark block with the finger bars inside, ~14x12 px)
    local e, m = s.edge, s.mass or 1.2
    local bx0, bx1 = x0 - th / 2 - e - m, -x0 + th / 2 + e + m
    local by0, by1 = -len / 2 - e - m * 0.5, len / 2 + e + m * 0.5
    if spec.thumb == "back" then bx0 = bx0 - step end
    if spec.thumb == "side" then by1 = by1 + th + e end
    color(kit.colors.outline)
    lg.rectangle("fill", bx0, by0, bx1 - bx0, by1 - by0, 3, 3)
    for pass = 1, 2 do
        for i = 1, n do
            local off = (i - (n + 1) / 2)
            bar(kit, x0 + (i - 1) * step, off * (spec.slide or 0), len, th, pass, math.rad((spec.fan or 0) * off))
        end
        if spec.thumb == "back" then
            bar(kit, x0 - step, -len * 0.2, len * 0.5, th, pass)
        elseif spec.thumb == "side" then
            bar(kit, 0, len / 2 + th, (n - 1) * step + th, th, pass, math.pi / 2)
        end
    end
end

-- open hand: wrist neck, palm, finger notches on the front edge, thumb bump
local function palm(kit, spec)
    local c, e = kit.colors, kit.hand.edge
    local w, h = spec.w or 9, spec.h or 9
    for pass = 1, 2 do
        local g = pass == 1 and e or 0
        color(pass == 1 and c.outline or c.skin)
        lg.rectangle("fill", -w / 2 - 3 - g, -2.5 - g, 4 + 2 * g, 5 + 2 * g)                    -- wrist
        lg.rectangle("fill", -w / 2 - g, -h / 2 - g, w + 2 * g, h + 2 * g, 1.5 + g, 1.5 + g)     -- palm
        lg.rectangle("fill", -w / 2 - g, -h / 2 - 2.5 - g, w * 0.45 + 2 * g, 3 + 2 * g, 1 + g, 1 + g) -- thumb bump
    end
    color(c.outline)
    for i = 1, 2 do -- finger gaps cut into the front edge
        local y = -h / 2 + h * i / 3
        lg.rectangle("fill", w / 2 - 2.5, y - 0.5, 2.5, 1)
    end
    color(c.skinShade)
    lg.rectangle("fill", -w / 2, h / 2 - 1, w, 1)
end

-- curled fingers: an arch bulging back towards the wrist, the fingertips
-- curling away (open towards +x), as in the game's reaching reload hand
local function hook(kit, spec)
    local c, e = kit.colors, kit.hand.edge
    local r, th = spec.r or 5, spec.th or 3
    lg.setLineStyle("rough")
    -- the arch's back sits on the wrist point; its legs reach forward (+x)
    for pass = 1, 2 do
        color(pass == 1 and c.outline or c.skin)
        lg.setLineWidth(th + (pass == 1 and 2 * e or 0))
        lg.arc("line", "open", r, 0, r, math.pi * 0.5, math.pi * 1.5, 12)
    end
    lg.setLineWidth(1)
end

local function drawHand(kit, x, y, ang, spec)
    spec = spec or {}
    lg.push()
    lg.translate(x, y)
    lg.rotate(ang)
    local kind = spec.kind or "fist"
    if kind == "none" then -- hidden behind the other hand
    elseif kind == "palm" then palm(kit, spec)
    elseif kind == "hook" then hook(kit, spec)
    else fist(kit, spec) end
    lg.pop()
end

-- arm = { shoulder, elbow, mid (optional bend in the forearm), hand = {x,y},
--         open = bool, tone =, handSize = {w=,h=} }
-- The whole arm is outlined once (outline pass under the fill pass), so there
-- is no line at the elbow; a light outlined cap on the shoulder end gives the
-- round top-of-the-arm look of the game's sprites.
-- Painted arm pieces: the forearm from the elbow (or foreFrom) to the hand,
-- the upper arm from the shoulder to the elbow over it (under it for
-- foreTop). part = "upper" / "fore" draws one of them. False when this side
-- has no painted pieces, and the rig draws the arm.
local function drawArmband(kit, p, q)
    local a, c = kit.arm, kit.colors
    local dx, dy = q[1] - p[1], q[2] - p[2]
    local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
    local ux, uy = dx / len, dy / len
    local reach = math.max(p[3], q[3]) + 1
    local nx, ny = -uy * reach, ux * reach
    local x, y = q[1] - ux * 1.3, q[2] - uy * 1.3
    local function strip(from, to, col)
        color(col)
        lg.polygon("fill", x + ux * from + nx, y + uy * from + ny, x + ux * to + nx, y + uy * to + ny,
            x + ux * to - nx, y + uy * to - ny, x + ux * from - nx, y + uy * from - ny)
    end
    lg.stencil(function() taper(p[1], p[2], p[3], q[1], q[2], q[3]) end, "replace", 1)
    lg.setStencilTest("equal", 1)
    local width = a.bandHalfWidth or 2.9
    strip(-width, width, c.armbandShade)
    local inner = width - 0.95
    if a.bandStripes then
        for i, stripe in ipairs(a.bandStripes) do
            strip(-inner + (i - 1) * 2 * inner / 3, -inner + i * 2 * inner / 3, stripe)
        end
    else
        strip(-inner, inner, c.armband)
    end
    lg.setStencilTest()
end

local drawRigArm
local function paintedArm(kit, arm, part, bodyAngle)
    local upper, mirrorU = sidePiece(kit, "upperArm", arm.side)
    local fore, mirrorF = sidePiece(kit, "forearm", arm.side)
    if not (upper or fore) then return false end
    local a, radii = kit.arm, arm.radii
    local rs = radii and radii[1] or a.shoulderR
    local re = radii and radii[2] or a.elbowR
    local rw = radii and radii[3] or a.wristR
    local function missing(half)
        local split = setmetatable({ foreTop = true, upperTop = false, sleeveShape = false }, { __index = arm })
        drawRigArm(kit, split, bodyAngle, half)
    end
    local S, E, H = arm.shoulder, arm.elbow, arm.hand
    local F = arm.foreFrom or E
    local function drawUpper()
        if part == "fore" then return end
        if not upper then return missing("upper") end
        drawSleeve(upper, S, E, mirrorU, rs / a.shoulderR, re / a.elbowR)
        -- A pose-only armband (French prone poses) isn't baked into either
        -- upper arm on the sheet because it appears on different sides.
        if arm.band and not kit.arm.bandSide then
            drawArmband(kit, { S[1], S[2], rs }, { E[1], E[2], re })
        end
    end
    local joined = not (arm.foreFrom or arm.upperTop or arm.foreTop) and part == nil
    local function drawFore()
        if part == "upper" then return end
        if not fore then return missing("fore") end
        local wrist = H
        local grip = arm.grip or {}
        local gap = grip.gap or (grip.map and soldierHands.gap(grip.map))
        if gap and gap > 0 and not a.bare and fore.by then
            local dx, dy = H[1] - F[1], H[2] - F[2]
            local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
            -- The template's sleeve centre ends 12% short of the hand.
            local back = math.min(0.8, (gap + rw + kit.ow - (fore.by - fore.ay) * 0.12) / len)
            wrist = { H[1] - dx * back, H[2] - dy * back }
        end
        drawSleeve(fore, F, wrist, mirrorF, (arm.foreR or re) / a.elbowR, rw / a.wristR, joined)
    end
    if joined and fore then
        -- The forearm melts into the upper arm at the elbow. A bent elbow reaches past the upper arm:
        -- the same sleeve, solid, goes under both, so the ground never shows through there.
        joined = false
        drawFore()
        joined = true
        drawUpper()
        drawFore()
    elseif arm.foreTop then drawUpper(); drawFore() else drawFore(); drawUpper() end
    return true
end

local function drawArm(kit, arm, bodyAngle, part)
    if kit.images and paintedArm(kit, arm, part, bodyAngle) then return end
    return drawRigArm(kit, arm, bodyAngle, part)
end

drawRigArm = function(kit, arm, bodyAngle, part)
    local a, c, ow = kit.arm, kit.colors, kit.ow
    if arm.sleeveShape and kit.name == "officer" then
        R.meshShape(arm.sleeveShape, { fill = c.uniformShade, light = c.uniformLight,
            edge = c.outline, edgeW = 1.35, cx = 13.5, cy = -1 })
        return
    end
    local S, E, H = arm.shoulder, arm.elbow, arm.hand
    -- foreFrom: a folded arm. The forearm starts at that point (not at the
    -- elbow) and the upper arm is drawn on top of it, hiding the forearm's first
    -- part, like an elbow pointing at the viewer (reload2/5: the arm doesn't read
    -- as one long block)
    local F = arm.foreFrom
    local last = arm.mid or F or E -- the point the hand's forearm piece starts from
    -- chain of (x, y, radius) from the shoulder to the wrist
    -- per-pose thickness override: radii = { shoulder, elbow, wrist }
    local rs, re, rw = a.shoulderR, a.elbowR, a.wristR
    if arm.radii then rs, re, rw = arm.radii[1], arm.radii[2], arm.radii[3] end
    -- where the sleeve ends: a fist sets a gap (the sleeve's outlined end stops
    -- that far from the hand point, leaving a sliver of ground like the game);
    -- otherwise the forearm runs just under the hand
    local hx = H[1] - (H[1] - last[1]) * 0.12
    local hy = H[2] - (H[2] - last[2]) * 0.12
    local gap = arm.grip and arm.grip.map and soldierHands and soldierHands.gap(arm.grip.map)
    if arm.grip and arm.grip.gap ~= nil then gap = arm.grip.gap end -- pose override (0 = none)
    -- (the hand joins the arm) a bare forearm has no sleeve end
    -- to stop short: the skin runs on to the hand, whose edge makes the thin
    -- wrist line the game draws
    if gap and gap > 0 and not a.bare then
        local dx, dy = H[1] - last[1], H[2] - last[2]
        local len = math.sqrt(dx * dx + dy * dy)
        local back = math.min(gap + rw + ow, len * 0.8)
        hx, hy = H[1] - dx / len * back, H[2] - dy / len * back
    end
    local fill = tone(kit, arm.tone or "uniform")
    local edge = tone(kit, arm.edge or "outline")
    local SH = kit.shading or R.SHADE
    local clothCamo = kit.camo and not kit.camo.trousersOnly
    -- a segment shaded across its width: darker rim, lighter middle
    local function shadedSegment(p, q, forearm)
        local separate = forearm and a.forearmTone
        local col = separate and tone(kit, a.forearmTone) or fill
        local sh = separate and a.forearmShading or SH
        lg.setColor(mix(col, 0, sh.rimDark))
        taper(p[1], p[2], p[3], q[1], q[2], q[3])
        for i = 0, sh.steps do
            local t = i / sh.steps
            local k = 0.8 - 0.5 * t
            lg.setColor(lightMix(col, sh, t))
            taper(p[1], p[2], p[3] * k, q[1], q[2], q[3] * k)
        end
        if clothCamo and not separate then camoTaper(kit, p, q) end
    end
    -- kit.arm.bare: sleeves rolled up above the elbow (the sarge, 8x crop of
    -- sarge_reload3): the forearm is flat skin inside the arm's black edge, and
    -- the short sleeve over it has its own edge and a darker rolled cuff
    local bare = a.bare
    local function bareSegment(p, q)
        color(c.skinShade)
        taper(p[1], p[2], p[3], q[1], q[2], q[3])
        color(c.skin)
        taper(p[1], p[2], p[3] * 0.75, q[1], q[2], q[3] * 0.75)
    end
    local function forearmSegments(pts, first)
        for i = first, #pts - 1 do
            if bare then bareSegment(pts[i], pts[i + 1]) else shadedSegment(pts[i], pts[i + 1], true) end
        end
        if a.cuffSeam then
            local p, q = pts[#pts - 1], pts[#pts]
            -- (luft_reload3 / officer_reload3: a dark seam at the wrist.)
            local dx, dy = q[1] - p[1], q[2] - p[2]
            local d = math.sqrt(dx * dx + dy * dy)
            if d > 2 then
                local t = math.min(2.7 / d, 0.48)
                local x, y = q[1] - dx * t, q[2] - dy * t
                local nx, ny = dy / d * q[3], -dx / d * q[3]
                color(edge)
                lg.setLineWidth(1.4)
                lg.line(x + nx, y + ny, x - nx, y - ny)
                lg.setLineWidth(1)
            end
        end
    end
    local function sleeveEdge(p, q)
        color(edge)
        taper(p[1], p[2], p[3] + ow * 0.75, q[1], q[2], q[3] + ow * 0.75)
    end
    local function cuff(p, q)
        local dx, dy = q[1] - p[1], q[2] - p[2]
        local d = math.max(0.01, math.sqrt(dx * dx + dy * dy))
        local back = math.min(a.cuffW or 2.6, d * 0.4)
        local bx, by = q[1] - dx / d * back, q[2] - dy / d * back
        lg.setColor(mix(fill, 0, SH.rimDark))
        taper(bx, by, q[3] * 0.98, q[1], q[2], q[3])
        lg.setColor(mix(fill, 0, 0.3))
        taper(bx, by, q[3] * 0.7, q[1], q[2], q[3] * 0.72)
        -- the fold line where the roll starts
        color(edge)
        lg.setLineWidth(1)
        local nx, ny = -dy / d * q[3], dx / d * q[3]
        lg.line(bx + nx, by + ny, bx - nx, by - ny)
    end
    -- the upper arm: all sleeve, or (bare) skin with the short sleeve over
    -- its first part (kit.arm.sleeve = how much of it the sleeve covers)
    local function upperArm(p, q, k)
        if a.smockShoulder then
            local t = a.smockShoulder
            local m = { p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t }
            shadedSegment(p, q, true)
            return shadedSegment(p, m)
        end
        if not bare then
            shadedSegment(p, q)
            if arm.band and part ~= "fore" then drawArmband(kit, p, q) end
            return
        end
        bareSegment(p, q)
        k = k or a.sleeve or 0.7
        local m = { p[1] + (q[1] - p[1]) * k, p[2] + (q[2] - p[2]) * k, p[3] + (q[3] - p[3]) * k }
        sleeveEdge(p, m)
        shadedSegment(p, m)
        cuff(p, m)
    end
    if F then
        local fore = { { F[1], F[2], arm.foreR or re } }
        if arm.mid then fore[#fore + 1] = { arm.mid[1], arm.mid[2], (re + rw) / 2 } end
        fore[#fore + 1] = { hx, hy, rw }
        local upper = { { S[1], S[2], rs }, { E[1], E[2], re } }
        -- arm.foreTop (pinned): the other way round, the forearm (with its own
        -- outline) lies over the upper arm; part splits them as below
        if arm.foreTop then
            if part ~= "fore" then
                color(edge)
                taper(S[1], S[2], rs + ow, E[1], E[2], re + ow)
                upperArm(upper[1], upper[2], 1)
            end
            if part ~= "upper" then
                color(edge)
                for i = 1, #fore - 1 do
                    local p, q = fore[i], fore[i + 1]
                    taper(p[1], p[2], p[3] + ow, q[1], q[2], q[3] + ow)
                end
                forearmSegments(fore, 1)
            end
            return
        end
        -- Draw the outline of both sections. Idle also joins the offset
        -- centres with cloth around the outside of the elbow.
        local joinElbow = arm.crease == "fold" and not bare
        local elbow, foreStart = upper[2], fore[1]
        color(edge)
        for _, seg in ipairs({ fore, upper }) do
            for i = 1, #seg - 1 do
                local p, q = seg[i], seg[i + 1]
                taper(p[1], p[2], p[3] + ow, q[1], q[2], q[3] + ow)
            end
        end
        if joinElbow then
            taper(elbow[1], elbow[2], elbow[3] + ow, foreStart[1], foreStart[2], foreStart[3] + ow)
            shadedSegment(elbow, foreStart, true)
        end
        forearmSegments(fore, 1)
        if not joinElbow then
            local rim = 0.8
            if arm.crease == "edge" or arm.crease == "fold" then
                color(edge)
                rim = 1.3
            else
                lg.setColor(mix(fill, 0, 0.35))
            end
            taper(S[1], S[2], rs + rim, elbow[1], elbow[2], re + rim)
        end
        -- (sarge idle / reload8: the folded arm shows more cloth;
        -- the whole upper arm is sleeve, only the forearm under it is skin)
        upperArm(upper[1], upper[2], 1)
        if joinElbow then
            -- (8x crops of feld_idle / luft_idle) the inner crease stops
            -- before the outer edge, leaving fabric around the bend.
            local dx, dy = S[1] - elbow[1], S[2] - elbow[2]
            local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
            local ux, uy = dx / len, dy / len
            local x, y = (elbow[1] + foreStart[1]) / 2, (elbow[2] + foreStart[2]) / 2
            local fold = math.min(elbow[3], foreStart[3]) + 1.2
            color(edge)
            lg.setLineWidth(1.4)
            lg.line(x, y, x + ux * fold, y + uy * fold)
            lg.setLineWidth(1)
        end
        return
    end
    local chain = { { S[1], S[2], rs }, { E[1], E[2], re } }
    if arm.mid then chain[#chain + 1] = { arm.mid[1], arm.mid[2], (re + rw) / 2 } end
    chain[#chain + 1] = { hx, hy, rw }
    local sl = arm.sleeve
    -- arm.upperTop (German pinned: the forearm goes UNDER; 10x crop
    -- of axis / ss_pinned): the forearm first, then a dark band of shadow
    -- the upper arm casts on it, then the upper arm over both with its own
    -- outline, its end a round lobe over the elbow
    if arm.upperTop and not bare then
        color(edge)
        for i = 2, #chain - 1 do
            local p, q = chain[i], chain[i + 1]
            taper(p[1], p[2], p[3] + ow, q[1], q[2], q[3] + ow)
        end
        forearmSegments(chain, 2)
        if part == "fore" then return end -- (the redraw over the helmet)
        local p, q = chain[1], chain[2]
        -- the shadow only on the forearm (masked to it)
        lg.stencil(function()
            for i = 2, #chain - 1 do
                local a1, b1 = chain[i], chain[i + 1]
                taper(a1[1], a1[2], a1[3], b1[1], b1[2], b1[3])
            end
        end, "replace", 1)
        lg.setStencilTest("greater", 0)
        lg.setColor(mix(fill, 0, 0.55))
        taper(p[1], p[2], p[3] + ow + 2, q[1], q[2], q[3] + ow + 2)
        lg.setStencilTest()
        color(edge)
        taper(p[1], p[2], p[3] + ow, q[1], q[2], q[3] + ow)
        upperArm(p, q)
        return
    end
    -- arm.foreTop (pinned: the hand laid on the head): the forearm lies
    -- over the upper arm, with its own outline across the elbow. part =
    -- "upper" / "fore" draws one half, so the upper arm can go under the
    -- helmet and the forearm over it
    if arm.foreTop then
        if part ~= "fore" then
            color(edge)
            taper(chain[1][1], chain[1][2], chain[1][3] + ow, chain[2][1], chain[2][2], chain[2][3] + ow)
            -- arm.upperTone: the upper arm in another tone (German pinned:
            -- the dark band of sleeve showing above the forearm)
            local f0 = fill
            if arm.upperTone then fill = tone(kit, arm.upperTone) end
            upperArm(chain[1], chain[2], sl and math.min(sl, 1))
            fill = f0
        end
        if part ~= "upper" then
            color(edge)
            for i = 2, #chain - 1 do
                local p, q = chain[i], chain[i + 1]
                taper(p[1], p[2], p[3] + ow, q[1], q[2], q[3] + ow)
            end
            forearmSegments(chain, 2)
            if bare and sl and sl > 1 then
                local p, q = chain[2], chain[3]
                local t = sl - 1
                local m = { p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t }
                sleeveEdge(p, m)
                shadedSegment(p, m)
                cuff(p, m)
            end
        end
        return
    end
    -- 1: outline of the whole arm, so the silhouette is one shape
    color(edge)
    for i = 1, #chain - 1 do
        local p, q = chain[i], chain[i + 1]
        taper(p[1], p[2], p[3] + ow, q[1], q[2], q[3] + ow)
    end
    -- arm.oneShape (no little cuts; German pinned: the arm with
    -- the hidden hand is one smooth blob): each shading layer is laid over
    -- the whole chain before the next, so no segment's rim shows on another
    if arm.oneShape and not bare and not a.forearmTone then
        lg.setColor(mix(fill, 0, SH.rimDark))
        for i = 1, #chain - 1 do
            local p, q = chain[i], chain[i + 1]
            taper(p[1], p[2], p[3], q[1], q[2], q[3])
        end
        for s = 0, SH.steps do
            local t = s / SH.steps
            local k = 0.8 - 0.5 * t
            lg.setColor(lightMix(fill, SH, t))
            for i = 1, #chain - 1 do
                local p, q = chain[i], chain[i + 1]
                taper(p[1], p[2], p[3] * k, q[1], q[2], q[3] * k)
            end
        end
        if clothCamo then
            for i = 1, #chain - 1 do camoTaper(kit, chain[i], chain[i + 1]) end
        end
        return
    end
    -- 2: forearm, then the upper arm over it (checked in game: the
    --    game's upper arm lies over the forearm, and there's no outline cutting
    --    across the elbow; the old forearm-on-top with its own edge made a cut)
    forearmSegments(chain, 2)
    -- arm.sleeve (pose): how far the rolled sleeve reaches, overriding the
    -- kit's; above 1 it runs on past the elbow down that much of the forearm
    -- (sarge reload8: the cloth covers the elbow and half the forearm)
    upperArm(chain[1], chain[2], sl and math.min(sl, 1))
    if bare and sl and sl > 1 then
        local p, q = chain[2], chain[3]
        local t = sl - 1
        local m = { p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t }
        sleeveEdge(p, m)
        shadedSegment(p, m)
        cuff(p, m)
    end
    -- optional shoulder cap: a light outlined oval on top of the arm
    if a.capRx then
        lg.push()
        lg.translate(S[1], S[2])
        lg.rotate(math.rad(bodyAngle + 90))
        ellipse(kit, a.capRx, a.capRy, c.uniformLight)
        lg.pop()
    end
end

-- hands go on top of everything (arms, helmet), as in the game's sprites
-- The rig's ~30 measured hand shapes, sorted into the three a parts sheet
-- paints: a closed fist, an open hand, a hand round a grip or handle.
R.HAND_KIND = {
    palm = "handOpen", palmUp = "handOpen", spread = "handOpen", spread3 = "handOpen", point = "handOpen",
    jagerRunOpen = "handOpen", pistolFree = "handOpen",
    grip = "handGrip", pistolGrip = "handGrip", officerPistolGrip = "handGrip", sidearmGrip = "handGrip",
    knifeGrip = "handGrip", pinch = "handGrip", clamp = "handGrip", reloadReceiver = "handGrip",
    reloadMagazine = "handGrip", reloadGrab = "handGrip", hook = "handGrip",
}
-- Optional pictures are painted in the measured shape's local coordinates.
-- The three base pictures already depict mitten, palmUp and knifeGrip.
R.HAND_DETAIL = {
    fistDiag = "handDiag", fistSide = "handSide", fistStack = "handStack",
    fistWide = "handWide", fistFront = "handFront", fistEnd = "handEnd",
    grip = "handStock", hook = "handHook", knuckles = "handKnuckles",
    bag = "handBag", pinch = "handPinch", point = "handPoint", palm = "handPalm",
    spread = "handSpread", spread3 = "handSwing", fistBino = "handBino",
    knob = "handKnob", ball = "handBall", clamp = "handClamp",
    reloadReceiver = "handReceiver", reloadMagazine = "handClip", reloadGrab = "handGrab",
    pistolGrip = "handPistol", officerPistolGrip = "handOfficer", pistolFree = "handFree",
    sidearmGrip = "handSidearm", jagerRunOpen = "handRunOpen", jagerRunFist = "handRunFist",
}

function R.handPiece(arm, images)
    if not arm or not arm.hand then return end
    local grip = arm.grip or {}
    local map = grip.map
    if grip.hidden or grip.kind == "none" or (map == "wrap" and grip.under) then return end
    local detail = R.HAND_DETAIL[map]
    if detail and (not images or images[detail]) then return detail end
    -- Older rifle sheets painted this diagonal grip in handWide.
    if map == "reloadGrab" and images and images.handWide then return "handWide" end
    local base = R.HAND_KIND[map] or (grip.kind == "palm" and "handOpen") or "handFist"
    if not images or images[base] then return base end
    if images.handFist then return "handFist" end
end

-- A saved turn is relative to the original palm. Edge-on clip art has a
-- different rest angle. Keep the editor's turn intact for both render paths.
local function handDegrees(arm)
    return (arm.handAngle or 0) + (arm.grip and arm.grip.restAngle or 0)
end

local function paintedHand(kit, arm)
    local name = R.handPiece(arm, kit.images)
    if not name then return false end
    local H, grip = arm.hand, arm.grip or {}
    local angle, flip = math.rad(handDegrees(arm)), grip.flip
    if grip.map then
        -- The grip box is knifeGrip turned -90 degrees. Undo that turn
        -- before mirroring. The pointing finger at zero degrees faces up.
        if grip.map == "knifeGrip" then angle = angle + (flip and -1 or 1) * math.pi / 2 end
        if (grip.map == "point" or grip.map == "officerPistolGrip" or grip.map == "sidearmGrip")
            and name ~= R.HAND_DETAIL[grip.map] then angle = angle + math.pi end
    else
        local from = arm.mid or arm.foreFrom or arm.elbow
        if not arm.handAngle then angle = math.atan2(H[2] - from[2], H[1] - from[1]) end
        angle = angle - math.pi / 2
        if flip == nil then flip = arm.side == "left" end
    end
    drawPiece(kit.images[name], H[1], H[2], angle, flip and -1 or 1, 1)
    return kit.images[name]
end

local function drawArmHand(kit, arm)
    local H, last = arm.hand, arm.mid or arm.elbow
    if arm.grip and arm.grip.hidden then return end -- behind a prop
    local painted = kit.images and paintedHand(kit, arm)
    local grip = arm.grip
    -- proneAim's hand under the head: the rig's finger tips would stick out in the kit's skin, not in his painted one
    if not painted and grip and grip.map == "wrap" and grip.under and piece(kit, "handFist") then return end
    if painted or (grip and grip.map and soldierHands and
        soldierHands.draw(kit, grip.map, H[1], H[2], handDegrees(arm), grip.flip, grip.bare)) then
        if grip and grip.merge then
            -- Keep gloves and transparent centres intact. Bridge the wrist
            -- only for a painted hand whose centre matches the kit's skin.
            if painted then
                local rgb = painted.pivot
                local r, g, b = R.hex(kit.colors.skin)
                if not rgb or rgb[4] < 0.95 or math.abs(rgb[1]-r) + math.abs(rgb[2]-g) + math.abs(rgb[3]-b) > 0.12 then return end
            end
            local P = arm.mid or arm.foreFrom or arm.elbow
            local dx, dy = H[1] - P[1], H[2] - P[2]
            local d = math.max(0.01, math.sqrt(dx * dx + dy * dy))
            dx, dy = dx / d, dy / d
            local r = kit.arm.wristR * 0.8
            color(kit.colors.skin)
            taper(H[1] - dx * 8, H[2] - dy * 8, r, H[1] - dx * 2.5, H[2] - dy * 2.5, r)
        end
        return
    end
    drawHand(kit, H[1], H[2], arm.handAngle and math.rad(arm.handAngle) or math.atan2(H[2] - last[2], H[1] - last[1]),
        arm.grip)
end

local function drawPart(kit, p)
    local shape = kit.parts[p[1]] or {}
    local rx, ry = p.rx or shape.rx, p.ry or shape.ry
    -- measured sizes are the clean inside of each part; the game's parts also
    -- cover their dark crease lines, so grow round parts a little to overlap
    local grow = shape.grow or kit.grow or 0
    if rx then rx, ry = rx + grow, (ry or rx) + grow end
    lg.push()
    lg.translate(p[2], p[3])
    lg.rotate(math.rad(p[4] or 0))
    local kind = shape.kind or "ellipse"
    if shape.draw then
        shape.draw(kit)
    elseif kind == "band" then
        band(kit, rx, ry, tone(kit, p.tone or shape.tone), shape.round)
        if shape.stripes then
            stripes(kit, rx, ry, shape.stripes, shape.stripeTone and tone(kit, shape.stripeTone),
                shape.stripeLight and tone(kit, shape.stripeLight), shape.stripeW)
        end
    elseif kind == "poly" then
        -- an outlined flat shape: shape.pts = { x1, y1, x2, y2, ... } (part space);
        -- shape.top = a lighter band along the first edge
        local pts = shape.pts
        if not shape.noEdge then
            color(kit.colors.outline)
            lg.setLineJoin("bevel")
            lg.setLineWidth(shape.edgeW or kit.ow * 2)
            lg.polygon("line", pts)
            lg.setLineWidth(1)
        end
        color(tone(kit, p.tone or shape.tone))
        fillPoly(pts)
        if shape.top then
            color(tone(kit, shape.top))
            lg.setLineWidth(1.2)
            lg.line(pts[1], pts[2] + 0.9, pts[3], pts[4] + 0.9)
            lg.setLineWidth(1)
        end
    elseif kind == "curve" then
        -- a strap along a Bezier curve (shape.pts = control points), outlined,
        -- with a lighter line down its middle
        local line = love.math.newBezierCurve(shape.pts):render(4)
        lg.setLineJoin("bevel")
        color(kit.colors.outline)
        lg.setLineWidth(shape.w + 2 * (shape.edge or 1))
        lg.line(line)
        color(tone(kit, p.tone or shape.tone))
        lg.setLineWidth(shape.w)
        lg.line(line)
        if shape.shine then
            color(tone(kit, shape.shine))
            lg.setLineWidth(shape.w * 0.35)
            lg.line(line)
        end
        lg.setLineWidth(1)
    elseif kind == "arc" then
        arc(kit, shape.r, shape.a1, shape.a2, shape.w, tone(kit, p.tone or shape.tone))
    elseif kind == "mesh" then
        -- an outline of points filled as a shaded mesh (R.meshShape, below):
        -- shape.pts, shape.light (tone at the middle), shape.shine (stroke)
        R.meshShape(shape.pts, { fill = tone(kit, p.tone or shape.tone), light = shape.light and tone(kit, shape.light),
            edge = tone(kit, shape.edge or "outline"), edgeW = shape.edgeW or kit.ow, smooth = shape.smooth,
            cx = shape.cx, cy = shape.cy, shine = shape.shine })
        if shape.camo then
            local b = shape.camo
            camo(kit, function() fillPoly(shape.pts) end, b[1], b[2], b[3], b[4])
        end
    elseif kind == "shade" then
        -- a soft shadow cast on the body (under the back gear): no outline,
        -- darkest in the middle, fading out to the edge (rx, ry, shape.alpha)
        local r, g, b = R.hex(tone(kit, p.tone or shape.tone))
        local steps = 6
        for i = 0, steps do
            local t = i / steps
            lg.setColor(r, g, b, (shape.alpha or 0.7) * 0.32)
            local k = 1 - t * 0.6
            lg.ellipse("fill", 0, 0, rx * k, ry * k)
        end
    elseif kind == "dot" then
        -- small round item (mess tin lid...): outlined, with a light spot
        color(kit.colors.outline)
        lg.circle("fill", 0, 0, rx + (shape.edgeW or 1.2))
        color(tone(kit, p.tone or shape.tone))
        lg.circle("fill", 0, 0, rx)
        if shape.shine then
            color(shape.shine)
            lg.circle("fill", -rx * 0.3, -rx * 0.3, rx * 0.45)
        end
    else
        -- shape.edge: a part with its own outline colour (the German torso is
        -- edged grey while the rest of him is edged black)
        ellipse(kit, rx, ry, tone(kit, p.tone or shape.tone), shape.edge and tone(kit, shape.edge), shape.flat)
        -- lighter ends (torso: the tops of the shoulders), blended in, no outline
        local sl = shape.sideLight
        if sl then
            local steps = 4
            local lr, lgr, lb = R.hex(kit.colors.uniformLight)
            local fr, fg, fb = R.hex(tone(kit, p.tone or shape.tone))
            for side = -1, 1, 2 do
                for i = 0, steps do
                    local t = i / steps
                    local a = 0.35 + 0.65 * t -- from near the fill to fully light in the middle
                    local k = 1 - 0.45 * t
                    lg.setColor(fr + (lr - fr) * a, fg + (lgr - fg) * a, fb + (lb - fb) * a)
                    lg.ellipse("fill", side * rx * sl.x, -ry * 0.05, rx * sl.rx * k, ry * sl.ry * k)
                end
            end
        end
        -- camouflaged cloth (the uniform-toned parts: torso, lower back)
        if kit.camo and not kit.camo.trousersOnly and (p.tone or shape.tone) == "uniform" then
            camo(kit, function() lg.ellipse("fill", 0, 0, rx, ry) end, -rx, -ry, rx, ry)
        end
    end
    lg.pop()
end

-- ---------------------------------------------------------
-- Whole soldier
-- pose = {
--   helmet = { x, y, angle },
--   body = { angle = deg },     -- torso/pack group turns around the helmet centre
--   left/right = { elbow = {x,y}, hand = {x,y}, open = bool, handAngle = deg, tone = },
--   front = "left"|"right"|nil, -- that arm is drawn over the helmet
--   extra = { parts on top: { "partName", x, y, angle, rx=, ry=, tone= } }
--   props = { { kind, x, y, angle, layer = "under"|"body"|"mid"|"top", ... } } (script_props.lua)
--   size = { w, h }, scale = n  -- canvas size and soldier scale (see R.bake)
-- }
-- A side left out (left = nil) draws no arm on that side.
-- The shoulders come from the kit (kit.shoulders, body space) and turn with
-- the body, so a pose only sets elbows and hands (sprite space, measured).
-- ---------------------------------------------------------
R.drawPart = drawPart -- for props that are kit parts (script_props.lua)

-- ---------------------------------------------------------
-- Legs (prone and the like): hip -> knee -> foot, one outlined silhouette
-- like the arms; trousers, then a canvas gaiter over the lower shin when the
-- kit has one, then the boot: an oval past the ankle, along the shin.
-- kit.leg = { hipR, kneeR, ankleR, bootRx, bootRy, gaiter = 0..1 (where on
-- the shin the gaiter starts) }; colours trousers / gaiter / boot.
-- ---------------------------------------------------------
-- shadedTaper(kit, fill, p, q, ...): a chain of points; each shading layer
-- is laid over the whole chain before the next, so where two segments meet
-- no rim of one shows over the other (the game's legs have no little cuts
-- at the knee)
local function shadedTaper(kit, fill, ...)
    -- (legs only: kit.legShading when the kit's light colour suits the tunic
    -- but not the trousers, e.g. the sarge's bright green light)
    local SH = kit.legShading or kit.shading or R.SHADE
    local pts = { ... }
    lg.setColor(mix(fill, 0, SH.rimDark))
    for j = 1, #pts - 1 do
        local p, q = pts[j], pts[j + 1]
        taper(p[1], p[2], p[3], q[1], q[2], q[3])
    end
    for i = 0, SH.steps do
        local t = i / SH.steps
        local k = 0.8 - 0.5 * t
        lg.setColor(lightMix(fill, SH, t))
        for j = 1, #pts - 1 do
            local p, q = pts[j], pts[j + 1]
            taper(p[1], p[2], p[3] * k, q[1], q[2], q[3] * k)
        end
    end
    if kit.leg.camo ~= false then
        for j = 1, #pts - 1 do camoTaper(kit, pts[j], pts[j + 1]) end -- (SS trousers)
    end
end

-- ---------------------------------------------------------
-- Mesh shapes (complex shapes, like the officer's tunic skirt and the
-- boots, are an outline of points filled as a mesh, not stacked ellipses).
-- pts = { x1, y1, x2, y2, ... } round the shape; smoothed (Chaikin) so the
-- corners go soft; filled as a fan from (cx, cy) with per-vertex colours, so
-- the colour runs from `light` in the middle to `fill` (darker) at the rim.
-- `shine` = { x1, y1, x2, y2, width, hex, alpha }: a highlight stroke, masked
-- to the shape with the stencil so it never spills over the edge.
-- ---------------------------------------------------------
local function chaikin(pts, n)
    for _ = 1, n or 1 do
        local out = {}
        local m = #pts / 2
        for i = 0, m - 1 do
            local x1, y1 = pts[i * 2 + 1], pts[i * 2 + 2]
            local j = (i + 1) % m
            local x2, y2 = pts[j * 2 + 1], pts[j * 2 + 2]
            out[#out + 1] = x1 * 0.75 + x2 * 0.25
            out[#out + 1] = y1 * 0.75 + y2 * 0.25
            out[#out + 1] = x1 * 0.25 + x2 * 0.75
            out[#out + 1] = y1 * 0.25 + y2 * 0.75
        end
        pts = out
    end
    return pts
end

local function meshShape(pts, o)
    pts = chaikin(pts, o.smooth or 1)
    -- centre of the fan: given, or the points' average
    local cx, cy = o.cx, o.cy
    if not cx then
        cx, cy = 0, 0
        for i = 1, #pts, 2 do cx, cy = cx + pts[i], cy + pts[i + 1] end
        cx, cy = cx / (#pts / 2), cy / (#pts / 2)
    end
    -- the edge: the outline stroked round and filled under the shape
    if o.edge then
        color(o.edge)
        lg.setLineJoin("bevel")
        lg.setLineWidth(o.edgeW * 2)
        lg.polygon("line", pts)
        lg.setLineWidth(1)
        fillPoly(pts)
    end
    local fr, fg, fb = R.hex(o.fill)
    local lr, lgg, lb = R.hex(o.light or o.fill)
    local verts = { { cx, cy, 0, 0, lr, lgg, lb, 1 } }
    for i = 1, #pts, 2 do verts[#verts + 1] = { pts[i], pts[i + 1], 0, 0, fr, fg, fb, 1 } end
    verts[#verts + 1] = { pts[1], pts[2], 0, 0, fr, fg, fb, 1 }
    lg.setColor(1, 1, 1, 1)
    lg.draw(lg.newMesh(verts, "fan", "stream"))
    if o.shine then
        local s = o.shine
        lg.stencil(function() fillPoly(pts) end, "replace", 1)
        lg.setStencilTest("greater", 0)
        local r, g, b = R.hex(s[6])
        lg.setColor(r, g, b, s[7] or 0.6)
        lg.setLineWidth(s[5])
        lg.line(s[1], s[2], s[3], s[4])
        lg.setLineWidth(1)
        lg.setStencilTest()
    end
end
R.meshShape = meshShape

-- the US canvas gaiter (a triangle to the tip, not round; 8x crops of the
-- prone frames): a straight-sided block, wide
-- where the trousers end (G) and narrowing to the boot (A), with square
-- ends and its own edge; shaded across like the rest
-- wEnd: the half width at the boot end (toe-down legs: the gaiter flares out
-- to the wide boot, 8x crop of allied_pinned)
local function gaiterBlock(kit, edge, G, A, nx, ny, wEnd)
    local L, ow = kit.leg, kit.ow
    local wG = L.gaiterTop or (L.shinR or L.ankleR) * 0.95
    local wA = wEnd or L.gaiterEnd or L.ankleR * 0.7
    local function quad(k)
        return { G[1] + nx * wG * k, G[2] + ny * wG * k, A[1] + nx * wA * k, A[2] + ny * wA * k,
            A[1] - nx * wA * k, A[2] - ny * wA * k, G[1] - nx * wG * k, G[2] - ny * wG * k }
    end
    local pts = quad(1)
    color(edge)
    lg.setLineJoin("miter")
    lg.setLineWidth(ow * 2)
    lg.polygon("line", pts)
    lg.setLineWidth(1)
    lg.setLineJoin("bevel")
    local fill = kit.colors.gaiter
    local SH = L.gaiterShading or kit.shading or R.SHADE
    lg.setColor(mix(fill, 0, SH.rimDark))
    fillPoly(pts)
    for i = 0, SH.steps do
        local t = i / SH.steps
        lg.setColor(lightMix(fill, SH, t))
        fillPoly(quad(0.8 - 0.5 * t))
    end
    if kit.colors.gaiterStrap then
        -- (jager_proneAim: two dark straps across each green gaiter.)
        color(kit.colors.gaiterStrap)
        lg.setLineWidth(1.3)
        for _, t in ipairs({ 0.29, 0.65 }) do
            local x, y = G[1] + (A[1] - G[1]) * t, G[2] + (A[2] - G[2]) * t
            local w = (wG + (wA - wG) * t) * 0.8
            lg.line(x - nx * w, y - ny * w, x + nx * w, y + ny * w)
        end
        lg.setLineWidth(1)
    end
end

local function drawLeg(kit, leg, side, part)
    local mode = leg.toe or (side == "left" and -1 or "down")
    local down = mode == "down"
    local paintedBoot = not part and piece(kit, down and "bootDown" or "bootSide")
    local thigh, mirrorT, shin, mirrorS
    if not part then
        thigh, mirrorT = sidePiece(kit, "thigh", side)
        shin, mirrorS = sidePiece(kit, "shin", side)
    end
    -- Older sheets have the boot painted into the shin, up to the foot pivot.
    if not paintedBoot and thigh and shin and shin.includesBoot then
        drawLimb(thigh, leg.hip, leg.knee, mirrorT)
        drawLimb(shin, leg.knee, leg.foot, mirrorS)
        return
    end
    if shin and shin.includesBoot then shin = nil end
    local L = kit.leg
    local c = kit.colors
    local ow = kit.ow
    local H, K, F = leg.hip, leg.knee, leg.foot
    local dx, dy = F[1] - K[1], F[2] - K[2]
    local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
    local ux, uy = dx / len, dy / len
    -- the ankle: the boot's back end, where the shin stops; the boot reaches
    -- on past the foot point (an elongated oval along the shin)
    local A = { F[1] - ux * L.bootRy * 0.5, F[2] - uy * L.bootRy * 0.5 }
    local edge = tone(kit, leg.edge or "outline")
    -- (second pass, from 5x crops of the prone sprites: the game's legs are
    -- chunky blocks, not tubes; the shin is short, seen end-on as he lies;
    -- the gaiter is its own narrower block with an edge; the boot is a round
    -- sole with a dark rim)
    -- (gaiterDown: where the foot digs in toe-down, the shin stands up and
    -- more of the gaiter shows than on the side-lying leg)
    local g = leg.gaiter or (down and L.gaiterDown) or L.gaiter or 0.35
    local G = { K[1] + (A[1] - K[1]) * g, K[2] + (A[2] - K[2]) * g }
    local fill = c.trousers or c.uniform
    local nx, ny = -uy, ux -- across the shin
    -- the boot as a real boot in profile, not a stub (the foot lies on its side, the toe pointing sideways, not down
    -- the shin). A mesh outline in the shin's frame (along = down the shin
    -- from the ankle, across = sideways, s = which side the toe points):
    -- the shaft (Germans: tall, from the trouser hem; US: a short ankle above
    -- the gaiter), the heel at the back, the sole running out sideways to a
    -- rounded toe, the instep sloping back up into the shaft.
    local tall = not c.gaiter
    -- Which way the foot lies (6x crops of the prone sprites, checked per
    -- leg): leg.toe = "down" (the toe dug into the ground: from above we see
    -- only the back of the heel, a rounded end, no toe) or -1 / 1 (the foot
    -- on its side, the toe sideways; across the shin, -1 = to his left in
    -- these frames). Game: the left foot lies on its side, toe out to the
    -- left (up-left on screen); the right foot points down.
    local toeSide = leg.toeSide or (side == "right" and -1 or 1)
    local sideAngle = leg.footAngle or L.footAngle or 58
    -- A strongly bent leg needs the rounded knee to join the trouser cuff.
    local angularTrousers = L.angularTrousers == true or (L.angularTrousers == "straight" and down)
    local s = down and 1 or mode
    local w = L.ankleR * (tall and 1.1 or 0.95)
    local bh = L.bootRy -- ankle to sole
    local fl = L.footLen or 7 -- how far the toe reaches past the shaft
    local function at(p, along, across) return p[1] + ux * along + nx * across, p[2] + uy * along + ny * across end
    local hipR, kneeR = leg.hipR or L.hipR, leg.kneeR or L.kneeR
    local shinR = leg.shinR or L.shinR or kneeR * 0.9
    local hdx, hdy = K[1] - H[1], K[2] - H[2]
    local hd = math.max(0.01, math.sqrt(hdx * hdx + hdy * hdy))
    local hx, hy = -hdy / hd * hipR, hdx / hd * hipR
    local kx, ky = nx * kneeR, ny * kneeR
    local function trouserStraps()
        if not c.trouserStrap then return end
        color(c.trouserStrap)
        lg.setLineWidth(1.35)
        for _, t in ipairs({ 0.27, 0.41 }) do
            local x, y = K[1] - hdx * t, K[2] - hdy * t
            local bx, by = (kx + (hx - kx) * t) * 0.8, (ky + (hy - ky) * t) * 0.8
            lg.line(x - bx, y - by, x + bx, y + by)
        end
        lg.setLineWidth(1)
    end
    if part == "thigh" then
        color(edge)
        taper(H[1], H[2], hipR + ow, K[1], K[2], kneeR + ow)
        shadedTaper(kit, fill, { H[1], H[2], hipR }, { K[1], K[2], kneeR })
        if angularTrousers then trouserStraps() end
        return
    end
    local function trousers()
        if thigh and shin then return end
        if thigh or shin then
            local a, b = { H[1], H[2], hipR }, { K[1], K[2], kneeR }
            if thigh then a, b = b, { G[1], G[2], shinR } end
            color(edge)
            taper(a[1], a[2], a[3] + ow, b[1], b[2], b[3] + ow)
            shadedTaper(kit, fill, a, b)
            return
        end
        if not angularTrousers then
            shadedTaper(kit, fill, { H[1], H[2], hipR }, { K[1], K[2], kneeR }, { G[1], G[2], shinR })
            return
        end
        -- (fj / vg / frie proneAim): a straight-edged trouser cuff, with a
        -- broad knee and a flat hem where it meets the boot.
        -- Tuck the upper edge under the torso so the thighs join at the waist.
        local topX = H[1] - hdx / hd * hipR
        local topY = H[2] - hdy / hd * hipR
        local sx, sy = nx * shinR * 1.1, ny * shinR * 1.1
        local points = { topX - hx, topY - hy, K[1] - kx, K[2] - ky, G[1] - sx, G[2] - sy,
            G[1] + sx, G[2] + sy, K[1] + kx, K[2] + ky, topX + hx, topY + hy }
        meshShape(points, { fill = fill, light = kit.legShading.light, edge = edge, edgeW = ow, cx = K[1], cy = K[2] })
        if kit.camo and L.camo ~= false then
            local reach = math.max(hipR, kneeR, shinR * 1.1)
            camo(kit, function() fillPoly(points) end,
                math.min(topX, K[1], G[1]) - reach, math.min(topY, K[2], G[2]) - reach,
                math.max(topX, K[1], G[1]) + reach, math.max(topY, K[2], G[2]) + reach)
        end
        trouserStraps()
    end
    local gdx, gdy = A[1] - G[1], A[2] - G[2]
    local a0 = tall and -math.sqrt(gdx * gdx + gdy * gdy) or -1
    local boot = {}
    local function add(along, across)
        local x, y = at(A, along, across * s)
        boot[#boot + 1] = x
        boot[#boot + 1] = y
    end
    if down then
        -- (the toe-down boot follows the game's curve, 14x crops of allied /
        -- axis pinned) the boot flares out from the ankle to a wide, flat
        -- end (~14 px), the heel's band, and a toe (~5 x 10 px) hanging back
        -- down beside the shin
        -- (the toe is part of the foot, not a ball stuck on) one
        -- hook-shaped silhouette: the heel band runs on across the end and
        -- bends down into the toe, which hangs back beside the shin and
        -- tucks in under the band; the gaiter / shaft sits in the hook
        -- The toe is always on the inside, toward the other leg (checked on
        -- allied/axis/ss proneAim and pinned: the right leg's toe on the
        -- left, the US pinned left leg's on the right); leg.toeSide overrides
        local ts = toeSide
        -- (the US toe is a little smaller, 12x crop: it kept touching the
        -- other boot)
        local r = tall and 1 or 0.8
        local o = w * 1.25 -- the band's half width
        -- (the end isn't square, it slopes down toward the toe, a
        -- diagonal) the toe side drops back down the shin as it goes out
        local function addT(along, across)
            if across > o then across = o + (across - o) * r end
            if across > 0 then along = along - across * (tall and 0.4 or 0.6) end
            add(along, across * ts)
        end
        addT(a0, -w * 1.1)
        addT(bh * 0.5, -w * 1.15 - 1)
        addT(bh + 0.6, -o - 2.2)
        addT(bh + 1.7, -o - 1.4)
        addT(bh + 2.1, 0)
        addT(bh + 2.0, o + 2.5) -- the band carries straight on into the toe
        addT(bh + 1.3, o + 5)
        addT(bh - 0.6, o + 6.2)
        addT(bh - 4, o + 6.4)
        addT(bh - 7.5, o + 5.6)
        addT(bh - 9.4, o + 4) -- the toe's round tip, back down the shin
        addT(bh - 8.6, o + 2.4)
        addT(bh - 5, o + 1.8) -- its inner side, tucking in under the band
        addT(bh * 0.5, w * 1.15 + 1)
        addT(a0, w * 1.1)
    else
        -- just the shaft here, down to the ankle; the foot is its own bean
        -- (below), so the toe can point its own way
        add(a0, -w)
        add(1, -w)
        add(1, w)
        add(a0, w)
    end
    -- the side-lying foot (12x crops: a narrow rounded oval, ~13 x 7 px,
    -- running diagonally off the ankle, not square to the shin): a bean along
    -- the foot axis f, tilted footAngle from the shin toward the toe side
    local bean, fx, fy, gx, gy, fc
    if not down then
        -- (measured: the game's left boot runs at 45 deg up-left on screen
        -- while its shin runs up-right: ~70 deg between them)
        -- (leg.footAngle: per pose, turned in the editor with the wheel on the foot)
        local fa = math.rad(sideAngle)
        fx = ux * math.cos(fa) + nx * s * math.sin(fa)
        fy = uy * math.cos(fa) + ny * s * math.sin(fa)
        gx, gy = -fy, fx
        if gx * ux + gy * uy < 0 then gx, gy = -gx, -gy end -- g: the sole side
        -- ~15 x 7 px: half-length la, half-width wb; the heel end sits on
        -- the ankle
        local la, wb = fl * 0.85, L.footW or w * 0.75
        -- (US: the whole foot shows past the gaiter's end, which stops at
        -- the foot's back edge; the tall German shaft overlaps more of it)
        local k = tall and 0.75 or 0.95
        fc = { A[1] + fx * la * k, A[2] + fy * la * k }
        bean = {}
        for i = 0, 23 do
            local t = i / 24 * math.pi * 2
            -- (straight lines) a squarish oval: straight
            -- long sides, round ends (a superellipse), a touch fuller at the
            -- toe end (t ~ 0) than the heel
            local ct, st = math.cos(t), math.sin(t)
            local along = (ct < 0 and -1 or 1) * math.abs(ct) ^ 0.6 * la
            local across = (st < 0 and -1 or 1) * math.abs(st) ^ 0.45 * wb * (1 + 0.1 * ct)
            bean[#bean + 1] = fc[1] + fx * along + gx * across
            bean[#bean + 1] = fc[2] + fy * along + gy * across
        end
    end
    -- the heel (the little box on a zoomed game boot):
    -- a squared block at the back of the foot, under the ankle, sticking out
    -- on the sole side, lighter than the upper. A 4-point box in the foot's
    -- frame (along f, across g), drawn into the boot's silhouette.
    local heel
    if not down then
        local la, wb = fl * 0.85, L.footW or w * 0.75
        local hl, hw = L.heelL or 2.6, L.heelW or 3.2 -- half sizes
        -- Keep the heel tucked under the ankle, joined to the foot's sole.
        -- A heel sticking out along the shin makes the boot read as a T.
        local back = math.min(w * 0.62, hl)
        local hcx = A[1] - fx * back + gx * (wb * 0.25)
        local hcy = A[2] - fy * back + gy * (wb * 0.25)
        heel = {}
        for _, q in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
            heel[#heel + 1] = hcx + fx * hl * q[1] + gx * hw * q[2]
            heel[#heel + 1] = hcy + fy * hl * q[1] + gy * hw * q[2]
        end
    end
    if part ~= "boot" and not (thigh or shin or angularTrousers) then
        color(edge)
        taper(H[1], H[2], hipR + ow, K[1], K[2], kneeR + ow)
        taper(K[1], K[2], kneeR + ow, G[1], G[2], shinR + ow)
    end
    local function finishLeg()
        if part == "boot" then return end
        if not tall and not shin then
            if down then
                local x, y = at(A, bh * 0.55, 0)
                gaiterBlock(kit, edge, G, { x, y }, nx, ny, L.ankleR * 1.15)
            else
                gaiterBlock(kit, edge, G, A, nx, ny)
            end
        end
        trousers()
        if not tall and not shin then
            lg.setColor(mix(fill, 0, 0.3))
            lg.setLineWidth(1.4)
            local bx, by = G[1] - ux * 1.4, G[2] - uy * 1.4
            lg.line(bx - nx * kneeR * 0.7, by - ny * kneeR * 0.7, bx + nx * kneeR * 0.7, by + ny * kneeR * 0.7)
            lg.setLineWidth(1)
        end
        if thigh then drawLimb(thigh, H, K, mirrorT) end
        if shin then drawLimb(shin, K, A, mirrorS) end
    end
    if paintedBoot then
        local angle = math.atan2(uy, ux) - math.pi / 2
        if down then
            drawPiece(paintedBoot, A[1], A[2], angle, toeSide, 1)
        else
            drawSideBoot(paintedBoot, A, angle, mode, sideAngle)
        end
        finishLeg()
        return
    elseif part == "clothing" then
        finishLeg()
        return
    end
    -- the boot: dark leather, lighter toward the middle, a shine down the
    -- shaft (tall boots) masked to the boot
    if down then
        local cx, cy = at(A, bh * 0.35, 0)
        -- (the US boot is one flat colour; the German has dark patches)
        meshShape(boot, { fill = c.boot, light = tall and (c.bootLight or c.boot) or c.boot, edge = edge,
            edgeW = ow, smooth = 2, cx = cx, cy = cy })
        -- tall boots: no gaiter covers the hook's inside, so a soft dark
        -- fold marks where the toe bends away from the shaft
        if tall then
            local ts = toeSide
            local o = w * 1.25
            lg.setColor(mix(c.boot, 0, 0.45))
            lg.setLineWidth(1.2)
            local x1, y1 = at(A, bh + 0.6, (o + 1.4) * ts)
            local x2, y2 = at(A, bh - 3, (o + 1.6) * ts)
            local x3, y3 = at(A, bh - 7, (o + 2.4) * ts)
            lg.line(x1, y1, x2, y2, x3, y3)
            lg.setLineWidth(1)
        end
        local smooth = chaikin(boot, 2)
        lg.stencil(function() fillPoly(smooth) end, "replace", 1)
        lg.setStencilTest("greater", 0)
        -- the heel seen from behind: a dark block across the end, the sole's
        -- light edge just past it
        -- (no white lines on the boots; the grey on the German right
        -- boot is the sole) the sole seen end-on: a flat patch across the
        -- boot's end in the sole colour, masked to the boot
        if tall then
            -- (14x crop of axis_pinned) the worn leather's dark patches: two
            -- soft near-black blots under the sole, side by side, and one
            -- down the toe; each a few rings fading out
            local ts = toeSide
            local o = w * 1.25
            -- (16x crop) the whole upper boot is dark, only the shaft
            -- toward the trousers stays light olive: a dark wash from the end
            local wx, wy = at(A, bh + 1.5, 0)
            for _, rr in ipairs({ 10, 8, 6 }) do
                lg.setColor(0.04, 0.04, 0.03, 0.2)
                lg.circle("fill", wx, wy, rr)
            end
            -- { along, across (toe side +), radius }
            local spots = { { bh - 1.2, -o * 0.35, 3 }, { bh - 1.6, o * 0.45, 3.2 },
                { bh - 3.5 - (o + 3.5) * 0.4, o + 3.6, 3.4 } }
            for _, sp in ipairs(spots) do
                local sx, sy = at(A, sp[1], sp[2] * ts)
                for k = 4, 1, -1 do
                    lg.setColor(0.02, 0.02, 0.02, 0.4)
                    lg.circle("fill", sx, sy, sp[3] * k / 4 + 0.3)
                end
            end
            -- the sole last, over the wash (16x crop of
            -- axis_pinned): a thin grey strip just inside the boot's end,
            -- from the middle out to the heel side, following the end's
            -- slope down to the boot's edge
            if c.sole then color(c.sole) else lg.setColor(mix(c.boot, 0, 0.45)) end
            local x1, y1 = at(A, bh + 1.0, 1.5 * ts)
            local x2, y2 = at(A, bh + 0.9, -o * 0.6 * ts)
            local x3, y3 = at(A, bh - 0.2, -(o + 1.4) * ts)
            lg.setLineWidth(1.8)
            lg.setLineJoin("bevel")
            lg.line(x1, y1, x2, y2, x3, y3)
            lg.setLineWidth(1)
        end
        lg.setStencilTest()
        finishLeg()
        return
    end
    -- Side-lying: outline the whole boot, then lay the vamp over the shaft.
    local shaft = chaikin(boot, 1)
    color(edge)
    lg.setLineJoin("bevel")
    lg.setLineWidth(ow * 2)
    lg.polygon("line", shaft)
    lg.polygon("line", bean)
    lg.polygon("line", heel)
    lg.setLineWidth(1)
    fillPoly(shaft)
    fillPoly(bean)
    fillPoly(heel)
    local mcx, mcy = at(A, -1, 0)
    meshShape(boot, { fill = c.boot, light = c.bootLight or c.boot, smooth = 1, cx = mcx, cy = mcy })
    -- the heel block: lighter leather, its own thin dark edge where it meets
    -- the foot (game: the heel reads as a separate little box)
    lg.setColor(mix(c.boot, 0, 0.35))
    fillPoly(heel)
    local hx, hy = 0, 0
    for i = 1, #heel, 2 do hx, hy = hx + heel[i] / 4, hy + heel[i + 1] / 4 end
    local inner = {}
    for i = 1, #heel, 2 do
        inner[#inner + 1] = hx + (heel[i] - hx) * 0.72
        inner[#inner + 1] = hy + (heel[i + 1] - hy) * 0.72
    end
    lg.setColor(mix(c.boot, 1, 0.12))
    fillPoly(inner)
    meshShape(bean, { fill = c.boot, light = c.bootLight or c.boot, smooth = 0, cx = fc[1], cy = fc[2] })
    lg.stencil(function() fillPoly(bean) end, "replace", 1)
    lg.setStencilTest("greater", 0)
    -- the sole: a darker band along the foot's ground side (no light lines:
    -- checked, the game has none)
    local sw = L.footW or w * 0.75
    lg.setColor(mix(c.boot, 0, 0.45))
    lg.setLineWidth(2.2)
    lg.line(fc[1] - fx * fl + gx * sw * 0.9, fc[2] - fy * fl + gy * sw * 0.9,
        fc[1] + fx * fl + gx * sw * 0.9, fc[2] + fy * fl + gy * sw * 0.9)
    lg.setLineWidth(1)
    -- the toe cap (a little circle shows the tip of the foot, as in the
    -- original): a rounded patch at the toe end, lighter, darker rim
    local tr = L.toeR or 2.6
    local px, py = fc[1] + fx * fl * 0.5, fc[2] + fy * fl * 0.5
    lg.setColor(mix(c.boot, 0, 0.3))
    lg.circle("fill", px, py, tr)
    lg.setColor(mix(c.boot, 1, 0.12))
    lg.circle("fill", px - fx * 0.4 - gx * 0.3, py - fy * 0.4 - gy * 0.3, tr - 0.9)
    lg.setStencilTest()
    finishLeg()
end

local function drawList(kit, list)
    for _, p in ipairs(list or {}) do
        -- a kit can leave a pose's part out (hidden = true: the sarge's bare
        -- forearms have no sleeve cuff above the hand)
        local shape = kit.parts[p[1]]
        -- a painted sleeve brings its own cuff, and a painted back its own shadow
        local painted = p[1] == "cuff" and (piece(kit, "forearmLeft") or piece(kit, "forearmRight"))
            or p[1] == "pinShadow" and piece(kit, "torsoProne")
        if not (painted or shape and shape.hidden) then drawPart(kit, p) end
    end
end

local function rotate(x, y, deg)
    local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    return x * c - y * s, x * s + y * c
end

-- The fallen man lies on his back and is seen from the front. A joined sheet with deadHead and deadChest has him put together out of
-- pieces like every other pose: deadHips, his arms and legs, boots and hands. What isn't there as a piece of its own (deadThighLeft
-- and so on) is the one he wears standing. A sheet with nothing but `dead` shows that picture.
-- From his neck, where the joints of chest and hips lie: a sheet can say otherwise, fallen = { shoulder = { 14, 6 }, waist = 33 }.
R.FALLEN = { shoulder = { 12.6, 8 }, waist = 30, upper = 13, fore = 15 } -- upper, fore: how long his arm is from the front

local function poseKit(kit, pose)
    -- kit.proneEdges: outline colours that replace the kit's when he lies
    -- flat (pose.legs). The Wehrmacht's prone and pinned frames are drawn
    -- with dark grey edges all round, though standing he has black ones
    -- (4x crops of axis / officer / ss proneAim: only axis is grey)
    if pose.legs and kit.proneEdges then
        local k2 = setmetatable({ colors = setmetatable({}, { __index = kit.colors }) }, { __index = kit })
        for name, hex in pairs(kit.proneEdges) do k2.colors[name] = hex end
        return k2
    end
    return kit
end

local function gearMirrored(kit, pose)
    return not not (pose.gearFlip and kit.gearFlip ~= false)
end

local function bodyOverride(kit, pose)
    return pose.bodyParts and pose.bodyParts[kit.name]
end

local function drawBack(kit, pose)
    if not pose.back then return end
    drawList(kit, pose.back)
    if pose.legs then drawList(kit, kit.legWear) end
end

local function drawTorso(kit, pose, includeSharedCoverGear)
    drawList(kit, kit.torso)
    lg.push()
    if gearMirrored(kit, pose) then lg.scale(-1, 1) end
    drawList(kit, bodyOverride(kit, pose) or (pose.legs and kit.proneBody)
        or (pose.gear and kit.crouchBody) or kit.body)
    if pose.gear then drawList(kit, kit.crouchGear or (includeSharedCoverGear and pose.gear) or nil) end
    if pose.legs then drawList(kit, kit.proneGear) end
    lg.pop()
end

local function drawCoverGear(kit, pose)
    if not pose.gear or kit.crouchGear then return end
    lg.push()
    if gearMirrored(kit, pose) then lg.scale(-1, 1) end
    drawList(kit, pose.gear)
    lg.pop()
end

local function drawHead(kit)
    local hp = kit.parts.helmet
    helmet(kit, hp.rx, hp.ry)
    if hp.camo and not piece(kit, "head") then
        camo(kit, function() lg.ellipse("fill", 0, 0, hp.rx, hp.ry) end, -hp.rx, -hp.ry, hp.rx, hp.ry)
    end
end

-- ---------------------------------------------------------
-- see R.FALLEN
local isJoined
local function isFallen(kit, pose)
    return pose.dead and pose.helmet and piece(kit, "deadHead") and piece(kit, "deadChest") and isJoined(kit) and true or false
end
R.isFallen = isFallen
local function fallenAt(kit, name) return kit.fallen and kit.fallen[name] or R.FALLEN[name] end
-- a limb's half: of the fallen man, where he has one of his own
local function halfOf(kit, name, side, dead)
    if dead then
        local p, mirror = sidePiece(kit, "dead" .. name:sub(1, 1):upper() .. name:sub(2), side)
        if p then return p, mirror end
    end
    return sidePiece(kit, name, side)
end

-- A joined sheet (joined = true in its parts.lua): the pieces are painted without a line round them, and the rig
-- puts them together before it draws one. Shoulders, arms and hands are one shape, and so are hip, leg and boot: each
-- piece fades in over the one it grows out of. Hands turn with the forearm and come out of the sleeve, feet out of the
-- trouser leg, and the head lies over the arms unless he holds it. shoulderPads = true keeps the arms under the torso.
-- ---------------------------------------------------------
R.JOINED = { "head", "torso", "torsoCrouch", "torsoProne", "handFist", "bootDown", "bootSide" }
R.LINE = 1.5 -- the dark line round him, in the frame's pixels
local LINE_COLOR = { 0.045, 0.048, 0.06 }
local lineWidth, lineColor, hemWidth = R.LINE, LINE_COLOR, nil -- of the man being drawn: his sheet's own line, if it names one
local function useLine(kit)
    hemWidth = kit.line and kit.line.hems
    lineWidth, lineColor = kit.line and kit.line.width or R.LINE, kit.line and kit.line.color or LINE_COLOR
end
local lineShader, innerShader, nearShader, sewnShader, overShader, spare, depth = nil, nil, nil, nil, nil, {}, 0

function isJoined(kit)
    if not kit.joined then return false end
    for _, name in ipairs(R.JOINED) do if not piece(kit, name) then return false end end
    return sidePiece(kit, "upperArm", "left") and sidePiece(kit, "forearm", "left")
        and sidePiece(kit, "thigh", "left") and sidePiece(kit, "shin", "left") and true or false
end

local function spareCanvas(level)
    if spare[level] then return spare[level] end
    local target = lg.getCanvas()
    local w, h, scale = lg.getWidth(), lg.getHeight(), lg.getDPIScale()
    if target then w, h, scale = target:getWidth(), target:getHeight(), target:getDPIScale() end
    local ok, canvas = pcall(lg.newCanvas, w, h, { msaa = 8, dpiscale = scale })
    spare[level] = ok and canvas or lg.newCanvas(w, h, { dpiscale = scale })
    return spare[level]
end

-- Draws a group of pieces with one line of `width` round all of them together.
-- near: { x, y, r, from, way }: only what lies in that circle is wanted, and with `from` only what lies past that point, seen
-- in the direction `way`
-- sewn: a sleeve on his own body. No line where the body only shows as a rim beyond it, and what lies between two parts of the
-- sleeve, deep in the crook, is all dark. sewn = "over": the end of a sleeve or a trouser leg; its line is only on what lies under it, a hand
-- or a boot, since beyond that is the line round the whole of him.
local function outlined(width, strength, draw, near, sewn)
    lineShader = lineShader or lg.newShader([[
        vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
            float a = Texel(image, at).a;
            return vec4(color.rgb * a, a);
        }]])
    -- a line inside him belongs where the group ends, not under cloth that is only fading in
    innerShader = innerShader or lg.newShader([[
        extern Image group;
        vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
            vec4 line = Texel(image, at);
            float own = Texel(group, at).a;
            return line * color * smoothstep(0.4, 0.9, (line.a - own) / max(0.02, 1.0 - own));
        }]])
    if near then
        nearShader = nearShader or lg.newShader([[
            extern Image group;
            extern vec3 circle;
            extern vec2 from, way;
            extern float unit, cut;
            vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
                vec4 own = Texel(group, at);
                float shown = 1.0 - smoothstep(circle.z - 0.7 * unit, circle.z, distance(screen, circle.xy));
                shown *= mix(1.0, smoothstep(0.1 * unit, 0.8 * unit, dot(screen - from, way)), cut);
                return (own + Texel(image, at) * color * (1.0 - own.a)) * shown;
            }]])
        local k = lg.getCanvas() and lg.getCanvas():getDPIScale() or lg.getDPIScale()
        local function onScreen(x, y) x, y = lg.transformPoint(x, y) return x * k, y * k end
        local x, y = onScreen(near[1], near[2])
        local ex, ey = onScreen(near[1] + 1, near[2])
        local from, way = near.from or near, near.way or { 0, 0 }
        local fx, fy = onScreen(from[1], from[2])
        local wx, wy = onScreen(from[1] + way[1], from[2] + way[2])
        local unit = math.sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
        nearShader:send("circle", { x, y, near[3] * unit })
        nearShader:send("from", { fx, fy })
        nearShader:send("way", { (wx - fx) / unit, (wy - fy) / unit })
        nearShader:send("unit", unit)
        nearShader:send("cut", near.from and 1 or 0)
    end
    local body
    if sewn == "over" then
        overShader = overShader or lg.newShader([[
            extern Image group, body;
            vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
                vec4 line = Texel(image, at);
                float own = Texel(group, at).a;
                return line * color * smoothstep(0.4, 0.9, (line.a - own) / max(0.02, 1.0 - own)) * smoothstep(0.3, 0.9, Texel(body, at).a);
            }]])
    end
    if sewn and depth > 0 then
        sewnShader = sewnShader or lg.newShader([[
            extern Image group, body;
            extern vec2 unit;
            vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
                vec4 line = Texel(image, at);
                float own = Texel(group, at).a, gap = 0.0;
                vec2 away = vec2(0.0);
                for (int i = 0; i < 8; i++) {
                    float a = float(i) * 0.3926991;
                    vec2 way = vec2(cos(a), sin(a)) * unit;
                    float one = 0.0, other = 0.0;
                    for (int j = 1; j < 5; j++) {
                        float far = float(j) * 0.4;
                        float p = Texel(group, at + way * far).a, q = Texel(group, at - way * far).a;
                        one = max(one, p);
                        other = max(other, q);
                        away += way * (q - p) / unit;
                    }
                    gap = max(gap, min(one, other));
                }
                float n = length(away);
                away = n > 0.01 ? away / n * unit : vec2(0.0);
                float under = min(Texel(body, at + away * 0.8).a, min(Texel(body, at + away * 1.6).a, Texel(body, at + away * 2.4).a));
                float shown = smoothstep(0.4, 0.9, (line.a - own) / max(0.02, 1.0 - own)) * smoothstep(0.3, 0.9, under);
                return max(line * shown, vec4(line.rgb / max(0.02, line.a), 1.0) * step(0.02, line.a) * smoothstep(0.5, 0.95, gap)) * color;
            }]])
        local now = lg.getCanvas()
        body = spareCanvas("body")
        lg.push("all")
        lg.origin()
        lg.setCanvas(body)
        lg.clear(0, 0, 0, 0)
        lg.setStencilTest()
        lg.setShader()
        lg.setBlendMode("alpha", "premultiplied")
        lg.setColor(1, 1, 1, 1)
        lg.draw(now)
        lg.pop()
    end
    depth = depth + 2
    local group, line = spareCanvas(depth - 1), spareCanvas(depth)
    lg.push("all")
    lg.setStencilTest()
    lg.setCanvas(group)
    lg.clear(0, 0, 0, 0)
    lg.setBlendMode("alpha")
    draw()
    lg.pop()
    lg.push("all")
    lg.origin()
    lg.setCanvas(line)
    lg.clear(0, 0, 0, 0)
    lg.setStencilTest()
    lg.setShader(lineShader)
    lg.setBlendMode("lighten", "premultiplied")
    lg.setColor(lineColor)
    for i = 0, 31 do
        local t = i / 32 * math.pi * 2
        lg.draw(group, math.cos(t) * width, math.sin(t) * width)
    end
    lg.draw(group)
    lg.pop()
    lg.push("all")
    lg.origin()
    lg.setBlendMode("alpha", "premultiplied")
    lg.setColor(strength, strength, strength, strength)
    local inside = near and nearShader or body and (sewn == "over" and overShader or sewnShader) or depth > 2 and innerShader
    if inside then inside:send("group", group); lg.setShader(inside) end
    if body then
        inside:send("body", body)
        if inside == sewnShader then sewnShader:send("unit", { 1 / group:getWidth(), 1 / group:getHeight() }) end
    end
    lg.draw(line)
    lg.setShader()
    lg.setColor(1, 1, 1, 1)
    if not near then lg.draw(group) end
    lg.pop()
    depth = depth - 2
end

-- how far a piece's painting reaches to both sides of the limb's middle in row y
local function rowEdges(p, y)
    y = math.max(0, math.min(p.image:getHeight() - 1, y))
    local e, f = p.edges and p.edges[math.floor(y)], p.edges and p.edges[math.ceil(y)]
    e, f = e or f, f or e
    if e then return e[1] + (f[1] - e[1]) * (y % 1), e[2] + (f[2] - e[2]) * (y % 1) end
    return -p.ax, p.image:getWidth() - p.ax
end

-- A limb of two painted halves that bends at a joint: shoulder, elbow, wrist, or hip, knee, ankle. Both halves stay
-- straight, as bones do; the cloth does the rest. The two paintings change over along the line that halves the bend, the
-- outside is one round with a slight point, and the inside gets the fold that a bent sleeve has there. A half seen
-- end-on is shorter than it was painted: it is pushed together a little, and what is left over goes in at the joint
-- nearer to the body, so that a cuff stays whole and no pattern shows twice.
R.LIMB_SQUEEZE = 0.72 -- as short as a half's folds may be pushed together before some of it goes in at the joint
R.JOINT_POINT, R.JOINT_FOLD, R.JOINT_SEAM = 0.07, 1, 0.3 -- the point outside, the folds inside, the seam at the shoulder
local limbShader

local function limbHalves(o)
    if soldierLive and soldierLive.canBend(o.upper, o.lower) then return soldierLive.limb(o) end
    local A, J, B = o.from, o.joint, o.to
    local ax, ay, bx, by = J[1] - A[1], J[2] - A[2], B[1] - J[1], B[2] - J[2]
    local la, lb = math.max(0.01, math.sqrt(ax * ax + ay * ay)), math.max(0.01, math.sqrt(bx * bx + by * by))
    ax, ay, bx, by = ax / la, ay / la, bx / lb, by / lb
    local turn = math.acos(math.max(-1, math.min(1, ax * bx + ay * by)))
    -- n: across the line where the halves change over, towards the far half. q: along it, into the crook.
    local nx, ny = ax + bx, ay + by
    local n = math.sqrt(nx * nx + ny * ny)
    if n < 0.02 then nx, ny = -ay, ax else nx, ny = nx / n, ny / n end
    local qx, qy = -ny, nx
    if qx * (bx - ax) + qy * (by - ay) < 0 then qx, qy = -qx, -qy end

    local function half(p, length, widths)
        local painted = math.max(1, p.by - p.ay)
        local c = math.max(R.LIMB_SQUEEZE, math.min(1.15, length / painted))
        local near = math.max(1, p.by - length / c) -- the row that lies at the joint nearer to the body
        local function scale(t) return widths[1] + (widths[2] - widths[1]) * math.max(0, math.min(1, 1 + t / length)) end
        local function wide(y, t) local l, r = rowEdges(p, y) return (r - l) / 2 * scale(t) end
        return { p = p, c = c, near = near, length = length, scale = scale, wide = wide }
    end
    local upper, lower = half(o.upper, la, o.upperWidth), half(o.lower, lb, o.lowerWidth)
    local atRoot = upper.wide(upper.near + 1, -la)
    -- each side by itself, as it is painted: a sleeve may be fuller outside than in the crook. 1: outside, 2: in the crook
    local function outer(ux, uy, mirror) return (uy * -qx + ux * qy) * (mirror and -1 or 1) > 0 end -- is that the painted right side?
    upper.right, lower.right = outer(ax, ay, o.upperMirror), outer(bx, by, o.lowerMirror)
    local function reaches(it, y, t, right)
        local l, r = rowEdges(it.p, y)
        return math.max(0.5, (right and r or -l) * it.scale(t))
    end
    local atJoint = {}
    for i, out in ipairs({ true, false }) do
        atJoint[i] = (reaches(upper, o.upper.by, 0, upper.right == out) + reaches(lower, lower.near, -lb, lower.right == out)) / 2
    end
    -- and shortly before and behind the joint it stands out a little, as in a drawing (script_live.lua: straight). swell: how far, by how
    -- far away from the joint; at the joint itself that is `edge`, a share of the round
    local round = atJoint[1]
    local bow, swell, edge = math.max(2.5, math.min(8, round * turn * 0.6, la * 0.45, lb * 0.45)), {}, 0
    if turn > 0.05 then
        for i = 0, 16 do
            local l = bow * (i / 16 - 1)
            local s = (l + bow) / (2 * bow)
            local a = turn * s * s * (3 - 2 * s)
            swell[#swell + 1] = { l * math.cos(a) + round * math.sin(a), round * math.cos(a) - l * math.sin(a) - round }
        end
    end
    local function swollen(l) -- l: before the joint, below 0
        for i = 2, #swell do
            local p, q = swell[i - 1], swell[i]
            if l >= p[1] and l <= q[1] then return math.max(0, p[2] + (q[2] - p[2]) * (l - p[1]) / math.max(0.001, q[1] - p[1])) end
        end
        return 0
    end
    edge = swollen(0) / round

    limbShader = limbShader or lg.newShader([[
        varying vec2 at;
        #ifdef VERTEX
        vec4 position(mat4 transform, vec4 vertex) { at = vertex.xy; return transform * vertex; }
        #endif
        #ifdef PIXEL
        extern vec2 joint, across, crook, root, along, outward;
        extern float radius, rootRadius, turn, far, grown, point, fold, seam, inkWide, edge;
        extern vec3 inkColor;
        extern vec2 capAway;
        float line(float d, float w) { return exp(-d * d / (w * w)); }
        vec4 effect(vec4 color, Image image, vec2 uv, vec2 screen) {
            vec4 paint = Texel(image, uv) * color;
            vec2 v = at - joint;
            float bent = smoothstep(0.45, 1.3, turn);
            float d = dot(v, across), m = dot(v, crook);
            float reach = max(0.01, length(v));
            // past the joint a half ends in a round, a little pointed where the bone lies under the cloth
            if (dot(v, capAway) > 0.0) {
                float k = smoothstep(cos(turn / 2.0), 1.0, -m / reach);
                paint.a *= 1.0 - smoothstep(-0.25, 0.25, reach - radius * (1.0 + point * bent * k + edge * (1.0 - k) * smoothstep(0.0, 0.3, -m / reach)));
            }
            vec2 s = at - root;
            if (far < 0.5 && dot(s, along) < 0.0) paint.a *= 1.0 - smoothstep(-0.25, 0.25, length(s) - rootRadius);
            // folded further, the far half lies on the near one
            d += 0.45 * radius * smoothstep(1.9, 2.8, turn) * smoothstep(0.0, radius, m);
            if (far > 0.5) {
                float soft = mix(2.0, 0.35, bent * smoothstep(-0.3 * radius, 0.6 * radius, m));
                paint.a *= smoothstep(-soft, soft, d);
            }
            float in_ = fold * bent * smoothstep(-0.15 * radius, 0.9 * radius, m);
            float dark = in_ * (0.6 * line(d, 0.55) + 0.26 * line(d + 0.8, 2.3)), light = in_ * 0.16 * line(d - 1.7, 0.8);
            // two folds that run out of the crook
            vec2 corner = joint + crook * min(radius / max(0.2, cos(turn / 2.0)), radius * 1.5);
            for (int i = -1; i <= 1; i += 2) {
                float side = float(i), c = cos(0.62), n = sin(0.62) * side;
                vec2 way = -vec2(crook.x * c - crook.y * n, crook.x * n + crook.y * c);
                vec2 w = at - corner;
                float far_ = dot(w, way), off = (w.x * way.y - w.y * way.x) + 0.035 * far_ * far_ * side;
                float strong = fold * bent * smoothstep(0.0, 1.5, far_) * (1.0 - smoothstep(3.0, radius * 1.5, far_));
                dark += 0.34 * strong * line(off, 0.5);
                light += 0.12 * strong * line(off - 1.0, 0.6);
            }
            if (grown > 0.5) { // the seam where the sleeve is sewn on; in front of him the sleeve lies free
                vec2 round_ = s - outward * dot(s, outward);
                float e = dot(s, outward) + 1.0 + 0.035 * min(49.0, dot(round_, round_)), f = dot(s, along) - rootRadius * 0.6;
                if (grown > 1.5 && far > 0.5) f = 9.0; // an arm that lies over him: its forearm is free
                float g = max(e, f) + 0.25 * max(0.0, 3.0 - abs(e - f)) * max(0.0, 3.0 - abs(e - f)) / 3.0;
                paint.a *= smoothstep(0.0, 3.0, g);
                dark += seam * line(g - 1.8, 0.45);
            }
            paint.rgb = mix(paint.rgb * (1.0 - min(0.8, dark)), vec3(1.0), light * 0.6);
            if (inkWide > 0.0 && bent > 0.02) { // the fold as one line of ink, longer the more it is bent
                float from = min(radius / max(0.2, cos(turn / 2.0)), radius * 1.5) + 1.0, to = radius * (0.7 - 1.05 * bent);
                float t = (from - m) / max(0.5, from - to), off = d + 0.42 * radius * bent * t * t + 0.24 * radius * t * (1.0 - t);
                float past = max(0.0, max(-t, t - 1.0)) * (from - to);
                paint.rgb = mix(paint.rgb, inkColor * paint.a / max(0.001, paint.a), 1.0 - smoothstep(inkWide / 2.0 - 0.25, inkWide / 2.0 + 0.25, sqrt(off * off + past * past)));
            }
            return paint;
        }
        #endif]])
    local before = lg.getShader()
    lg.setShader(limbShader)
    local ink, thick = (o.upper.crease or ""):match("^#?(%x%x%x%x%x%x)%s*([%d.]*)")
    local ir, ig, ib = R.hex(ink or "000000")
    for name, value in pairs({ inkWide = ink and (tonumber(thick) or R.LINE) or 0, inkColor = { ir, ig, ib }, joint = J, across = { nx, ny }, crook = { qx, qy }, root = A, along = { ax, ay }, outward = o.outward or { ax, ay },
        radius = round, edge = edge, rootRadius = atRoot, turn = turn, grown = o.grown == "over" and 2 or o.grown and 1 or 0, point = R.JOINT_POINT * (o.upper.point or 1), fold = R.JOINT_FOLD * (o.upper.folds or 1), seam = R.JOINT_SEAM * math.min(1, o.upper.folds or 1) }) do
        if limbShader:hasUniform(name) then limbShader:send(name, value) end
    end
    lg.setColor(1, 1, 1, 1)

    -- first, last: from the end (t = 0), backwards along the half
    local function draw(it, isFar, first, last)
        local p, vertices = it.p, {}
        local w, h = p.image:getDimensions()
        local ux, uy, ex, ey = ax, ay, J[1], J[2]
        if isFar then ux, uy, ex, ey = bx, by, B[1], B[2] end
        local mirror = isFar and o.lowerMirror or not isFar and o.upperMirror
        local steps = math.max(1, math.ceil((last - first) / 0.5))
        for i = 0, steps do
            local t = first + (last - first) * i / steps
            local y, target = p.by + t / it.c, nil
            if t > 0 then y = isFar and p.by + t or p.by + t * 0.45 end
            if t < -it.length then y = it.near + (t + it.length) * 0.45 end
            y = math.max(0.5, math.min(h - 0.5, y))
            local function share(right) -- how much wider than painted
                local own, joint = reaches(it, y, t, right), atJoint[it.right == right and 1 or 2]
                if not isFar and t > 0 or isFar and t < -it.length then target = joint
                elseif not isFar and t < -it.length then target, own = atRoot, math.max(0.5, it.wide(y, t))
                else -- both halves are as wide as each other where they meet
                    local s = math.max(0, 1 - (isFar and t + it.length or -t) / 7)
                    target = own + (joint - (isFar and reaches(it, it.near, -it.length, right) or reaches(it, p.by, 0, right))) * s * s * (3 - 2 * s)
                end
                return it.scale(t) * math.max(0.6, math.min(1.7, target / own))
            end
            local l, r = rowEdges(p, y)
            local side1, side2 = math.max(-p.ax, l - 1), math.min(w - p.ax, r + 1)
            local x1, x2 = side1 * share(false), side2 * share(true)
            if mirror then x1, x2 = -x1, -x2 end
            local px, py = ex + ux * t, ey + uy * t
            local before = isFar and -(t + it.length) or t
            local more = swollen(math.min(0, before))
            if more > 0 then -- the edge outside, away from the crook
                local out = uy * -qx + ux * qy
                if x1 * out > x2 * out then x1 = x1 + (x1 > 0 and more or -more) else x2 = x2 + (x2 > 0 and more or -more) end
            end
            local ux, uy = ux, uy
            if isFar and o.hem and t > -4 then -- the end of a sleeve goes half of the way with the hand, script_live.lua: HEM
                local s = math.min(1, (t + 4) / 5)
                local a = o.hem / 2 * s * s * (3 - 2 * s)
                ux, uy = ux * math.cos(a) - uy * math.sin(a), ux * math.sin(a) + uy * math.cos(a)
                px, py = ex + ux * t, ey + uy * t
            end
            vertices[#vertices + 1] = { px + uy * x1, py - ux * x1, (side1 + p.ax) / w, y / h, 1, 1, 1, 1 }
            vertices[#vertices + 1] = { px + uy * x2, py - ux * x2, (side2 + p.ax) / w, y / h, 1, 1, 1, 1 }
        end
        limbShader:send("far", isFar and 1 or 0)
        limbShader:send("capAway", isFar and { -bx, -by } or { ax, ay })
        local mesh = lg.newMesh(vertices, "strip", "stream")
        mesh:setTexture(p.image)
        lg.draw(mesh)
        mesh:release()
    end
    local past = o.lower.image:getHeight() - o.lower.by
    if o.only == "end" then draw(lower, true, -0.6, past) -- the rim of the cuff
    else
        if o.only ~= "lower" then draw(upper, false, -la - 8, 9) end
        draw(lower, true, -lb - 9, past)
    end
    lg.setShader(before)
end

local function joinedLeg(kit, leg, side, dead)
    local mode = leg.toe or (side == "left" and -1 or dead and 1 or "down")
    local thigh, mirrorT = halfOf(kit, "thigh", side, dead)
    local shin, mirrorS = halfOf(kit, "shin", side, dead)
    local L, F, K = kit.leg, leg.foot, leg.knee
    local dx, dy = F[1] - K[1], F[2] - K[2]
    local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
    local A = { F[1] - dx / len * L.bootRy * 0.5, F[2] - dy / len * L.bootRy * 0.5 }
    local angle = math.atan2(dy, dx) - math.pi / 2
    outlined(0.7, 0.8, function()
        local boot, mirrorB = nil, nil
        if dead then boot, mirrorB = sidePiece(kit, "deadBoot", side) end
        if boot then -- painted as it lies at the end of a shin that runs down, which is what 58 means
            drawPiece(boot, F[1], F[2], angle + math.rad(((leg.footAngle or 58) - 58) * -mode), mirrorB and -1 or 1, 1)
        elseif mode == "down" then
            drawPiece(piece(kit, "bootDown"), A[1], A[2], angle, leg.toeSide or (side == "right" and -1 or 1), 1)
        else
            drawSideBoot(piece(kit, "bootSide"), A, angle, mode, leg.footAngle or L.footAngle or 58)
        end
    end)
    if kit.joined == "pads" then
        outlined(0.7, 0.85, function() drawLimb(shin, K, F, mirrorS) end)
        drawLimb(thigh, leg.hip, K, mirrorT)
        outlined(0.6, 0.9, function() drawLimb(shin, K, F, mirrorS) end) -- the shin plate's edge
        return
    end
    local wide = leg.wide or {} -- as for an arm: at the hip, the knee and the hem
    local function trouser(only)
        limbHalves({ from = leg.hip, joint = K, to = F, upper = thigh, lower = shin, upperMirror = mirrorT, lowerMirror = mirrorS,
            upperWidth = { wide[1] or 1, wide[2] or 1 }, lowerWidth = { wide[2] or 1, wide[3] or 1 }, only = only, side = side })
    end
    outlined(hemWidth or 0.7, hemWidth and 1 or 0.85, function() trouser("end") end, nil, hemWidth and "over") -- the hem's edge, over the ankle
    trouser()
end

-- Half an arm in armour, a plate that keeps its shape. Seen end-on it is shorter than it was painted: the near end is
-- drawn from the joint on, the far end back from the wrist, and one fades into the other. Where they meet both are
-- given the same width, or the wider one would stick out in a step.
local function plateSleeve(p, from, to, mirror, near, far, side)
    if soldierLive and soldierLive.canBend(p, p) then return soldierLive.plate(p, from, to, mirror, near, far, side) end
    local dx, dy = to[1] - from[1], to[2] - from[2]
    local length = math.sqrt(dx * dx + dy * dy)
    if length >= (p.by - p.ay) * 0.9 then return drawSleeve(p, from, to, mirror, near, far) end
    local w, h = p.image:getDimensions()
    local start, band = length * 0.3, math.max(2, math.min(8, length * 0.45))
    local skipped = p.by - p.ay - length
    local function strip(first, last, offset, alpha)
        local vertices, steps = {}, math.max(1, math.ceil((last - first) / 1.5))
        for i = 0, steps do
            local t = first + (last - first) * i / steps -- how far from the joint
            local k = near + (far - near) * math.max(0, math.min(1, t / math.max(1, length)))
            local s = math.max(0, math.min(1, (t - start) / band))
            s = s * s * (3 - 2 * s)
            local l, r = rowEdges(p, p.ay + t + offset)
            local l1, r1 = rowEdges(p, p.ay + t)
            local l2, r2 = rowEdges(p, p.ay + t + skipped)
            local toL, toR = l1 + (l2 - l1) * s, r1 + (r2 - r1) * s
            local wide = math.min(1.6, (toR - toL) / math.max(1, r - l)) -- the last rows of a round end are almost empty
            local side1, side2 = math.max(-p.ax, l - 1), math.min(w - p.ax, r + 1)
            local v, a = (p.ay + t + offset) / h, alpha(s)
            vertices[#vertices + 1] = { (toL + (side1 - l) * wide) * k, t, (side1 + p.ax) / w, v, 1, 1, 1, a }
            vertices[#vertices + 1] = { (toL + (side2 - l) * wide) * k, t, (side2 + p.ax) / w, v, 1, 1, 1, a }
        end
        local mesh = lg.newMesh(vertices, "strip", "stream")
        mesh:setTexture(p.image)
        lg.setColor(1, 1, 1, 1)
        lg.draw(mesh, from[1], from[2], math.atan2(dy, dx) - math.pi / 2, mirror and -1 or 1, 1)
        mesh:release()
    end
    strip(start, length + h - p.by, skipped, function() return 1 end)
    strip(-p.ay, start + band, 0, function(s) return 1 - s end)
end

-- Where the fingers of the game's own open and reaching hands point (degrees, 90 = down) before the pose turns them.
-- The other hands are fists, which go straight on from the arm.
R.FINGERS = { hook = 90, palm = 90, spread = 90, spread3 = 130, palmUp = 55, reloadMagazine = 100, fistBino = 0 }
R.WRIST_BEND = 16 -- as far as a joined hand turns away from its forearm: more looks broken from above

local function wristBend(arm, forearm)
    if arm.wrist then return math.rad(arm.wrist) end -- the pose's own
    local grip = arm.grip or {}
    local rest = R.FINGERS[grip.map]
    if not rest then return 0 end
    if grip.flip then rest = 180 - rest end
    local off = (rest + (arm.handAngle or 0) + (grip.restAngle or 0) - math.deg(forearm) + 180) % 360 - 180
    return math.rad(math.max(-R.WRIST_BEND, math.min(R.WRIST_BEND, off * 0.4)))
end

-- Which way the fingers of a joined arm point.
local function jointTurn(arm)
    local forearm = math.atan2(arm.hand[2] - arm.elbow[2], arm.hand[1] - arm.elbow[1])
    return forearm + wristBend(arm, forearm)
end

-- Every hand is painted as the one on the left of the picture: fingers to +y, thumb to +x, the wrist to -y.
R.GUARD = 7 -- units: how far an elbow guard reaches past the joint
R.WRIST = 6.5 -- how far short of the hand's joint the sleeve ends
-- A hand whose wrist stays in the sleeve: what is behind the wrist's joint goes on along the forearm, however the hand is
-- turned, and is no wider than the sleeve's end. bend: the hand against the forearm. inside: half of the sleeve's width there.
-- short: it begins at the sleeve's end, where the shoulder's seam cuts the sleeve open and the wrist in it would show.
local function handOnWrist(p, x, y, angle, sx, back, bend, inside, short)
    local stub = 0
    if p.edges then
        for row = -back - 4, -back - 1, 0.5 do
            local l, r = rowEdges(p, p.ay + row)
            stub = math.max(stub, -l, r)
        end
    end
    local slim = stub > 0 and math.max(0.5, math.min(1, inside / stub)) or 1
    if slim > 0.98 and math.abs(bend) < 0.04 and not short then return drawPiece(p, x, y, angle, sx, 1) end
    local function share(v) local t = math.max(0, math.min(1, (1.5 - back - v) / 3)) return t * t * (3 - 2 * t) end -- 0 in the hand, 1 in the sleeve
    local first = short and -back - 0.5 or -1e9
    local function turned(u, v, way)
        if v < first then if way > 0 then v = first else return 1e4, 1e4 end end
        local s = share(v)
        local a = -bend * sx * s * way
        local c, n = math.cos(a), math.sin(a)
        if way > 0 then u = u * (1 + (slim - 1) * s) end
        v = v + back
        u, v = c * u - n * v, n * u + c * v - back
        return way > 0 and u or u / (1 + (slim - 1) * s), v
    end
    if rawget(p, "live") then
        lg.push()
        lg.translate(x, y)
        lg.rotate(angle)
        lg.scale(sx, 1)
        soldierLive.draw(p, nil, { key = (" w%.2f %.2f %.2f %s "):format(bend * sx, slim, back, short and "s" or ""), f = function(u, v) return turned(u, v, 1) end, back = function(u, v) return turned(u, v, -1) end })
        lg.pop()
        return
    end
    local w, h = p.image:getDimensions()
    local vertices, steps = {}, math.ceil(h / 1.5)
    for i = 0, steps do
        local l, r = 1e9, -1e9 -- only as wide as the hand is there: far out the rows would fold over each other
        for near = i - 1, i + 1 do
            local a, b = rowEdges(p, math.max(0.5, math.min(h - 0.5, h * near / steps)))
            l, r = math.min(l, a), math.max(r, b)
        end
        l, r = math.max(-p.ax, l - 1), math.min(w - p.ax, r + 1)
        for _, side in ipairs({ l, r }) do
            local u, v = turned(side, h * i / steps - p.ay, 1)
            vertices[#vertices + 1] = { u, v, (side + p.ax) / w, i / steps }
        end
    end
    local mesh = lg.newMesh(vertices, "strip", "stream")
    mesh:setTexture(p.image)
    lg.setColor(1, 1, 1, 1)
    lg.draw(mesh, x, y, angle, sx, 1)
    mesh:release()
end

-- grown: the second time, over the torso, where the sleeve is sewn to the shoulder; "over": and all of the arm lies there
-- only: "lower", the forearm and the hand; "hand", that alone. arm.apart: the hand is drawn by itself, below
local function joinedArm(kit, arm, grown, only)
    local a, S, E, H = kit.arm, arm.shoulder, arm.elbow, arm.hand
    local plates = kit.joined == "pads"
    local F = plates and arm.foreFrom or E
    local upper, mirrorU = halfOf(kit, "upperArm", arm.side, arm.dead)
    local fore, mirrorF = halfOf(kit, "forearm", arm.side, arm.dead)
    local radii = arm.radii or { a.shoulderR, a.elbowR, a.wristR }
    local dx, dy = H[1] - F[1], H[2] - F[2]
    local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
    local back = math.min(math.max(2, arm.cuff or R.WRIST), len * 0.55) -- cuff: the pose's own
    local toward = math.atan2(dy, dx) + wristBend(arm, math.atan2(dy, dx))
    local wrist = { H[1] - math.cos(toward) * back, H[2] - math.sin(toward) * back }
    local hem = toward - math.atan2(wrist[2] - F[2], wrist[1] - F[1]) -- how far the hand is turned against the sleeve, which runs to the wrist
    hem = (hem + math.pi) % (2 * math.pi) - math.pi
    local grip = arm.grip or {}
    local function width(k) return math.max(0.9, math.min(1.15, k)) end
    local near, far = { width(radii[1] / a.shoulderR), width(radii[2] / a.elbowR) }, { width((arm.foreR or radii[2]) / a.elbowR), width(radii[3] / a.wristR) }
    if arm.wide then -- how wide this pose has the sleeve, against how it is painted: at the shoulder, the elbow and the cuff
        local function share(i) return math.max(0.6, math.min(1.6, arm.wide[i] or 1)) end
        near, far = { share(1), share(2) }, { share(2), share(3) }
    end
    -- a hand the poses hide behind a launcher or flare: here it holds it
    local shown = not grip.hidden or arm.holding
    if shown and grip.kind ~= "none" and (only == "hand" or not arm.apart) then
        local images = kit.images
        local name = images[grip.hand] and grip.hand or images[R.HAND_DETAIL[grip.map]] and R.HAND_DETAIL[grip.map]
            or R.HAND_KIND[grip.map] or (grip.kind == "palm" and "handOpen") or grip.hidden and "handGrip" or "handFist"
        if arm.dead then -- from the front he may have hands of his own, one closed and one open
            local front = (grip.kind == "palm" or R.HAND_KIND[grip.map] == "handOpen") and "deadPalm" or "deadFist"
            if images[front] then name = front end
        end
        local inside = 99
        for row = fore.by - 3, fore.by - 1 do
            local l, r = rowEdges(fore, row)
            inside = math.min(inside, -l, r)
        end
        handOnWrist(images[name] or images.handFist, H[1], H[2], toward - math.pi / 2, arm.side == "right" and -1 or 1, back,
            hem, inside * far[2] - 0.4, grown and true)
    end
    if only == "hand" then return end
    if plates then -- plates lie over each other: the upper arm with its elbow guard is the higher one
        outlined(0.6, 0.9, function() plateSleeve(fore, F, wrist, mirrorF, far[1], far[2], arm.side) end)
        outlined(0.6, 0.9, function() plateSleeve(upper, S, E, mirrorU, near[1], near[2], arm.side) end, only == "lower" and { E[1], E[2], R.GUARD } or nil)
        return
    end
    local function sleeve(only)
        limbHalves({ from = S, joint = E, to = wrist, upper = upper, lower = fore, upperMirror = mirrorU, lowerMirror = mirrorF,
            upperWidth = near, lowerWidth = far, outward = arm.outward, grown = grown, only = only, side = arm.side, hem = hem })
    end
    outlined(hemWidth or 0.7, hemWidth and 1 or 0.85, function() sleeve("end") end, nil, hemWidth and "over") -- the cuff's edge, over the wrist
    sleeve(only)
end

R.outlined = function(...)
    outlined(...)
    if depth == 0 then for i in pairs(spare) do spare[i]:release(); spare[i] = nil end end
end

-- What he holds. kit.items (script_paint.lua): pictures and drawings of the unit's own by name, and only = true when
-- items = false in parts.lua leaves the engine's off. A joined man's are drawn (script_items.lua), the others simple shapes.
local function itemOf(kit, p)
    local as = p.fired and p[1] .. "Fired" or p.bore and p[1] .. "Up"
    local own = kit.items and (as and kit.items[as] or kit.items[p[1]])
    if own or kit.items and kit.items.only or not isJoined(kit) then return own or nil end
    return as and soldierProps.drawn(as) or soldierProps.drawn(p[1])
end

local function itemShown(kit, p)
    if p[1] == "part" then return not isJoined(kit) end -- a piece of the kit's own drawing; a joined man has his own
    return itemOf(kit, p) ~= nil or not (kit.items and kit.items.only)
end

-- The poses are made for the simple hands, which some things lie over. A joined man's hand closes round them, so there a
-- prop may say in joined = { x, y, angle, hand =, layer = } where it is for him: with hand = "left" or "right" in that
-- hand's own space (fingers to +y), so that it goes along wherever the arm does.
-- pose.stands: where his joints are as the game's own men have them, for a man of their build: one in plates, or whose arms start elsewhere,
-- stands as the pose says. The elbows (settled) go over into natural ones (naturalElbow) when somebody moves a hand.
local joinedPoses = { [true] = setmetatable({}, { __mode = "k" }), [false] = setmetatable({}, { __mode = "k" }) }
function R.joinedPose(kit, pose)
    if not (pose and isJoined(kit)) then return pose end
    local s = kit.shoulders
    local usual = kit.joined ~= "pads" and math.abs(math.abs(s.left[1]) - 18) < 2.5 and math.abs(s.left[2] + 7) < 2.5
    local joinedPoses = joinedPoses[usual]
    local as = joinedPoses[pose]
    if as then return as end
    as = pose
    local function change(key, value)
        if as == pose then as = {} for k, v in pairs(pose) do as[k] = v end end
        as[key] = value
    end
    if pose.flipY then
        local flip = R.joinedPose(kit, pose.flipY)
        if flip ~= pose.flipY then change("flipY", flip) end
    end
    local other
    for i, p in ipairs(pose.props or {}) do
        if p.joined then
            other = other or { unpack(pose.props) }
            local q = {}
            for k, v in pairs(p) do q[k] = v end
            q.joined, q.hand = nil, nil
            for k, v in pairs(p.joined) do q[type(k) == "number" and k + 1 or k] = v end
            other[i] = q
        end
    end
    if other then change("props", other) end
    if pose.stands and usual then
        local at = R.merge({}, pose.stands)
        for _, side in ipairs({ "left", "right" }) do
            local arm = at[side]
            if arm then arm.settled, arm.elbow = { arm.hand[1], arm.hand[2], arm.elbow[1], arm.elbow[2] }, nil end
            if not pose[side] then at[side] = nil end
        end
        for key, value in pairs(R.merge(as, at)) do change(key, value) end
        as.stands = nil
    end
    joinedPoses[pose] = as
    joinedPoses[as] = as
    return as
end

local function drawItem(kit, p)
    local own = itemOf(kit, p)
    if not own then return soldierProps.draw(kit, p) end
    lg.push()
    lg.translate(p[2] or 0, p[3] or 0)
    lg.rotate(math.rad(p[4] or 0))
    lg.scale(p.scale or 1)
    lg.setColor(1, 1, 1, 1)
    if own.live then
        useLine(kit)
        if own.line then outlined(lineWidth, 1, function() soldierLive.draw(own) end) else soldierLive.draw(own) end
    else lg.draw(own, 0, 0, 0, 1, 1, own:getWidth() / 2, own:getHeight() / 2) end
    lg.pop()
end

-- What lies over what in a joined man, from below to above. pose.order puts one of them elsewhere, e.g.
-- { leftArm = 35 } for an arm over his back. leftForearm and rightForearm are there only when they are asked for, or when
-- the hand holds his helmet: the forearm and its hand once more, over what is below them. leftHand and rightHand too are only
-- there when they are asked for: a hand by itself below its arm, under a thing that lies on it, or with the forearm above it.
-- What he holds has names for the usual places, layer = "mid", or a number of its own: over = on his hands, under his head.
-- Pieces of his own that hang on a part of him (data-on in parts.svg, own in parts.lua) join the list with their own number.
R.ORDER = { under = 0, legs = 10, body = 15, mid = 16, leftArm = 20, rightArm = 20, torso = 30, extra = 34, over = 36, shouldered = 38, head = 40, forearm = 45, top = 60 }
function R.levelOf(prop) -- where a thing he holds lies among them
    local layer = prop.layer or "mid"
    if type(layer) == "number" then return layer end
    return layer == "mid" and prop[1] == "bazooka" and R.ORDER.shouldered or R.ORDER[layer] or R.ORDER.mid -- a tube on his shoulder
end

-- What lies over what: { torso = 30, head = 40, leftArm = 20, ... } for this pose, extra parts too. leftForearm and
-- rightForearm are only there when the forearm lies higher than the rest of its arm.
local function layersOf(kit, pose, arms)
    local h, order, at = pose.helmet, pose.order or {}, {}
    at.torso, at.head = order.torso or R.ORDER.torso, order.head or R.ORDER.head
    if pose.legs then at.legs = order.legs or R.ORDER.legs end
    for _, side in ipairs({ "left", "right" }) do
        local arm = arms[side]
        if arm then
            at[side .. "Arm"] = order[side .. "Arm"] or R.ORDER[side .. "Arm"]
            local fore, hand = order[side .. "Forearm"], order[side .. "Hand"]
            at[side .. "Hand"] = hand
            if not fore and hand and hand >= at[side .. "Arm"] then fore = hand end
            if not fore and side == pose.front and at[side .. "Arm"] < R.ORDER.head then -- the hand on his helmet
                local dx, dy = arm.hand[1] - h[1], arm.hand[2] - h[2]
                if dx * dx + dy * dy < 144 then fore = R.ORDER.forearm end
            end
            at[side .. "Forearm"] = fore
        end
    end
    local back = pose.dead and "fallen" or pose.legs and "lying" or pose.gear and "hunched" or "upright"
    for _, extra in ipairs(kit.extras or {}) do
        if not extra.poses and not pose.dead or extra.poses and extra.poses:find(back) then at[extra.name] = order[extra.name] or extra.order or R.ORDER.extra end -- from the front only what says so
    end
    return at
end

-- thing(p): draws one of the things he holds, unless this man has none of it
local function drawJoined(kit, pose, arms, bodyAngle, thing)
    useLine(kit)
    local h, order, pads = pose.helmet, layersOf(kit, pose, arms), kit.joined == "pads"
    local dead = pose.dead
    if soldierLive then soldierLive.man = { lying = pose.legs and not dead and 1 or 0, fallen = dead and 1 or 0, head = (h[3] or bodyAngle) - bodyAngle } end
    for side, arm in pairs(arms) do arm.outward = { rotate(side == "left" and -1 or 1, 0, bodyAngle) } end
    -- What a part of his own that hangs on a limb is told of it, so that it can be drawn as the hollow thing it is (a shoulder
    -- plate): how far the limb is raised, 0 hanging down and 90 level, by how much of its length one sees from above; and how far
    -- it points to his outside, 0 straight ahead, 90 sideways, 180 back.
    local function limbSeen(side, half, from, to)
        local name = side and ({ Arm = "upperArm", Forearm = "forearm", Thigh = "thigh", Shin = "shin" })[half]
        local p = name and halfOf(kit, name, side, dead)
        if not (p and p.by) then return end
        if dead then soldierLive.man.raised, soldierLive.man.out = 90, 90 return end -- flung out, and from the front
        local dx, dy = rotate(to[1] - from[1], to[2] - from[2], -bodyAngle)
        soldierLive.man.raised = math.deg(math.asin(math.min(1, math.sqrt(dx * dx + dy * dy) / math.max(1, p.by - p.ay))))
        soldierLive.man.out = math.deg(math.atan2(side == "left" and -dx or dx, dy))
    end
    -- Of the painted views of a part the one whose limb points most nearly the same way. Lying on his belly he is tipped forwards.
    local function viewOf(views)
        local function way(raised, out)
            local r, o = math.rad(math.min(90, raised)), math.rad(out)
            return math.sin(r) * math.sin(o), math.sin(r) * math.cos(o), math.cos(r)
        end
        local man, best, most = soldierLive.man, nil, nil
        local x, y, z = way((man.raised or 35) + 50 * man.lying, man.out or 30)
        for _, view in ipairs(views) do
            local a, b, c = way(view.raised or 35, view.out or 30)
            local near = a * x + b * y + c * z
            if not most or near > most then best, most = view, near end
        end
        return best
    end
    local function place(p, on)
        lg.push()
        lg.translate(h[1], h[2])
        if on ~= "head" and pose.body then lg.translate(pose.body.x or 0, pose.body.y or 0) end
        lg.rotate(math.rad(on == "head" and h[3] or bodyAngle))
        if on == "hips" then
            lg.translate(0, fallenAt(kit, "waist"))
            lg.rotate(math.rad(pose.waist or 0))
        end
        -- the game mirrors some torsos; his badge and holster stay on their own side
        drawPiece(p, 0, 0, 0, on ~= "head" and p.mirrored == true and -1 or 1)
        lg.pop()
    end

    local layers = {}
    -- group: neighbours with the same one get one line round all of them; nil: no line. near: as outlined() has it.
    local function add(at, group, draw, near) layers[#layers + 1] = { at = at, n = #layers, group = group, draw = draw, near = near } end
    for _, p in ipairs(pose.props or {}) do
        local at = R.levelOf(p)
        -- his hands are drawn over his body once more, so what lies higher than an arm has to come after that
        if at > math.min(order.leftArm or order.torso, order.rightArm or order.torso) and at < order.torso + 0.6 then at = order.torso + 0.6 end
        add(at, nil, function() thing(p) end)
    end
    if pose.legs then
        add(order.legs, dead and not pads and "man" or "legs", function()
            for _, side in ipairs({ "left", "right" }) do
                if pose.legs[side] then joinedLeg(kit, pose.legs[side], side, dead) end
            end
        end)
    end
    local torso = order.torso
    local chest = dead and "deadChest" or pose.legs and "torsoProne" or pose.gear and "torsoCrouch" or "torso"
    add(torso, pads and "torso" or "man", function() place(piece(kit, chest), "torso") end)
    if dead and piece(kit, "deadHips") then add(torso, pads and "torso" or "man", function() place(piece(kit, "deadHips"), "hips") end) end -- his belt lies over his shirt
    add(order.head, "head", function() place(piece(kit, dead and "deadHead" or "head"), "head") end)
    for _, side in ipairs({ "left", "right" }) do
        local arm = arms[side]
        local at, hand = order[side .. "Arm"], order[side .. "Hand"]
        if arm and hand and hand < at then
            arm.apart = true
            add(hand, side .. "Hand", function() joinedArm(kit, arm, false, "hand") end)
        end
        if arm and pads then add(at, at > torso and side or "arms", function() joinedArm(kit, arm) end)
        elseif arm then
            add(math.min(at, R.ORDER[side .. "Arm"], torso - 1), "man", function() joinedArm(kit, arm) end)
            -- the sleeve sewn to his shoulder, and all of the arm with it when it lies over him
            if at > torso then add(at, side, function() joinedArm(kit, arm, "over") end)
            else add(torso + 0.5, "man", function() outlined(0.8, 0.9, function() joinedArm(kit, arm, true) end, nil, true) end) end
        end
        local fore = order[side .. "Forearm"]
        if fore then
            -- the hand on his helmet, and as much of the forearm as lies there; the rest of the arm is drawn already.
            -- Plates: the whole of it, with the elbow guard.
            local S, E, H = arm.shoulder, arm.elbow, arm.hand
            local la, lb = math.max(0.01, math.sqrt((E[1] - S[1]) ^ 2 + (E[2] - S[2]) ^ 2)), math.max(0.01, math.sqrt((H[1] - E[1]) ^ 2 + (H[2] - E[2]) ^ 2))
            local wx, wy = (E[1] - S[1]) / la + (H[1] - E[1]) / lb, (E[2] - S[2]) / la + (H[2] - E[2]) / lb
            local w = math.max(0.01, math.sqrt(wx * wx + wy * wy))
            local round = pose.order and (pose.order[side .. "Forearm"] or pose.order[side .. "Hand"]) and { E[1], E[2], 60 } or { h[1], h[2], 18 }
            round.from, round.way = E, { wx / w, wy / w }
            add(fore, side .. "Forearm", function() joinedArm(kit, arm, false, "lower") end, not pads and round or nil)
        end
    end
    for _, extra in ipairs(kit.extras or {}) do
        if order[extra.name] and not (pose.hidden and pose.hidden[extra.name]) then
            local side, half = extra.on:match("^(%l+)(%u%l+)$") -- leftForearm, rightThigh, leftHand ...
            local arm, leg = side and arms[side], side and pose.legs and pose.legs[side]
            local from, to
            if half == "Arm" and arm then from, to = arm.shoulder, arm.elbow
            elseif (half == "Forearm" or half == "Hand") and arm then from, to = arm.elbow, arm.hand
            elseif half == "Thigh" and leg then from, to = leg.hip, leg.knee
            elseif half == "Shin" and leg then from, to = leg.knee, leg.foot end
            if from or extra.on == "torso" or extra.on == "head" or extra.on == "hips" and dead then
                local at, own = order[extra.name], arm and order[side .. "Arm"]
                if own and not pads and own <= torso and at >= own and at < torso + 0.6 then at = torso + 0.6 end -- over the sleeve that is sewn on
                add(at, extra.line and extra.name or nil, function()
                    if not from then return place(extra.piece, extra.on) end
                    local at = half == "Hand" and to or from
                    limbSeen(side, half, from, to)
                    if extra.views then drawPiece(viewOf(extra.views), at[1], at[2], math.rad(bodyAngle), 1, 1)
                    else drawPiece(extra.piece, at[1], at[2], math.atan2(to[2] - from[2], to[1] - from[1]) - math.pi / 2, 1, 1) end
                    soldierLive.man.raised, soldierLive.man.out = nil, nil
                end)
            end
        end
    end
    table.sort(layers, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.n < b.n end)
    local i = 1
    while layers[i] do
        local last = i
        while layers[i].group and layers[last + 1] and layers[last + 1].group == layers[i].group do last = last + 1 end
        local first = i
        local function draw() for j = first, last do layers[j].draw() end end
        if layers[i].group then outlined(lineWidth, 1, draw, layers[i].near) else draw() end
        i = last + 1
    end
    for level in pairs(spare) do spare[level]:release(); spare[level] = nil end
    lg.setColor(1, 1, 1, 1)
end

-- Where the elbow of a joined arm goes. Seen from above an upper arm hangs down and shows about half its length, while the
-- forearm lies nearly flat and shows most of it; the poses, traced from small frames, often have it the other way round:
-- a long upper arm with a stub at its end. The hand stays where it is, on the weapon. Of the places near the pose's own
-- elbow the one is taken that gives both halves their length, with the elbow out to his side, clear of his head and never
-- bent forwards.
-- An arm that hangs, its hand beside him and near his shoulder, is seen end on: one short straight line from the shoulder
-- to the fist, as the game's own men have it (the free arm of call, observe and fragThrow1). One that holds something
-- before his chest has its upper arm hanging: a short round end just ahead of the shoulder, then the forearm.
-- And one that reaches far out is as good as straight (flare5, faustToss, fragThrow3).
R.UPPER, R.FORE = 14, 23 -- units, to the middle of the hand
R.PLATED = 3 -- armour: both halves longer, since shoulder pad and elbow guard cover much of them
local function naturalElbow(arm, head, bodyAngle, more)
    local S, E, H = arm.shoulder, arm.elbow, arm.hand
    local outX, outY = rotate(arm.side == "left" and -1 or 1, 0, bodyAngle)
    local reach = math.sqrt((H[1] - S[1]) ^ 2 + (H[2] - S[2]) ^ 2) -- a hand close to his shoulder: the whole arm hangs lower
    local long, short = math.min(R.FORE, 9 + reach * 0.6) + more, math.min(R.UPPER, 7 + reach * 0.3) + more
    local alongX, alongY = (H[1] - S[1]) / math.max(1, reach), (H[2] - S[2]) / math.max(1, reach)
    local out, ahead = (H[1] - S[1]) * outX + (H[2] - S[2]) * outY, (H[2] - S[2]) * outX - (H[1] - S[1]) * outY
    if arm.side == "left" then ahead = -ahead end
    if not arm.prone and (reach <= 24 and out > 1.5 or reach <= 30 and out > 10 and ahead > 14) then
        local fore = math.max(13, reach * 0.55)
        return { H[1] - alongX * fore + outX, H[2] - alongY * fore + outY }
    elseif not arm.prone and (arm.holding or out > -4 and ahead > 20) and out > -14 and out <= 1.5 and ahead > 18 and ahead < 30 then
        local side, up = 5 - out, 9 - ahead
        local fore = math.sqrt(side * side + up * up)
        local k, turn = math.min(math.max(fore, 13), 25) / fore, arm.side == "left" and -1 or 1
        side, up = out + side * k, (ahead + up * k) * turn
        return { S[1] + outX * side - outY * up, S[2] + outY * side + outX * up }
    elseif not arm.prone and reach >= 36 then
        return { S[1] + alongX * reach * 0.42 + outX * 2, S[2] + alongY * reach * 0.42 + outY * 2 }
    end
    local behind = arm.side == "left" and 1 or -1 -- the side of the line from shoulder to hand that an elbow can bend to
    local best, bx, by = math.huge, E[1], E[2]
    for turn = 0, 355, 5 do
        local c, s = math.cos(math.rad(turn)), math.sin(math.rad(turn))
        for upper = 9, 23 do
            local x, y = S[1] + c * upper, S[2] + s * upper
            local fore = math.sqrt((H[1] - x) ^ 2 + (H[2] - y) ^ 2)
            local cost = (upper - short) ^ 2 * (upper < short and 1 or 0.5) + (fore - long) ^ 2 * (fore < long and 1 or 1.5)
                + ((x - E[1]) ^ 2 + (y - E[2]) ^ 2) * 0.4 + math.max(0, 20 - fore) ^ 2 * 6 + math.max(0, 13 - upper) ^ 2 * 6 - upper * (c * outX + s * outY) * 1.2
                + math.max(0, 19 - math.sqrt((x - head[1]) ^ 2 + (y - head[2]) ^ 2)) ^ 2 * 2
                + math.max(0, math.abs(x) - 40, math.abs(y) - 40) ^ 2 * 4
            -- a forearm folded flat on its upper arm looks like a stump: leave the elbow open
            local open = fore > 0 and (c * (H[1] - x) + s * (H[2] - y)) / fore or -1
            cost = cost + math.max(0, -0.5 - open) ^ 2 * 2500 + math.max(0, 13 - fore) ^ 2 * 20 -- and room for the wrist in the sleeve
            cost = cost + math.max(0, -behind * (alongX * (y - S[2]) - alongY * (x - S[1]))) ^ 2 * 4
            if cost < best then best, bx, by = cost, x, y end
        end
    end
    return { bx, by }
end

-- His arms as they are drawn in a pose.
-- An arm seen from the front is as long as it is: the elbow is where both halves reach, on the side where the pose has it.
local function frontElbow(kit, S, E, H)
    local a, b = fallenAt(kit, "upper"), fallenAt(kit, "fore")
    local dx, dy = H[1] - S[1], H[2] - S[2]
    local d = math.max(0.01, math.sqrt(dx * dx + dy * dy))
    dx, dy = dx / d, dy / d
    if d >= a + b then return { S[1] + dx * d * a / (a + b), S[2] + dy * d * a / (a + b) } end
    d = math.max(d, math.abs(a - b) + 0.5)
    local along = (a * a + d * d - b * b) / (2 * d)
    local off = math.sqrt(math.max(0, a * a - along * along)) * (dx * (E[2] - S[2]) - dy * (E[1] - S[1]) >= 0 and 1 or -1)
    return { S[1] + dx * along - dy * off, S[2] + dy * along + dx * off }
end

-- body = { angle, x, y }: x and y are how far his body lies from its usual place under his head, as when he pushes it forward.
local function armsOf(kit, pose, bodyAngle)
    local h = pose.helmet
    local outX, outY = isJoined(kit) and pose.body and pose.body.x or 0, isJoined(kit) and pose.body and pose.body.y or 0
    local dead = isFallen(kit, pose)
    local bandSide = not pose.hideArmband and (pose.bandSide or kit.arm.bandSide)
    local arms = {}
    for _, side in ipairs({ "left", "right" }) do
        local p = pose[side]
        if p then
            local at = kit.shoulders[side]
            if dead then
                local from = fallenAt(kit, "shoulder")
                at = { side == "left" and -from[1] or from[1], from[2] }
            end
            local sx, sy = rotate(at[1], at[2], bodyAngle)
            -- p.shoulder (sprite px) moves where the arm starts, e.g. lower under the
            -- torso when only the forearm should show
            arms[side] = {
                shoulder = p.shoulder or { h[1] + sx, h[2] + sy }, elbow = p.elbow, mid = p.mid, hand = p.hand,
                grip = p.grip, handAngle = p.handAngle, tone = p.tone, radii = p.radii, wide = p.wide, cuff = p.cuff, foreFrom = p.foreFrom,
                foreR = p.foreR, crease = p.crease, sleeve = p.sleeve, foreTop = p.foreTop,
                upperTone = p.upperTone, oneShape = p.oneShape, upperTop = p.upperTop, sleeveShape = p.sleeveShape,
                dead = dead, holding = pose.props ~= nil, edge = pose.armEdge, band = kit.colors.armband and side == bandSide, side = side, prone = pose.legs ~= nil,
            }
            if isJoined(kit) and p.elbow and p.hand then
                -- a pose may move the shoulder of an ordinary arm; a joined one grows out of the torso's own
                local arm = arms[side]
                arm.shoulder = { h[1] + outX + sx, h[2] + outY + sy }
                local rx, ry = arm.hand[1] - arm.shoulder[1], arm.hand[2] - arm.shoulder[2]
                local reach = math.max(0.1, math.sqrt(rx * rx + ry * ry))
                if reach < 8 and not dead then -- his hand on his own shoulder (pinCover): no arm folds that far
                    arm.hand = { arm.shoulder[1] + rx / reach * 14, arm.shoulder[2] + ry / reach * 14 }
                end
                if not p.exact then -- exact: the pose means its elbow
                    local function natural(of)
                        if dead then return frontElbow(kit, of.shoulder, p.elbow, of.hand) end
                        return naturalElbow(of, h, bodyAngle, kit.joined == "pads" and R.PLATED or 0)
                    end
                    arm.elbow = natural(arm)
                    -- where hand and elbow are in the game's own pose. Moved from there, the arm goes over into its natural place
                    local s = not (dead and kit.fallen and kit.fallen.shoulder) and p.settled
                    local moved = s and math.sqrt((arm.hand[1] - s[1]) ^ 2 + (arm.hand[2] - s[2]) ^ 2) / 8 or 1
                    if moved < 0.01 then arm.elbow = { s[3], s[4] }
                    elseif moved < 1 then
                        local there = {}
                        for k, v in pairs(arm) do there[k] = v end
                        there.hand, there.elbow = { s[1], s[2] }, p.elbow
                        local usual = natural(there)
                        arm.elbow = { arm.elbow[1] + (s[3] - usual[1]) * (1 - moved), arm.elbow[2] + (s[4] - usual[2]) * (1 - moved) }
                    end
                end
                arm.foreFrom, arm.foreTop, arm.wrist = nil, nil, p.wrist
            end
        end
    end
    return arms
end

-- What lies over what in a pose, for the editor (layersOf). nil for men who aren't joined.
function R.layers(kit, pose)
    if not (isJoined(kit) and pose and pose.helmet) or pose.dead and not isFallen(kit, pose) then return nil end
    return layersOf(kit, pose, armsOf(kit, pose, pose.body and pose.body.angle or 0))
end
-- Where the joints of a joined man's arms really are, for the pose editor: { left = { shoulder, elbow, hand, wrist }, ... },
-- wrist: how far the hand is bent, turn: which way its fingers point (0: +y), in degrees. nil for men who are drawn as their pose says.
function R.bones(kit, pose)
    if not (isJoined(kit) and pose and pose.helmet) or pose.dead and not isFallen(kit, pose) then return nil end
    local out = {}
    for side, arm in pairs(armsOf(kit, pose, pose.body and pose.body.angle or 0)) do
        if arm.elbow and arm.hand then
            local angle = math.atan2(arm.hand[2] - arm.elbow[2], arm.hand[1] - arm.elbow[1])
            out[side] = { shoulder = arm.shoulder, elbow = arm.elbow, hand = arm.hand, wrist = math.deg(wristBend(arm, angle)), turn = math.deg(jointTurn(arm)) - 90 }
        end
    end
    return out
end

function R.draw(kit, pose)
    kit, pose = poseKit(kit, pose), R.joinedPose(kit, pose)
    local h = pose.helmet
    local bodyAngle = pose.body and pose.body.angle or 0
    local arms = armsOf(kit, pose, bodyAngle)
    local function thing(p)
        -- p.kit: only for that kit (e.g. the allied handset vs the German radio)
        -- (a kit's family counts too: the commando carries the US handset)
        local family = soldierPoses and soldierPoses.FAMILY and soldierPoses.FAMILY[kit.name]
        if not (soldierProps and itemShown(kit, p) and (not p.kit or p.kit == kit.name or p.kit == family)) then return end
        -- A held prop uses the hand's position and angle as its origin.
        local arm = p.hand and arms[p.hand]
        if arm then
            lg.push()
            lg.translate(arm.hand[1], arm.hand[2])
            lg.rotate(isJoined(kit) and arm.elbow and jointTurn(arm) - math.pi / 2 or math.rad(handDegrees(arm)))
            drawItem(kit, p)
            lg.pop()
        elseif not p.hand then
            drawItem(kit, p)
        end
    end
    if isJoined(kit) then return drawJoined(kit, pose, arms, bodyAngle, thing) end
    local function props(layer) -- he has four places for them; a number, or "over", is the nearest of these
        for _, p in ipairs(pose.props or {}) do
            local at = p.layer or "mid"
            if type(at) == "number" then at = at < R.ORDER.body and "under" or at < R.ORDER.mid and "body" or at < R.ORDER.torso and "mid" or "top" end
            if (at == "over" and "top" or at) == layer then thing(p) end
        end
    end
    props("under")
    -- A painted torso (script_paint.lua) stands in for the whole body group:
    -- the torso and the gear on his back, in the version for this pose
    -- (lying flat, hunched, or upright).
    local paintedTorso = kit.images and ((pose.legs and piece(kit, "torsoProne"))
        or (not pose.legs and pose.gear and (piece(kit, "torsoCrouch") or piece(kit, "torso")))
        or (not pose.legs and not pose.gear and piece(kit, "torso"))) or nil
    local override = bodyOverride(kit, pose)
    if paintedTorso and override then
        local source = paintedTorso.state and soldierPoses and soldierPoses.get(paintedTorso.state, kit.name)
        if not source or bodyOverride(kit, source.flipY or source) ~= override then paintedTorso = nil end
    end
    -- legs (prone states) under everything, then the lower back and belt
    -- (pose.back: parts in body space, like kit.body)
    if pose.legs and kit.leg then
        for _, side in ipairs({ "left", "right" }) do
            if pose.legs[side] then drawLeg(kit, pose.legs[side], side) end
        end
    end
    -- Only a new, non-empty crouch painting owns the lower back and shared
    -- gear. Old sheets and upright torso fallbacks still need the rig layers.
    local completeCrouch = pose.gear and paintedTorso and paintedTorso.completeCrouch
    if pose.back and not (paintedTorso and pose.legs or completeCrouch) then
        lg.push()
        lg.translate(h[1], h[2])
        lg.rotate(math.rad(bodyAngle))
        drawBack(kit, pose)
        lg.pop()
    end
    -- arms first, tucked under the torso (as in the game: the torso oval covers
    -- their tops), then the torso, then the pack and straps
    for _, side in ipairs({ "left", "right" }) do
        if arms[side] and side ~= pose.front and not (pose.over and pose.over[side]) then
            drawArm(kit, arms[side], bodyAngle)
        elseif arms[side] and side == pose.front and arms[side].foreTop and not pose.upperOver then
            drawArm(kit, arms[side], bodyAngle, "upper") -- under the torso and helmet
        elseif arms[side] and side == pose.front and pose.frontUnderTorso then
            -- (German pinned: the arm goes under the torso) the
            -- whole arm here; only where it crosses the helmet is it drawn
            -- again on top (below)
            drawArm(kit, arms[side], bodyAngle)
        end
    end
    lg.push()
    lg.translate(h[1], h[2])
    lg.rotate(math.rad(bodyAngle))
    if paintedTorso then
        local mirror = gearMirrored(kit, pose) ~= (paintedTorso.mirrored == true)
        drawPiece(paintedTorso, 0, 0, 0, mirror and -1 or 1)
        if not completeCrouch then drawCoverGear(kit, pose) end
    else
        drawTorso(kit, pose, true)
    end
    lg.pop()
    props("body")
    -- pose.over = { side = true }: an arm lying over the torso and back gear
    -- but under the helmet (German pinCover: the right arm flung out)
    for _, side in ipairs({ "left", "right" }) do
        if arms[side] and pose.over and pose.over[side] and side ~= pose.front then
            drawArm(kit, arms[side], bodyAngle)
        elseif arms[side] and side == pose.front and arms[side].foreTop and pose.upperOver then
            -- pose.upperOver (German pinned): that upper arm lies over the
            -- torso's side too, under the helmet
            drawArm(kit, arms[side], bodyAngle, "upper")
        end
    end
    -- grip.under: a hand tucked under the head (prone: the fingers peek out
    -- round the helmet's edge), drawn before the helmet
    for _, side in ipairs({ "left", "right" }) do
        local arm = arms[side]
        if arm and arm.grip and arm.grip.under then drawArmHand(kit, arm) end
    end
    lg.push()
    lg.translate(h[1], h[2])
    lg.rotate(math.rad(h[3] or bodyAngle)) -- no helmet angle: it faces where the body faces
    local hp = kit.parts.helmet
    drawHead(kit)
    lg.pop()
    if pose.front and arms[pose.front] then
        local fa = arms[pose.front]
        if pose.frontUnderTorso then
            -- the arm again, masked to the helmet (its outline included), so
            -- it lies over the helmet but stays under the torso
            lg.stencil(function()
                lg.push()
                lg.translate(h[1], h[2])
                lg.rotate(math.rad(h[3] or bodyAngle))
                lg.ellipse("fill", 0, 0, hp.rx + kit.ow * 1.5, hp.ry + kit.ow * 1.5)
                lg.pop()
            end, "replace", 1)
            lg.setStencilTest("greater", 0)
            drawArm(kit, fa, bodyAngle, "fore")
            lg.setStencilTest()
        else
            drawArm(kit, fa, bodyAngle, fa.foreTop and "fore" or nil)
        end
    end
    drawList(kit, pose.extra)
    props("mid")
    for _, side in ipairs({ "left", "right" }) do
        local arm = arms[side]
        if arm and not (arm.grip and arm.grip.under) then drawArmHand(kit, arm) end
    end
    props("top")
    lg.setColor(1, 1, 1, 1)
end

-- Bake one pose into a canvas the size of the game's sprite for that state
-- (100x100 for most; pose.size = { w, h } for the few that differ), with the
-- soldier at its centre, scaled by pose.scale (a few game states draw him bigger).
-- One frame drawn to its pixels (an ImageData); tools save these as PNGs.
-- kit.detail: how many pixels a frame holds per pixel of the game's own (2: a
-- 200x200 picture shown at the size of a 100x100 one, for sharp screens).
function R.bakePixels(kit, pose)
    local w, h = R.SIZE, R.SIZE
    if pose.size then w, h = pose.size[1], pose.size[2] end
    -- The game's tight crops can cut through raised arms, knees and fingertips
    -- (up to 7 pixels past the frame; tests/engineTest edges checks them all).
    -- The game anchors frames at their centre, so pad equally on both sides.
    local whole = pose.dead and not isFallen(kit, pose) -- the fallen man as one picture
    if not whole then w, h = w + 16, h + 16 end
    -- those crops fit the game's own men; a painted one may carry skis or wear a cloak
    if not pose.dead and kit.images then w, h = math.max(w, R.SIZE + 16), math.max(h, R.SIZE + 16) end
    -- multisampled so shape edges blend like the game's soft-edged art
    -- (falls back to a plain canvas where MSAA isn't available)
    local detail = kit.detail or 1
    local ok, canvas = pcall(lg.newCanvas, w, h, { msaa = 8, dpiscale = detail })
    if not ok then canvas = lg.newCanvas(w, h, { dpiscale = detail }) end
    lg.push("all")
    lg.setCanvas({ canvas, stencil = true }) -- (stencil: mesh shapes mask their shine)
    lg.clear(0, 0, 0, 0)
    lg.origin()
    lg.translate(w / 2, h / 2)
    if pose.scale then lg.scale(pose.scale, pose.scale) end
    -- flipY: the game reuses some frames upside down (axis_bazooka is
    -- axis_bazooka1 flipped); pose.flipY = the pose to draw flipped
    if pose.flipY then
        lg.scale(1, -1)
        pose = pose.flipY
    end
    -- (a part with a bad colour must not leave the canvas bound: pop first,
    -- then report)
    -- pose.dead: the front-view dead body (script_dead.lua), not top-down
    local ok2, err
    if whole and piece(kit, "dead") then
        -- a painted body on the ground (script_paint.lua), centred
        local body = piece(kit, "dead")
        ok2, err = pcall(function()
            useLine(kit)
            if kit.joined then R.outlined(lineWidth, 1, function() drawPiece(body, 0, 0) end) else drawPiece(body, 0, 0) end
        end)
    elseif whole and soldierDead then
        ok2, err = pcall(soldierDead.draw, kit, pose)
    else
        ok2, err = pcall(R.draw, kit, pose)
    end
    lg.pop()
    if not ok2 then error(err, 0) end
    local pixels = canvas:newImageData()
    canvas:release()
    return pixels
end

-- Handed back as a plain image: a canvas loses its contents when the window
-- mode changes (the game's fullscreen/windowed buttons), which left every
-- baked soldier invisible (2026-11-21); an image keeps them.
function R.bake(kit, pose)
    local detail = kit.detail or 1
    local image = lg.newImage(R.bakePixels(kit, pose), { dpiscale = detail, mipmaps = detail > 1 })
    -- a fine frame shrinks to a quarter on a small screen: mipmaps keep its lines from breaking up as he
    -- turns, and 1 keeps them as sharp as a 100x100 frame (measured; 0 blurs every turned man)
    if detail > 1 then image:setMipmapFilter("linear", 1) end
    return image
end

-- The rig's single pieces, for the parts-sheet maker (tools/soldierViewer/template.lua),
-- which draws each one on its own as the picture to paint over.
R.pieces = { head = drawHead, helmet = helmet, torso = drawTorso, back = drawBack,
    poseKit = poseKit, gearMirrored = gearMirrored, arm = drawArm, hand = drawHand, list = drawList, leg = drawLeg }

return soldierRig
