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
    local w, h = p.image:getDimensions()
    local fx, fy = -math.sin(math.rad(paintedAngle)), math.cos(math.rad(paintedAngle))
    local delta = math.rad(footAngle - paintedAngle)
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
    if arm.foreTop or (joined and fore) then drawUpper(); drawFore() else drawFore(); drawUpper() end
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
        if not (shape and shape.hidden) then drawPart(kit, p) end
    end
end

local function rotate(x, y, deg)
    local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    return x * c - y * s, x * s + y * c
end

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

function R.draw(kit, pose)
    kit = poseKit(kit, pose)
    local h = pose.helmet
    local bodyAngle = pose.body and pose.body.angle or 0
    local bandSide = not pose.hideArmband and (pose.bandSide or kit.arm.bandSide)
    local arms = {}
    for _, side in ipairs({ "left", "right" }) do
        local p = pose[side]
        if p then
            local sx, sy = rotate(kit.shoulders[side][1], kit.shoulders[side][2], bodyAngle)
            -- p.shoulder (sprite px) moves where the arm starts, e.g. lower under the
            -- torso when only the forearm should show
            arms[side] = {
                shoulder = p.shoulder or { h[1] + sx, h[2] + sy }, elbow = p.elbow, mid = p.mid, hand = p.hand,
                grip = p.grip, handAngle = p.handAngle, tone = p.tone, radii = p.radii, foreFrom = p.foreFrom,
                foreR = p.foreR, crease = p.crease, sleeve = p.sleeve, foreTop = p.foreTop,
                upperTone = p.upperTone, oneShape = p.oneShape, upperTop = p.upperTop, sleeveShape = p.sleeveShape,
                edge = pose.armEdge, band = kit.colors.armband and side == bandSide, side = side, prone = pose.legs ~= nil,
            }
        end
    end
    local function props(layer)
        if not (pose.props and soldierProps) then return end
        for _, p in ipairs(pose.props) do
            -- p.kit: only for that kit (e.g. the allied handset vs the German radio)
            -- (a kit's family counts too: the commando carries the US handset)
            local family = soldierPoses and soldierPoses.FAMILY and soldierPoses.FAMILY[kit.name]
            if (p.layer or "mid") == layer and (not p.kit or p.kit == kit.name or p.kit == family) then
                -- A held prop uses the hand's position and angle as its origin.
                local arm = p.hand and arms[p.hand]
                if arm then
                    lg.push()
                    lg.translate(arm.hand[1], arm.hand[2])
                    lg.rotate(math.rad(handDegrees(arm)))
                    soldierProps.draw(kit, p)
                    lg.pop()
                elseif not p.hand then
                    soldierProps.draw(kit, p)
                end
            end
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
function R.bakePixels(kit, pose)
    local w, h = R.SIZE, R.SIZE
    if pose.size then w, h = pose.size[1], pose.size[2] end
    -- The game's tight crops can cut through raised arms, knees and fingertips
    -- (up to 7 pixels past the frame; tests/engineTest edges checks them all).
    -- The game anchors frames at their centre, so pad equally on both sides.
    if not pose.dead then w, h = w + 16, h + 16 end
    -- multisampled so shape edges blend like the game's soft-edged art
    -- (falls back to a plain canvas where MSAA isn't available)
    local ok, canvas = pcall(lg.newCanvas, w, h, { msaa = 8 })
    if not ok then canvas = lg.newCanvas(w, h) end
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
    if pose.dead and piece(kit, "dead") then
        -- a painted body on the ground (script_paint.lua), centred
        ok2, err = pcall(drawPiece, piece(kit, "dead"), 0, 0)
    elseif pose.dead and soldierDead then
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
    return lg.newImage(R.bakePixels(kit, pose))
end

-- The rig's single pieces, for the parts-sheet maker (tools/soldierViewer/template.lua),
-- which draws each one on its own as the picture to paint over.
R.pieces = { head = drawHead, helmet = helmet, torso = drawTorso, back = drawBack,
    poseKit = poseKit, gearMirrored = gearMirrored, arm = drawArm, hand = drawHand, list = drawList, leg = drawLeg }

return soldierRig
