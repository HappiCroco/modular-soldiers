-- =========================================================
-- MODULAR SOLDIERS: DEAD BODY
-- The game's "dead" frame isn't top-down like every other state: it's the
-- soldier seen from the front as he's thrown, bare-headed, face in profile
-- with the mouth open, one fist down to his right, the other arm flung out
-- with the hand open, the right knee buckling (94x116; the officer's 94x123).
-- Our own version, drawn from flat outlined shapes, dressed from the kit.
-- Every outline was traced off a per-pixel colour map of allied_dead
-- (scratch tool pmap: each pixel as the letter of its nearest palette
-- colour; reference only), so the parts sit where the game's do:
--   kit.dead = { hair, belt = "pouches" | "ammo", straps, boots = "gaiters" |
--                "tall", coat, cap, beret, bareForearms, tear }
-- Points are in the US frame's pixels (0..94, 0..116); the canvas centre
-- sits on that frame's centre, so taller frames just get more room on top.
-- =========================================================
soldierDead = soldierDead or {}
local D = soldierDead
local lg = love.graphics

local function hex(s)
    return tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255
end
-- a hex colour moved toward black (t < 0) or white (t > 0)
local function shade(s, t)
    local r, g, b = hex(s)
    local to = t < 0 and 0 or 1
    t = math.abs(t)
    return string.format("%02x%02x%02x", math.floor((r + (to - r) * t) * 255 + 0.5),
        math.floor((g + (to - g) * t) * 255 + 0.5), math.floor((b + (to - b) * t) * 255 + 0.5))
end
local function chaikin(pts, n)
    for _ = 1, n or 0 do
        local out = {}
        local m = #pts / 2
        for i = 1, m do
            local x1, y1 = pts[2 * i - 1], pts[2 * i]
            local j = i % m + 1
            local x2, y2 = pts[2 * j - 1], pts[2 * j]
            out[#out + 1] = x1 * 0.75 + x2 * 0.25; out[#out + 1] = y1 * 0.75 + y2 * 0.25
            out[#out + 1] = x1 * 0.25 + x2 * 0.75; out[#out + 1] = y1 * 0.25 + y2 * 0.75
        end
        pts = out
    end
    return pts
end
local function fillPoly(pts)
    local ok, tris = pcall(love.math.triangulate, pts)
    if ok then for _, t in ipairs(tris) do lg.polygon("fill", t) end else lg.polygon("fill", pts) end
end

-- Shapes follow the game's outline (tools/maskdiff, also its "dark" mode for
-- the lines between parts): the points are on the OUTSIDE of each part's dark
-- edge, as the game's silhouette runs, and the edge is drawn inward, so the
-- shape covers exactly the traced area
local EW = 1.8 -- the edge's visible width, px
local edge = "333333"

-- an outlined part as a mesh (complex shapes are meshes): the
-- polygon triangulated, each vertex coloured, so the cloth's light runs
-- smoothly over it. o.grad = { ax, ay, bx, by, fill2 }: `fill` at a, `fill2`
-- at b (the game's cloth here is lit from below: dark at the shoulders,
-- lighter toward the cuffs and hem). The edge is stroked inside the shape.
-- a polygon pushed outward by d px (each vertex along its corner's bisector)
local function grow(pts, d)
    local n = #pts / 2
    local area = 0
    for i = 1, n do
        local j = i % n + 1
        area = area + pts[2 * i - 1] * pts[2 * j] - pts[2 * j - 1] * pts[2 * i]
    end
    local s = area > 0 and 1 or -1 -- winding: which side is out
    local out = {}
    for i = 1, n do
        local p = (i - 2) % n + 1
        local q = i % n + 1
        local x, y = pts[2 * i - 1], pts[2 * i]
        local ax, ay = x - pts[2 * p - 1], y - pts[2 * p]
        local bx, by = pts[2 * q - 1] - x, pts[2 * q] - y
        local la = math.max(1e-6, math.sqrt(ax * ax + ay * ay))
        local lb = math.max(1e-6, math.sqrt(bx * bx + by * by))
        -- outward normals of the two edges
        local n1x, n1y = ay / la * s, -ax / la * s
        local n2x, n2y = by / lb * s, -bx / lb * s
        local mx, my = n1x + n2x, n1y + n2y
        local ml = math.sqrt(mx * mx + my * my)
        if ml < 1e-6 then mx, my, ml = n1x, n1y, 1 end
        mx, my = mx / ml, my / ml
        local k = math.min(2.5, 1 / math.max(0.4, mx * n1x + my * n1y)) -- miter, capped
        out[2 * i - 1], out[2 * i] = x + mx * d * k, y + my * d * k
    end
    return out
end

-- (the traced points sit on the inside of the game's dark edge; the edge,
-- now drawn inward, needs that much more room: every part grows by GROW)
local GROW = 1.3

local function shape(pts, fill, o)
    o = o or {}
    pts = chaikin(grow(pts, o.grow or GROW), o.smooth)
    local r1, g1, b1 = hex(fill)
    local g = o.grad
    local r2, g2, b2, dx, dy, len2
    if g then
        r2, g2, b2 = hex(g[5])
        dx, dy = g[3] - g[1], g[4] - g[2]
        len2 = math.max(0.001, dx * dx + dy * dy)
    end
    local function vert(x, y)
        if not g then return { x, y, 0, 0, r1, g1, b1, 1 } end
        local t = math.max(0, math.min(1, ((x - g[1]) * dx + (y - g[2]) * dy) / len2))
        return { x, y, 0, 0, r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t, 1 }
    end
    local ok, tris = pcall(love.math.triangulate, pts)
    if not ok then tris = { pts } end
    local verts = {}
    for _, t in ipairs(tris) do
        -- (long thin triangles shade badly: split each through its centre)
        local cx, cy = (t[1] + t[3] + t[5]) / 3, (t[2] + t[4] + t[6]) / 3
        for i = 0, 2 do
            local j = (i + 1) % 3
            verts[#verts + 1] = vert(t[2 * i + 1], t[2 * i + 2])
            verts[#verts + 1] = vert(t[2 * j + 1], t[2 * j + 2])
            verts[#verts + 1] = vert(cx, cy)
        end
    end
    lg.setColor(1, 1, 1, 1)
    lg.draw(lg.newMesh(verts, "triangles", "stream"))
    if not o.noEdge then
        lg.stencil(function() fillPoly(pts) end, "replace", 1)
        lg.setStencilTest("greater", 0)
        lg.setColor(hex(o.edge or edge))
        lg.setLineJoin("miter")
        lg.setLineWidth((o.ew or EW) * 2)
        lg.polygon("line", pts)
        lg.setLineWidth(1)
        lg.setStencilTest()
    end
    return pts
end

local function line(pts, hexc, w)
    lg.setColor(hex(hexc))
    lg.setLineWidth(w)
    lg.setLineJoin("bevel")
    lg.line(pts)
    lg.setLineWidth(1)
end

-- Flat insets keep the small cloth folds and metal fittings readable at half size.
local function panel(pts, fill)
    lg.setColor(hex(fill))
    fillPoly(pts)
end

-- the kit's camouflage (SS) spotted over a shape already drawn, masked to it
local function camo(kit, pts, x0, y0, x1, y1, trousers)
    local C = kit.camo
    if not C or (C.trousersOnly and not trousers) then return end
    lg.stencil(function() fillPoly(pts) end, "replace", 1)
    lg.setStencilTest("greater", 0)
    local seed = C.seed or 1
    local density = (kit.dead and kit.dead.camoDensity) or C.density or 0.05
    local function rnd()
        seed = (seed * 1103515245 + 12345) % 2147483648
        return seed / 2147483648
    end
    for _, sp in ipairs(C.spots or {}) do
        local n = math.floor((x1 - x0) * (y1 - y0) * density * (sp[2] or 5) / 10)
        lg.setColor(hex(kit.colors[sp[1]] or sp[1]))
        for _ = 1, n do
            local x, y = x0 + rnd() * (x1 - x0), y0 + rnd() * (y1 - y0)
            -- (dead.camoScale: the front view's blotches are bigger, ss_dead)
            local r = ((sp[3] or 1) + rnd() * ((sp[4] or 2) - (sp[3] or 1))) * (kit.dead and kit.dead.camoScale or 1)
            lg.rectangle("fill", x - r, y - r * 0.8, 2 * r, 1.6 * r, r * 0.5, r * 0.5)
        end
    end
    lg.setStencilTest()
end

-- ---------------------------------------------------------------------------
-- the pieces, back to front
-- ---------------------------------------------------------------------------
local function feet(kit, K)
    local c = kit.colors
    local boot = K.boot or c.boot or "484331" -- (K.boot: the dead frame's own, e.g. the sarge's grey)
    if K.socks then
        -- Frenchy socks are white above low dark shoes.
        shape({ 32.8, 88.8, 44.2, 89.1, 41.7, 100.2, 37.8, 106.4, 28.9, 104.6, 31.9, 97 },
            c.gaiter, { grow = 0, ew = 1.55, grad = { 40, 92, 34, 102, "f4f0db" } })
        shape({ 56.4, 90, 65.2, 92.5, 63.7, 97.3, 58, 102.8, 54, 106.3, 46, 104.4, 49.7, 99.4 },
            c.gaiter, { grow = 0, ew = 1.55, grad = { 60, 93, 52, 104, "f4f0db" } })
        shape({ 30.5, 102, 38.8, 102, 43.2, 106, 43.5, 113.6, 31.1, 114.4, 24, 112.1, 25.8, 106.8 },
            boot, { grow = 0, ew = 1.45, grad = { 31, 105, 38, 110, c.bootLight } })
        shape({ 48, 102, 55.6, 102, 59.8, 106.3, 65.2, 107, 68.3, 111, 66.9, 115.9, 62.6, 116,
            57.6, 113, 52.7, 108.7, 45.5, 107.1 }, boot,
            { grow = 0, ew = 1.45, grad = { 51, 104, 62, 111, c.bootLight } })
        return
    elseif K.civilian then
        -- (volks_dead: low leather shoes under long trouser cuffs.)
        shape({ 30, 102, 41, 102, 44, 106, 44, 113.5, 40, 115, 26, 114.3, 23, 112, 24.3, 109, 28, 106 },
            boot, { grow = 0, grad = { 26, 108, 40, 111, c.bootLight } })
        shape({ 46, 101, 55, 101, 62, 105, 67, 108, 69, 112, 67.5, 116, 63, 116, 57, 113.2, 53, 109.7,
            49, 109.2, 44, 107.5, 43.5, 105 }, boot, { grow = 0, grad = { 65, 112, 47, 104, c.bootLight } })
        return
    elseif K.belt == "fj" or K.belt == "frie" then
        -- (fj_dead / frie_dead: the straight boot has a single broad toe,
        -- while the bent leg's boot turns outward and shows its instep.)
        shape({ 33, 89.5, 45, 91, 43.7, 99.2, 42.8, 104.1, 44.7, 108.5, 44, 113.4,
            32.2, 114.1, 27, 113.6, 23, 111.2, 24.4, 107.6, 28.4, 103.4, 31.8, 98.4 },
            boot, { grow = 0, ew = 1.4, smooth = 1, grad = { 38, 98, 26, 112, c.bootLight } })
        shape({ 55.5, 90.6, 66, 91.9, 63.5, 96.5, 58.5, 100.8, 56.9, 103, 61.2, 105,
            65.9, 106.6, 69, 110, 67.8, 114.4, 64.2, 116, 60.5, 114.2, 56.2, 110.3,
            50.9, 107.8, 47, 106.9, 44.8, 104, 48.3, 100.1, 52.3, 96.2 },
            boot, { grow = 0, ew = 1.4, smooth = 1, grad = { 52, 99, 67, 112, c.bootLight } })
        line({ 28.6, 104.9, 34.7, 103.2, 41.9, 104 }, shade(boot, -0.43), 1.3)
        return
    elseif K.boots == "tall" then
        -- jackboots (traced off the silhouettes of axis / ss / officer /
        -- sarge_dead, which share them, rows 92-116): the left one a narrow
        -- shaft (x 31-39) swelling into a big round toe out to x 22; the
        -- right one bent like a "<", its shaft running down-left from the
        -- knee to the heel at x 42, the foot back down-right to a fat oval
        -- toe at x 53-67. Light on the shafts (axis_dead #716e59), near
        -- black at the toe tips (#070706).
        -- (2026-11-21: the first, slim jackboots read small next to them.)
        local hi = shade(boot, -0.88)
        shape({ 31, 92, 40, 92, 40, 100.5, 42, 102.5, 43.8, 105, 44, 112, 42, 113,
            29, 113.2, 25, 112.4, 22.6, 110.5, 22, 108, 22.8, 105.8, 24.5, 104.4,
            27, 102.6, 29, 100.6, 30.4, 98.5, 30.8, 95 },
            boot, { grow = 0, smooth = 1, grad = { 37, 97, 24, 110, hi } })
        line({ 27.5, 106.5, 34, 104.6, 41.5, 104.6 }, shade(boot, -0.43), 1.2)
        shape({ 54, 92, 66, 92, 65.5, 95, 62.5, 96.5, 60.5, 97.5, 58.5, 98.5, 57, 100,
            55.8, 101.5, 55.5, 102.5, 56.5, 103.5, 59.5, 104.2, 64, 105, 66, 106.2,
            67.5, 108, 68, 111, 67.5, 113.5, 66.5, 115, 64, 116, 61, 116, 59, 115,
            57, 114, 55.5, 113, 53.5, 111.5, 52.5, 109.5, 50.5, 108.4, 46, 107.6,
            44, 106.8, 42.5, 105, 42, 103, 42.2, 101.5, 43.5, 100, 45, 98.5, 48, 97,
            50.5, 95.8, 52, 95 }, boot,
            { grow = 0, smooth = 1, grad = { 55, 97, 64, 113, hi } })
    else
        -- the gaiter runs down the shin into the light foot; the boot's dark
        -- leather shows past it (left: the heel block, right: heel and toe)
        local g = c.gaiter or "a7a592"
        local gd = shade(g, -0.2)
        shape({ 35.5, 104, 40, 104, 42, 105, 42.5, 111.5, 29.5, 111.5, 33, 108, 34.5, 106 }, boot)
        shape({ 32.5, 95, 39, 95, 39, 100.5, 36, 102, 33, 103.5, 31, 105, 32.5, 107, 31.5, 110.5, 26, 110.5, 23, 108.5,
            24, 106, 27, 104, 30, 101, 32, 98 }, g, { grad = { 37, 101, 27, 108, gd } })
        shape({ 44, 101, 47.5, 101, 48, 104.5, 44.5, 105.5, 43.5, 103.5 }, boot)
        shape({ 59, 105.5, 64, 106, 67.5, 108, 67.5, 113, 64, 114.5, 61, 113.5, 59.5, 110.5 }, boot)
        shape({ 54, 94.5, 58, 95, 57.5, 98, 55.5, 100, 54, 102, 56, 104, 59, 106, 59, 108.5, 57, 110.5, 54, 110,
            51, 107, 49.5, 103, 49.5, 100.5, 47, 99.5, 50, 97 }, g, { grad = { 55, 97, 53, 108, gd } })
        if K.fieldCap then
            -- (jager_dead: dark straps across the green gaiters.)
            line({ 33, 96, 38, 96.6 }, edge, 1.25)
            line({ 31.8, 99.1, 37, 99.7 }, edge, 1.25)
            line({ 51.1, 96.2, 56.7, 98.3 }, edge, 1.25)
            line({ 49.7, 98.6, 54.7, 100.8 }, edge, 1.25)
        end
    end
end

local function legs(kit, K)
    local c = kit.colors
    -- (K.trousers: the dead frame's own trouser colour, when it differs from
    -- the top-down one, e.g. the officer's grey-green under his coat)
    local t = K.trousers or c.trousers or c.uniform
    local td = shade(t, -0.15)
    if K.belt == "french" or K.belt == "para" or K.belt == "crew" then
        -- One continuous waist and two trouser legs, with the right knee
        -- turning outward. The sock or boot below sits behind the hem.
        local trousers = shape({ 32, 61.7, 59, 61.9, 63.1, 67.3, 67, 74.2, 70.6, 79.7,
            69.6, 86.4, 64.5, 93.8, 57.2, 94.4, 54.4, 91.2, 56.2, 87.7, 58, 83.6,
            53.1, 78.7, 46.1, 76.7, 45.2, 83.4, 44.6, 94.7, 38.2, 95.2, 30.1, 93.1,
            31.9, 82, 32.8, 72.4 }, t,
            { grow = 0, ew = 1.55, smooth = 1, grad = { 36, 72, 66, 89, td } })
        if K.belt == "crew" then
            camo(kit, grow(trousers, -1.5), 30, 62, 71, 96, true)
        elseif K.belt == "para" then
            shape({ 32, 86.4, 44.4, 87, 44.1, 94.8, 32.2, 95 }, c.gaiter,
                { grow = 0, ew = 1.15, grad = { 34, 87, 42, 93, "ab9c78" } })
            shape({ 56.2, 85.8, 67.7, 83.3, 67.5, 88, 62.5, 94.4, 55.8, 92.8 }, c.gaiter,
                { grow = 0, ew = 1.15, grad = { 66, 86, 57, 91, "a79a77" } })
        end
        line({ 41.8, 73.4, 46, 76.3, 50, 77.9 }, edge, 1.35)
        line({ 34.7, 69.8, 38.5, 67.2 }, shade(t, -0.38), 1.05)
        return
    end
    if K.civilian then
        -- (volks_dead, rows 65-106: straight left cuff and a turned right cuff.)
        shape({ 35, 62, 63, 63, 65.5, 77, 68.8, 84, 70, 89, 66, 94.2, 64.4, 100.2, 64.3, 104.8,
            56, 105, 48.8, 102, 50, 97.2, 55.4, 91.8, 56, 87.5, 52.2, 81, 48, 77, 45.6, 88, 45, 97.5,
            42.2, 103.5, 28, 103, 29.8, 97.5, 31, 82.5 }, t,
            { grow = 0, grad = { 40, 70, 43, 105, shade(t, 0.03) } })
        line({ 46.5, 69, 47.2, 73, 48, 77.8 }, td, 1.8)
        return
    end
    if K.belt == "fj" or K.belt == "frie" then
        -- (fj_dead / frie_dead: one trouser shape from the waist, with a
        -- low crotch fold and the outside of the bent knee rounded over.)
        shape({ 32, 62, 61, 62, 63.1, 68.5, 66.9, 74.5, 70, 82.2, 68.7, 88.8,
            64.4, 96.2, 59, 98, 54.2, 95.9, 53.9, 91, 57.1, 85.7, 52.9, 81.1,
            46.6, 78.3, 45.8, 83, 45, 92.4, 43.8, 97.6, 32.4, 97.8, 30.6, 93.8,
            32, 82.3, 31.6, 72.5 }, t,
            { grow = 0, ew = 1.5, smooth = 1, grad = { 37, 75, 63, 96, td } })
        line({ 42.7, 75.7, 46.4, 78.1, 51.1, 81.5 }, edge, 1.45)
        if K.belt == "frie" then
            for _, wrap in ipairs({ { 32.3, 84.3, 44.6, 85.2 }, { 32.1, 88, 44, 89.1 },
                { 56.7, 84.6, 68.4, 81.6 }, { 56.3, 88.2, 67.7, 85.1 } }) do
                line(wrap, edge, 2.7)
                line(wrap, c.trouserStrap, 1.2)
            end
        end
        return
    end
    -- (traced: the left leg straight down; the right one leaves the crotch on
    -- a slant, its knee out to the right; a tall gap between them)
    -- (the US pouch row hides the hips down to row 70; the Germans' trousers
    -- come up to their belt, so the seat starts higher: a hip block)
    local top = K.belt == "pouches" and 59 or 62
    local camoTrousers = not (K.smock or K.camoCoat)
    if top < 69 then
        local H = shape({ 31, top, 61, top, 63, 74, 32.5, 74 }, t, { grad = { 46, top, 46, 74, td } })
        if camoTrousers then camo(kit, H, 29, top - 2, 66, 76, true) end
    end
    local L = shape({ 32.5, 69.5, 46.5, 69.5, 42.5, 76.5, 44.5, 80, 44.5, 93.5, 31.5, 93.5 }, t,
        { grad = { 38, 72, 38, 93, td } })
    if camoTrousers then camo(kit, L, 30, 68, 47, 95, true) end
    local R = shape({ 40, 69.5, 60, 69.5, 64, 74, 66.5, 78, 69, 82, 69, 88, 66, 91, 65.5, 94.5, 55, 94.5, 54.5, 88,
        56.5, 84.5, 52, 80.5, 46, 78, 42, 76.5 }, t, { grad = { 55, 72, 63, 92, td } })
    if camoTrousers then camo(kit, R, 39, 68, 70, 95, true) end
    if top < 69 then
        -- the hip block's lower edge would cut the legs: paint over its seam
        lg.setColor(hex(t))
        lg.rectangle("fill", 34, 70, 9, 3)
        lg.rectangle("fill", 49, 70, 13, 3)
    end
    -- the crease where the right thigh crosses in front of the left
    line({ 42, 76.5, 46, 78, 51, 80.5 }, edge, 1.6)
    if K.tear then
        -- (the sarge's torn knee: skin through a ragged hole)
        shape({ 60, 81, 62.5, 79.5, 64.5, 81.5, 63.5, 84, 65, 85.5, 61.5, 87, 60.5, 84.5 }, c.skin or "fcc898", { ew = 1 })
    end
end

local function coat(kit, K)
    -- the officer's greatcoat skirt over the thighs: it opens from the belt,
    -- flaring out to knee length (8x crop of officer_dead)
    local c = kit.colors
    local col = c.uniform
    if K.civilian then
        -- (volks_dead: long coat flapping at both sides, the trousers visible
        -- below the open front and a welt in the left skirt.)
        shape({ 32, 45, 42, 48, 43, 59, 39.2, 69, 38, 85.4, 34.5, 91.2,
            21, 89.9, 17.7, 87.5, 17.3, 84.2, 20.7, 80.2, 24.5, 66 }, col,
            { grow = 0, grad = { 31, 54, 26, 84, c.uniformLight } })
        shape({ 53, 48, 60, 45, 65.1, 58, 66.5, 68, 71, 75, 76.5, 81.5,
            77, 84.5, 70.5, 91, 65.8, 85, 62.4, 78, 57.5, 67.5 }, col,
            { grow = 0, grad = { 60, 54, 70, 84, c.uniformLight } })
        line({ 18.9, 83.1, 30.4, 83.1, 36.1, 82.4 }, c.uniformShade, 1.3)
        line({ 27.4, 72.9, 32.3, 66.4 }, edge, 1.8)
        line({ 68.5, 84.5, 73.8, 82.6 }, c.uniformShade, 1.2)
        return
    end
    if K.gorget then
        -- (feld_dead, rows 57-88: close coat tails with a diagonal overlap,
        -- two studs near the hem and a short strap beneath the left pouch.)
        shape({ 32, 57, 46, 59, 50, 72, 52, 86.5, 38, 87, 28, 86, 29, 76, 30, 66 }, col,
            { grow = 0, ew = 1.2, grad = { 43, 65, 32, 85, c.uniformLight } })
        shape({ 45, 58, 59, 56, 63, 67, 67, 74, 74, 83.5, 73.5, 86,
            64, 87.5, 52, 87, 49, 82, 46.5, 71 }, col,
            { grow = 0, ew = 1.15, grad = { 49, 64, 70, 85, c.uniformLight } })
        line({ 62.5, 83, 64.6, 82.5 }, c.tin, 1.35)
        line({ 68, 81.7, 69.8, 81 }, c.tin, 1.25)
        shape({ 37, 60, 41.5, 63, 37, 72, 34.5, 73, 32.5, 70.6 }, c.belt,
            { grow = 0, ew = 0.95, grad = { 37, 63, 36, 71, c.bagLight } })
        return
    end
    if K.belt == "fj" then
        -- (fj_dead: the smock flares over the hips and the dark knees show below.)
        local left = shape({ 31, 63, 46, 63, 48.5, 69, 48, 78.8, 46.7, 85.2,
            40.1, 84.1, 33, 81.9, 27.4, 78.8, 27.9, 70.9 }, col,
            { grow = 0, ew = 1.4, smooth = 1, grad = { 43, 64, 33, 81, c.uniformLight } })
        local right = shape({ 46, 63, 60.6, 62.5, 65.6, 67, 69.5, 73.8, 70.7, 78, 65, 78.5,
            59.4, 80.7, 55.3, 84.7, 51.8, 83, 48.5, 78.2, 47, 71 }, col,
            { grow = 0, ew = 1.4, smooth = 1, grad = { 50, 64, 65, 79, c.uniformLight } })
        camo(kit, grow(left, -1.2), 27, 63, 48, 85)
        camo(kit, grow(right, -1.2), 46, 62, 73, 85)
        return
    end
    if K.smock then
        -- (luft_dead, rows 63-86: two short camouflaged skirts with olive
        -- hems and a pale stud on each; the blue trousers show below.)
        local left = shape({ 30, 63, 39, 63, 51, 71, 50, 83.5, 45, 85.5,
            25.5, 82.5, 26.5, 76, 28, 69 }, col, { grow = 0, ew = 1.3 })
        local right = shape({ 53, 66.5, 60.5, 62, 65, 70.5, 71, 77, 74.5, 84, 74.5, 87,
            60.5, 87, 50.7, 85.5, 51.2, 77 }, col, { grow = 0, ew = 1.3 })
        camo(kit, grow(left, -1.25), 25, 63, 51, 85)
        camo(kit, grow(right, -1.25), 50, 62, 75, 87)
        line({ 32.5, 64.9, 41, 70, 51.3, 75.5, 54.5, 69.5, 59, 64 }, "211911", 2.1)
        shape({ 27, 75.5, 40, 78.5, 50.2, 79.8, 49.8, 84.2, 45.5, 85, 26, 82.5 }, c.smockHem,
            { grow = 0, ew = 1.05 })
        shape({ 51, 80, 62, 80.5, 72, 79.6, 74.8, 85, 74.5, 86.4, 51, 86 }, c.smockHem,
            { grow = 0, ew = 1.05 })
        line({ 29.3, 78.1, 30.5, 78.3 }, "9e9d85", 1.6)
        line({ 44.5, 81.9, 46, 82.2 }, "9e9d85", 1.6)
        line({ 54.5, 83.3, 56, 83.4 }, "9e9d85", 1.6)
        line({ 69.5, 82.4, 71, 82.3 }, "9e9d85", 1.6)
        return
    end
    -- (traced, in the US frame's rows: two flaps from the belt to ~row 87,
    -- the left one hanging straight, the right one swung out to x 79, the
    -- trousers showing in the slit between them)
    -- (officer_dead, rows 78-93: the grey-green coat gets much lighter
    -- toward the hem, with short folds just under the belt.)
    local hem = K.belt == "vg" and c.sleeveShade or col
    local hi = K.belt == "vg" and c.sleeveLight or shade(c.uniformLight or col, 0.19)
    local left = shape({ 31, 62, 46.5, 62, 44.5, 86.5, 31, 86.4, 23, 85.4, 24, 82, 28, 72 }, hem,
        { grad = { 38, 64, 30, 86, hi } })
    local right = shape({ 50.5, 62, 64, 63, 68, 71, 72, 78, 76, 82.5, 79, 84.5, 76, 87, 68, 87.5, 56, 86.5, 53, 80 }, hem,
        { grad = { 56, 64, 72, 85, hi } })
    if K.camoCoat then
        camo(kit, grow(left, -1.35), 24, 61, 48, 87)
        camo(kit, grow(right, -1.35), 51, 62, 79, 88)
    end
    line({ 34.3, 67, 36, 70.5 }, edge, 1.6)
    line({ 59, 65.5, 62, 69.5 }, edge, 1.6)
end

local function armLeft(kit, K)
    -- his right arm (screen left): down and out from the shoulder, the cuff
    -- low at the left, the fist past it
    local c = kit.colors
    local s = c.uniform
    local light = c.uniformLight or s
    local skin = c.skin or "fcc898"
    if K.bareForearms then
        shape({ 26, 37, 31, 41.5, 26, 43.5, 22, 46, 18, 46.5, 15, 44.5, 13.5, 42, 15, 39.5, 19, 36.5 }, skin)
        local sl = shape({ 24, 31, 30, 29.5, 33, 32, 34, 38, 33.5, 41, 29, 42, 25, 39, 22, 34.5 }, s,
            { grad = { 32, 31, 25, 40, light } })
        camo(kit, sl, 20, 28, 35, 43)
        line({ 23, 36, 30, 41.5 }, shade(s, -0.35), 1.6) -- the rolled cuff's fold
    elseif K.smock or K.belt == "vg" then
        -- (luft_dead: the brown shoulder falls over the blue sleeve;
        -- a dark diagonal seam follows the upper edge of the elbow.)
        local sleeve = shape({ 24, 31, 30, 29.5, 33, 32, 34, 38, 33.5, 41, 26, 43, 23, 45.5, 19, 46.5, 16, 44.5, 14, 42,
            15, 40, 18, 37, 21, 34 }, c.sleeve, { grad = { 21, 37, 19, 43, c.sleeveLight } })
        if K.camoCoat then camo(kit, grow(sleeve, -1.3), 13, 33, 35, 48) end
        local upper = K.belt == "vg" and { 17, 36, 23, 34, 29, 30, 34, 31, 35, 36, 31, 40, 26, 44, 22, 38 }
            or { 24, 30, 30, 29.5, 34, 34.5, 33, 41.5, 27.5, 43, 25, 40.5, 21, 35 }
        local shoulder = shape(upper, s, { grow = 0, ew = 1.2 })
        camo(kit, grow(shoulder, -1.05), 21, 29, 34, 43)
        line({ 17.5, 40, 20.5, 42, 21.7, 44.6 }, "252e31", 1.35)
    else
        local sl = shape({ 24, 31, 30, 29.5, 33, 32, 34, 38, 33.5, 41, 26, 43, 23, 45.5, 19, 46.5, 16, 44.5, 14, 42,
            15, 40, 18, 37, 21, 34 }, s, { grad = { 32, 32, 18, 43, light } })
        camo(kit, sl, 12, 28, 35, 48)
    end
    -- (8x crops of allied_dead / axis_dead: a fold from the elbow down to the cuff)
    if not K.bareForearms and not K.smock then
        line({ 19.5, 38, 22.5, 40, 24, 43.5 }, shade(s, -0.35), 1.35)
        line({ 15.5, 42, 19.5, 45 }, c.uniformShade or edge, 1.25)
    end
    if K.belt == "frie" then
        -- (frie_dead: steel-grey band around the lowered sleeve.)
        panel({ 18.8, 36.7, 21.1, 34.7, 27.2, 40.1, 25.3, 42.8, 23.5, 43 }, edge)
        panel({ 20.2, 36.9, 21.3, 35.9, 26, 40.3, 24.6, 41.6 }, "8f9492")
        line({ 21.3, 37.4, 24.8, 40.5 }, "bdc1bc", 0.8)
    end
    if K.bandSide == "left" then
        panel({ 21.5, 34.6, 23.8, 32.4, 29.4, 37.2, 28.7, 40.6, 26.6, 41.1 }, c.armbandShade)
        if K.tricolor then
            panel({ 22.8, 34.6, 24.1, 33.7, 25.5, 34.9, 24.3, 36 }, kit.arm.bandStripes[1])
            panel({ 24.3, 36, 25.5, 34.9, 27, 36.2, 25.8, 37.3 }, kit.arm.bandStripes[2])
            panel({ 25.8, 37.3, 27, 36.2, 28.1, 37.4, 27.5, 39 }, kit.arm.bandStripes[3])
        else
            panel({ 22.7, 34.7, 24, 33.5, 28.2, 37.4, 27.6, 39.9 }, c.armband)
        end
    end
    -- the fist (traced): a rounded block, the knuckle crease and thumb lines
    shape({ 4, 46, 7, 44.5, 11, 44, 15, 45, 16.5, 47, 15.5, 49, 12, 50.5, 11, 51.5, 11, 54, 6, 54.5, 2.5, 52, 1, 50,
        1.5, 47.5 }, skin)
    line({ 11, 49.5, 13.5, 49 }, c.skinShade or "c08860", 1)
    line({ 4.5, 47, 9, 46.5 }, c.skinShade or "c08860", 1)
end

local function armRight(kit, K)
    -- his left arm (screen right): flung out level, the hand open
    local c = kit.colors
    local s = c.uniform
    local light = c.uniformLight or s
    local skin = c.skin or "fcc898"
    if K.bareForearms then
        shape({ 67, 34, 72, 34, 77, 34.5, 78, 36, 77.5, 41, 73, 42, 68, 40.5 }, skin)
        local sl = shape({ 60, 33, 66, 34, 69.5, 34.5, 69.5, 40.5, 62, 40, 60, 37 }, s, { grad = { 61, 35, 69, 38, light } })
        camo(kit, sl, 58, 31, 71, 42)
        line({ 69.5, 34.5, 69.5, 40.5 }, shade(s, -0.35), 1.6)
    elseif K.smock or K.belt == "vg" then
        local sleeve = shape({ 60, 34, 66, 35.3, 72, 35.5, 77, 36, 78, 37, 77.5, 41, 73, 42, 68, 40.5, 62, 40, 60, 37 },
            c.sleeve, { grad = { 62, 36, 75, 39, c.sleeveLight } })
        if K.camoCoat then camo(kit, grow(sleeve, -1.3), 58, 32, 79, 43) end
        local upper = K.belt == "vg" and { 57, 28, 61.5, 29, 68, 30, 66, 34.5, 66, 40, 63, 42, 59, 39, 57, 35 }
            or { 57, 28, 60.5, 29, 63.5, 33, 64, 36, 62.5, 39, 58, 38 }
        local shoulder = shape(upper, s, { grow = 0, ew = 1.1 })
        camo(kit, grow(shoulder, -1.05), 56, 27, 64, 39)
    else
        local sl = shape({ 60, 34, 66, 35.3, 72, 35.5, 77, 36, 78, 37, 77.5, 41, 73, 42, 68, 40.5, 62, 40, 60, 37 }, s,
            { grad = { 62, 35, 75, 38, light } })
        camo(kit, sl, 58, 31, 80, 43)
    end
    if K.bandSide == "right" then
        -- (feld_proneAim: band on his left sleeve, the open-hand arm here.)
        panel({ 63.1, 34.4, 69.2, 35.1, 69.6, 40.9, 63.1, 40.25 }, c.armbandShade)
        panel({ 64.05, 35, 68.35, 35.55, 68.7, 40.25, 64.2, 39.8 }, c.armband)
    end
    -- the open hand: the wrist overlaps the cuff and widens into the palm,
    -- with open gaps between the two extended fingers and the curled one
    -- (every kit since 2026-11-21; the first traced hand read as a fork)
    shape({ 76.1, 36.5, 78.4, 35.5, 79.2, 31.3, 80.5, 29.1, 82.7, 29.2, 84.1, 31,
        84.5, 33.9, 91.4, 32.9, 93.5, 34, 93.2, 36.4, 87.8, 37.2, 87.7, 38,
        91.4, 38.3, 93.3, 39.9, 92.5, 41.8, 86.7, 41.1, 87.1, 42.5,
        89.3, 44.2, 90, 46, 87.9, 46.7, 85.7, 45.3, 83.9, 42.5, 80.9, 42,
        78.1, 41.1, 76.4, 40.3 }, skin,
        { grow = 0, ew = 0.95, grad = { 80.5, 36, 92, 42, shade(c.skinShade or "c08860", -0.35) } })
end

local function civilianTorso(kit)
    local c = kit.colors
    -- (volks_dead: shirt and tie under the open coat, small pouches over a
    -- plain trouser belt. The coat fronts frame the shirt.)
    shape({ 29.5, 29.4, 35.7, 26.2, 41.5, 25.7, 49.2, 26.2, 56, 28, 61, 32.5,
        59, 42.8, 62, 56, 58.2, 64.1, 34, 64, 29.5, 55, 31, 42.6 }, c.uniform,
        { grow = 0, grad = { 45, 30, 45, 59, c.uniformLight } })
    panel({ 38.1, 29.1, 44.2, 29.6, 49.9, 29.2, 53.4, 32.9, 50.1, 42.6,
        43.6, 46.6, 38.7, 40.3, 36.7, 33.5 }, edge)
    panel({ 40, 30.3, 44.5, 31.1, 49, 30.5, 50.8, 33.8, 48.1, 40.5, 44.6, 44, 40.8, 39.7, 38.9, 34.3 }, c.shirt)
    panel({ 43, 31.1, 46.7, 31.3, 46.2, 33.8, 47, 40.9, 45.3, 43.5, 44, 41.2, 44.3, 34.2 }, c.tie)
    line({ 35.8, 30.3, 39.4, 38.8, 44.5, 45.6 }, c.uniformShade, 1.5)
    line({ 55.8, 31.6, 50.8, 40.9, 48.5, 44 }, c.uniformShade, 1.5)
    shape({ 36, 59.3, 60, 59, 59.8, 64.4, 36, 64.8 }, c.coatBelt, { grow = 0, ew = 1.15 })
    shape({ 36.7, 46.3, 43.4, 46.3, 44, 63.5, 36.5, 63.9 }, c.satchel, { grow = 0, ew = 1.3 })
    line({ 37.8, 53.5, 42.4, 53.3 }, edge, 1.5)
    line({ 38.2, 48.2, 41.9, 48.2 }, c.satchelFlap, 1)
    shape({ 50.6, 44.2, 57, 43.4, 60, 50.7, 58.4, 55.4, 51.3, 56 }, "393835", { grow = 0, ew = 1.25 })
    line({ 55.8, 57.9, 58, 65, 59.8, 71.9 }, edge, 3.8)
    line({ 55.8, 57.9, 58, 65, 59.8, 71.9 }, "9b7c42", 1.6)
end

local function torso(kit, K)
    local c = kit.colors
    local s = c.uniform
    local light = c.uniformLight or s
    local dark = c.uniformShade or s
    local tb = K.belt == "pouches" and 57 or 64
    local T = shape({ 29, 29, 33, 27, 38, 26, 44, 26.5, 50, 26.5, 55, 27, 60, 29, 61, 33, 59.5, 40, 59.5, tb,
        32.5, tb, 31, 40, 29, 33 }, dark, { grad = { 45, 30, 46, 49, light } })
    camo(kit, (K.smock or K.camoCoat) and grow(T, -1.3) or T, 27, 25, 63, 63)

    -- (9x crop of allied_dead: each collar leaf ends at the throat; the
    -- placket bends toward screen right and the sleeve seams curl inward.)
    local fold = shade(dark, -0.32)
    panel({ 31.5, 33, 38, 34, 41, 39, 39.5, 45, 37.5, 49.5, 32, 49.5, 34, 40 }, fold)
    panel({ 57, 33, 60, 32, 59.5, 39, 59, 46, 61, 48.5, 56, 49, 54.5, 45, 54.5, 40 }, fold)
    if K.belt == "french" then
        -- Open blue jacket over a pale shirt and a diagonal satchel strap.
        shape({ 39, 27.7, 45, 28.7, 49.9, 28.3, 53.8, 37, 51.4, 47, 52.7, 62.7,
            42.9, 63.2, 44.1, 52.6, 43.6, 39.5 }, "d4ccad", { grow = 0, ew = 1 })
        line({ 36.1, 30.7, 38, 38.9, 46.8, 47, 52.6, 53.8 }, edge, 4)
        line({ 36.1, 30.7, 38, 38.9, 46.8, 47, 52.6, 53.8 }, c.strapLight, 1.5)
        line({ 54, 28.6, 51.5, 39.3, 51.3, 46.3 }, c.uniformLight, 2)
        line({ 35.9, 58.6, 40.4, 58.2 }, c.uniformLight, 1.2)
        return
    elseif K.belt == "para" then
        -- Airborne harness with the reserve strap running across the tunic.
        panel({ 38.5, 28.6, 43.3, 29.3, 48, 33.2, 52.6, 28.5, 56, 30.2,
            54.9, 37, 49.4, 38.5, 44, 37.5, 40.2, 35.9 }, edge)
        for _, strap in ipairs({ { 36.6, 29.7, 38.3, 36, 40.1, 46, 39, 54.7 },
            { 53.5, 29.5, 51.5, 38.6, 52.5, 46.7, 54.7, 54.2 } }) do
            line(strap, edge, 4.35)
            line(strap, "8f8264", 2.05)
        end
        line({ 40.4, 43.9, 46.9, 44.6, 51.9, 43.9 }, edge, 3.6)
        line({ 40.4, 43.9, 46.9, 44.6, 51.9, 43.9 }, "6f6244", 1.4)
        panel({ 45, 42.8, 48.3, 42.6, 48.5, 46, 45.1, 45.9 }, "9c9381")
        return
    elseif K.belt == "crew" then
        -- Dark wrap jacket with its diagonal front seam and two red collar tabs.
        panel({ 34.6, 29.6, 40.1, 27.9, 45.1, 32.6, 40.3, 35.5, 35.5, 33.8 }, edge)
        panel({ 36.2, 30.1, 39.9, 29.2, 43.6, 32.5, 40.3, 34 }, "9c352d")
        panel({ 48.1, 30.9, 53.6, 27.9, 58.1, 30.4, 55.1, 36, 49.6, 34.7 }, edge)
        panel({ 49.9, 31.2, 53.7, 29.3, 56.3, 30.8, 54.3, 34.4 }, "9c352d")
        line({ 54.7, 33.8, 48.9, 43.8, 40.5, 52.8 }, edge, 3.1)
        line({ 53.5, 35.3, 47.3, 45.1, 41, 50.9 }, c.uniformLight, 1.25)
        line({ 48.4, 39, 53.1, 38.2 }, "867858", 1.1)
        return
    elseif K.belt == "fj" or K.belt == "frie" then
        local left = { 32.7, 28.3, 35.1, 32.7, 37.2, 42.7, 36.3, 52.5 }
        local right = { 53, 27.2, 55.5, 30.2, 56.8, 40.9, 56.1, 52.5 }
        panel({ 38, 26, 43.8, 27.4, 46.6, 29.6, 49.9, 26.7, 53.1, 27.9,
            53, 33.4, 47.6, 35.7, 44.9, 34.8, 39.3, 32.9 }, edge)
        line({ 46.8, 31.5, 47.8, 43, 47.1, 59.5 }, edge, 1.8)
        for _, brace in ipairs({ left, right }) do
            line(brace, edge, 3.7)
            line(brace, K.straps, 1.85)
        end
        return
    elseif K.belt == "jager" then
        -- (jager_dead: grey lapels over olive breast pockets and tan braces.)
        panel({ 38, 27, 44, 29, 51, 26, 56, 27, 55.3, 36, 48.8, 39, 41, 36 }, edge)
        panel({ 39.2, 28, 41.8, 28.8, 44.9, 37.5, 42.4, 36.3 }, "93928c")
        panel({ 45.6, 30.3, 51.8, 27.5, 54.7, 27.7, 54.5, 32.5, 46.7, 36.2 }, "aaa9a1")
        shape({ 40.2, 38, 46, 37, 47.1, 47.7, 40.6, 48 }, "586449", { grow = 0, ew = 1.2 })
        shape({ 50.2, 38, 55.6, 36.7, 56.6, 46.7, 50.8, 47.5 }, "586449", { grow = 0, ew = 1.2 })
        for _, strap in ipairs({ { 34.5, 27.8, 37.8, 37, 38.4, 51 }, { 54.9, 33, 56.3, 42.2, 57.1, 51.5 } }) do
            line(strap, edge, 4.2)
            line(strap, c.strapLight, 1.9)
        end
        return
    elseif K.gorget then
        -- (feld_dead, rows 25-44: contrasting collar tabs and a pale
        -- crescent gorget hanging from the two sides of the collar.)
        panel({ 38, 27, 44, 28, 49, 27, 54, 29, 52.5, 38, 45.5, 41, 39, 37 }, edge)
        panel({ 40.5, 28.9, 45.2, 29.4, 44.6, 37.8, 41.5, 35.5 }, "6c6d54")
        panel({ 47.1, 29.2, 51.6, 28.8, 50.8, 34.8, 46.4, 37.6 }, "898d72")
        line({ 35, 29.5, 38, 28.9 }, "b6b9ad", 1.6)
        line({ 53, 29, 56.2, 29.7 }, "b6b9ad", 1.6)
        line({ 34.5, 35, 37.5, 33.9 }, c.tin, 1.55)
        line({ 53, 34, 57, 35 }, c.tin, 1.55)
        line({ 35.5, 33.9, 40, 39.2, 47, 43.7, 53.2, 38.8, 56.5, 34.9 }, edge, 1.85)
        shape({ 38, 38.8, 43.2, 39.8, 48.7, 39.7, 53, 38.7, 51.5, 42,
            48.2, 44.5, 43.7, 44.7, 40, 42.3 }, K.gorget, { grow = 0, ew = 0.85 })
        line({ 41.3, 40.8, 45.4, 41.5, 49.9, 40.7 }, "e1ddbd", 0.9)
        return
    elseif K.coat and K.shirt and not K.smock then
        local shirt = K.shirt
        -- (officer_dead, rows 35-48: two olive shirt panels through the coat;
        -- the black fold divides them and the left lapel catches a grey edge.)
        panel({ 37, 27, 44, 29, 48, 26, 53, 28, 55, 35, 53, 44.5, 42, 45, 38, 38 }, "080b07")
        panel({ 41.7, 33, 45.5, 35.5, 46, 40.7, 43.2, 39.5, 41.2, 35 }, shade(shirt, -0.14))
        panel({ 47.2, 33.4, 51, 30.5, 53.2, 31.5, 53, 37, 51, 41, 47.8, 40.2 }, shirt)
        panel({ 31.8, 33.2, 34.1, 30.7, 35.2, 33.8 }, shade(shirt, -0.44))
        panel({ 57.4, 31.5, 59, 34.1, 57.1, 40.4, 55.9, 38.8 }, shade(light, -0.23))
        line({ 44.6, 30.7, 47.2, 31.2, 49, 29.7 }, "777e5b", 0.95)
        line({ 29, 32, 33, 30, 36, 29, 39, 33, 41, 40.5 }, "000000", 2)
        line({ 38, 30.5, 39.5, 35.5, 40.5, 41 }, "82827f", 1.3)
        line({ 59, 34, 57.5, 31, 55.5, 30, 54, 40 }, "000000", 1.8)
        if K.tie then
            -- (a unit mod's shirt and tie under the coat, stossTrupp's: the
            -- knot at the collar, the blade down the gap between the panels)
            panel({ 45.4, 31.2, 48, 31, 48.5, 33.4, 47.3, 34.5, 46, 34.2 }, K.tie)
            panel({ 46.1, 33.8, 47.6, 34, 48.6, 41.6, 47.1, 43.4, 45.6, 41.5 }, K.tie)
            line({ 46.6, 35, 47.4, 40.5 }, shade(K.tie, 0.25), 0.7)
        end
    else
        -- (sarge_dead: open neck and collar, down to row 35.)
        local throat = K.bareForearms and 35.5 or 29.5
        shape({ 31.5, 25, 36.5, 24.5, 39.5, 25, 41, throat - 1, 44, throat + 1,
            40.5, throat + 4, 37.5, 30.5, 32, 28.5 }, dark, { grow = 0, ew = 0.95 })
        shape({ 47, throat - 1, 49, 25, 54, 25.5, 57.5, 28, 51, 29.5, 48.5, throat + 1,
            45.5, throat + 3, 44, throat + 1 }, dark, { grow = 0, ew = 0.95 })
        line({ 33, 26.5, 37, 26.2, 39, 27.5 }, shade(light, -0.4), 0.9)
        line({ 43.5, throat + 2, 45.5, 36.5, 46.5, 43, 47, tb - 1 }, edge, 1.6)
        line({ 44.7, 38.5, 45.4, 43.5, 45.8, tb - 1 }, shade(light, -0.22), 0.8)
    end

    -- (axis_dead and ss_dead: tunic pocket flaps just above the ammunition.)
    if not K.coat and (K.belt == "ammo" or K.belt == "waist") then
        local pocket = shade(s, -0.45)
        panel({ 40, 35, 43.5, 35.5, 44.5, 42, 41, 43, 39.5, 40 }, pocket)
        panel({ 48, 34.5, 53, 34, 54, 40.5, 51, 42, 48.5, 41.5 }, pocket)
        line({ 40.5, 36.5, 43.5, 37 }, shade(s, 0.12), 1.05)
        line({ 49.5, 36, 52.5, 35.5 }, shade(s, 0.12), 1.05)
    end

    -- (9x crops: brown US webbing follows the chest; Axis and SS have narrow,
    -- black-edged straps. The sarge has metal slides below the shoulders.)
    local straps = K.straps or c.strap or c.strapY
    local left = { 32.5, 29.5, 37, 34, 38.5, 38, 37.5, 43, 36, 49.5 }
    local right = { 57.5, 30.5, 58.5, 34, 57, 39.5, 56, 44, 56.5, 49.5 }
    if K.belt == "ammo" then
        left = { 35.5, 28.5, 37.5, 32.5, 38.5, 37, 39, 43.5 }
        right = { 51, 26.5, 53, 30.5, 54, 36, 54.5, 42.5 }
    elseif K.belt == "waist" or K.smock then
        left = { 37.5, 28.5, 39.5, 35, 40.5, 42, 42, 55.5 }
        right = { 52, 27.5, 54.5, 34, 55.5, 41, 56, 55.5 }
    elseif K.bareForearms then
        left = { 32, 29, 35.5, 33, 39, 38, 40, 44, 40.5, 55.5 }
        right = { 56, 29.5, 55, 34, 54.5, 38, 54, 46, 54.5, 55.5 }
    end
    if K.coat and not K.smock and K.belt ~= "vg" then
        line(right, "000000", 3.5)
        line(right, straps, 1.25)
    elseif straps then
        local width = K.belt == "waist" and 1.6 or 2.65
        local backing = (K.belt == "pouches" and not K.bareForearms) and 4.5 or 2.8
        for _, path in ipairs({ left, right }) do
            line(path, edge, width + backing)
            line(path, straps, width)
            line({ path[1], path[2], path[3], path[4], path[5], path[6] }, shade(straps, 0.2), 0.9)
        end
        if K.bareForearms then
            shape({ 37.7, 37, 40.5, 36.5, 42, 40, 38.2, 41 }, "91918e", { grow = 0, edge = "000000", ew = 0.7 })
            shape({ 53.1, 36, 56.5, 36, 56.3, 39.5, 53, 39.8 }, "91918e", { grow = 0, edge = "000000", ew = 0.7 })
        end
    end
end

-- Buckles and magazine lids use opaque faces with a narrow inset highlight.
local function fitting(x, y, w, h, face, rim)
    panel({ x, y, x + w, y - 0.25, x + w + 0.4, y + h, x, y + h + 0.2 }, rim)
    panel({ x + 0.8, y + 0.8, x + w - 0.75, y + 0.6, x + w - 0.45, y + h - 0.65,
        x + 0.9, y + h - 0.6 }, face)
end

local function belt(kit, K)
    local c = kit.colors
    if K.belt == "french" then
        shape({ 27, 51.2, 36.8, 51.8, 39, 58.7, 38, 66.2, 27.7, 65, 25.9, 60.2 },
            c.bag, { grow = 0, ew = 1.4, grad = { 28, 53, 36, 64, c.bagLight } })
        line({ 27.9, 56, 36.7, 55.9 }, edge, 1.45)
        fitting(31.3, 55, 3.3, 4, "78643e", edge)
    elseif K.belt == "para" then
        -- Three light canvas pouches and the slinger's thigh pockets.
        shape({ 29.5, 50.7, 63.1, 50.4, 66, 59.7, 62, 64.1, 30.7, 64.4, 27, 58.6 },
            c.belt, { grow = 0, ew = 1.35 })
        for _, item in ipairs({ { 27.9, 52.2, 10.3 }, { 40.7, 51.9, 12.5 }, { 55.4, 51.5, 10.1 } }) do
            local x, y, w = unpack(item)
            shape({ x, y + 1, x + w, y, x + w + 0.5, y + 9.3, x + 1.4, y + 10.1 }, c.pouch,
                { grow = 0, ew = 1.15, grad = { x, y, x + w, y + 9, "b0ab8c" } })
            line({ x + 1, y + 4.2, x + w - 1, y + 3.4 }, edge, 1.2)
            fitting(x + w * 0.52, y + 3, 2.7, 3.6, "aaa489", edge)
        end
        shape({ 29.6, 66, 36.5, 65.1, 38.4, 76.5, 30.4, 77.4 }, "6e654a", { grow = 0, ew = 1.1 })
        shape({ 58.5, 65, 64, 64.3, 67, 74.1, 59.4, 77 }, "766c4f", { grow = 0, ew = 1.1 })
    elseif K.belt == "crew" then
        shape({ 31, 55.8, 46.7, 56.8, 62.4, 54.8, 63.2, 61.2, 46.2, 63.2, 31.5, 61.7 },
            c.belt, { grow = 0, ew = 1.05 })
        fitting(44.1, 56.8, 6, 4.9, "a3a6a1", edge)
        shape({ 60.5, 49.6, 66.7, 48.5, 67.5, 61.5, 69.6, 66.4, 62.9, 66.8, 61.5, 59 },
            c.bag, { grow = 0, ew = 1.15, grad = { 63, 50, 66, 64, c.bagLight } })
        line({ 62.5, 56.7, 66.4, 56.3 }, edge, 1.25)
    elseif K.belt == "fj" then
        -- (fj_dead: four ochre pockets on each side of the smock opening.)
        for _, column in ipairs({ { 32.4, 1.0 }, { 50.7, -0.6 } }) do
            local x, skew = unpack(column)
            shape({ x - 1.2, 28.7, x + 11.9, 27.5, x + 12.2, 62.4, x - 0.4, 63.3 },
                c.belt, { grow = 0, ew = 1.15 })
            for i, y in ipairs({ 28.6, 37.4, 46.3, 54.9 }) do
                local offset = x + skew * (i - 2) * 0.55
                local w = i == 1 and 9.7 or 11.1
                shape({ offset, y + 0.7, offset + w - 1, y, offset + w, y + 2.5,
                    offset + w - 0.4, y + 7.7, offset + 0.8, y + 8.1 },
                    c.pouch, { grow = 0, ew = 0.9, grad = { offset, y + 4, offset + w, y + 5, "b0a34a" } })
                line({ offset + 2, y + 2.2, offset + w - 2, y + 1.8 }, "8d8030", 0.95)
                line({ offset + w - 2.2, y + 2.2, offset + w - 2, y + 6.5 }, c.strapLight, 1.2)
            end
        end
        shape({ 31, 62.2, 46.4, 63, 62.6, 62, 63.4, 66.8, 47, 67.7, 30.5, 67.1 },
            "34332e", { grow = 0, ew = 1.2, grad = { 32, 65, 58, 64, "53544d" } })
        line({ 33, 64.4, 42.1, 65 }, "65645c", 0.9)
        fitting(44.5, 62.8, 6.2, 4.6, "a5a49b", edge)
    elseif K.belt == "vg" then
        -- (vg_dead: two green flap pouches and the belt buckle over the coat split.)
        shape({ 28.5, 55, 61.5, 54, 64, 65.5, 28, 66 }, "433a30", { grow = 0, ew = 1.3 })
        for _, x in ipairs({ 28.7, 53.6 }) do
            shape({ x + 1, 50, x + 10, 49.5, x + 11.4, 58.8, x, 60.4 }, c.pouch,
                { grow = 0, ew = 1.1, grad = { x, 51, x + 9, 58, c.pouchLight or "5c7352" } })
            line({ x + 1.5, 54.9, x + 9.6, 53.8 }, edge, 1.45)
        end
        fitting(44, 56.5, 6.4, 5.8, "72775d", edge)
    elseif K.belt == "frie" then
        -- (frie_dead: the rounded pouch row hangs below the breast
        -- pockets; dark webbing and brass hardware show in the gaps.)
        shape({ 32.4, 59, 62.3, 58.7, 63.3, 65.4, 59.4, 69.2, 49, 70.5,
            37.1, 70.1, 31, 67.8 }, c.bag, { grow = 0, ew = 1.4,
                grad = { 47, 64, 50, 70.5, c.bagLight } })
        for _, brace in ipairs({ { 32.7, 29.5, 36.4, 36.2, 36.9, 45.1, 34, 62.3 },
            { 55.1, 28.5, 57.4, 37.8, 56, 45.8, 59.4, 63.4 } }) do
            line(brace, edge, 4.6)
            line(brace, K.straps, 2.15)
        end
        shape({ 29, 48.5, 42, 48, 50.5, 49.3, 63, 47.2, 66, 52.8, 65.4, 64.9,
            58.9, 67.7, 33.7, 67.3, 27.7, 65, 27.6, 55.1 }, c.belt,
            { grow = 0, ew = 1.45, smooth = 1, grad = { 37, 55, 58, 66, "433623" } })
        line({ 46.1, 40.7, 45.7, 48, 44.8, 53.4 }, edge, 4.1)
        line({ 46.1, 40.7, 45.7, 48, 44.8, 53.4 }, "a08b42", 1.95)
        for _, pouch in ipairs({ { 34, 29.9, 10.1, 11.6, -0.6 }, { 49.6, 31.7, 10.3, 11.2, 1.1 },
            { 30.7, 45.4, 10.6, 17.8, -1.25 }, { 42.6, 48.8, 10.2, 15.9, -0.7 },
            { 53.7, 45.9, 10.6, 17.9, 1.35 } }) do
            local x, y, w, h, lean = unpack(pouch)
            shape({ x, y + 1.2, x + w - 1, y, x + w, y + 4.1, x + w + lean, y + h - 2,
                x + w + lean - 2, y + h, x + lean + 0.5, y + h, x + lean - 1, y + h - 3.2 },
                c.pouch, { grow = 0, ew = 1.15, smooth = 1,
                    grad = { x + w * 0.12, y + 1, x + w * 0.60, y + h * 0.75, "837d55" } })
            panel({ x + 0.9, y + 2.3, x + w - 1.2, y + 1.5, x + w - 0.9, y + 4.8,
                x + 1.2, y + 5.5 }, "69603c")
            line({ x + 0.7, y + 5.6, x + w - 0.9, y + 4.8 }, edge, 1.25)
            fitting(x + w * 0.50, y + 4.3, 3.1, 4, "aaa9a1", "3e3e35")
        end
        fitting(39.5, 63.5, 4.1, 3.65, "85754d", edge)
        fitting(53, 63.3, 4.8, 3.75, "85754d", edge)
    elseif K.belt == "jager" then
        -- (jager_dead: paired olive pouch rows over the low sand tunic hem.)
        shape({ 32.8, 49.6, 63.9, 49.3, 65.6, 68.8, 66.6, 73.5,
            59.9, 75.4, 36.8, 74.7, 29.7, 72, 31.5, 63 }, c.uniform,
            { grow = 0, ew = 1.55, grad = { 48, 58, 49, 73, c.uniformLight } })
        for _, p in ipairs({ { 32.7, 50.6, -1.8 }, { 40.2, 50.8, -0.7 },
            { 50.3, 50.7, 0.8 }, { 58.5, 50.2, 1.1 } }) do
            local x, y, skew = p[1], p[2], p[3]
            shape({ x, y, x + 7.4, y - 0.4, x + 7.4 + skew, y + 17, x + skew, y + 16.7 },
                c.pouch, { grow = 0, ew = 1.25, grad = { x, y + 4, x, y + 16, "a2a36f" } })
            line({ x - 0.2, y + 6.2, x + 7.4, y + 6.15 }, edge, 1.55)
        end
        fitting(47.4, 53, 3.6, 5.4, "7d7862", c.belt)
    elseif K.belt == "feld" then
        -- (feld_dead, rows 45-63: four tall canvas pouches under a low
        -- belt, with a small catch on each inner flap.)
        shape({ 29.5, 44.9, 40, 46.1, 47, 47.2, 54, 45.7, 62, 44.7, 63, 53.8,
            59, 56, 33, 55.7, 29, 53.7 }, c.belt, { grow = 0, ew = 1.1 })
        for _, pouch in ipairs({ { 28.5, 49.3, -2 }, { 37, 51.2, -1 }, { 51, 51.2, 1 }, { 59, 48.8, 1.8 } }) do
            local x, y, lean = pouch[1], pouch[2], pouch[3]
            shape({ x, y, x + 6.5, y - 0.7, x + 7 + lean, y + 11,
                x + lean, y + 11.4 }, c.bag, { grow = 0, ew = 0.95, grad = { x, y, x, y + 10, c.bagLight } })
            line({ x + 0.6, y + 3.4, x + 5.8, y + 2.8 }, c.belt, 1.15)
        end
        fitting(36.1, 48.6, 4.6, 3.8, c.tin, edge)
        fitting(52.3, 47.8, 4.6, 3.8, c.tin, edge)
        fitting(44.5, 49, 6.1, 5.5, "878771", edge)
    elseif K.belt == "waist" then
        -- (ss_dead, 9x crop: a pair of grey lids on each black pouch, with
        -- the centre pair lower and the outside pouch sides visible.)
        shape({ 28, 55, 36, 54, 54, 55, 62, 54, 64, 56, 66, 61, 66, 65, 27, 65, 26, 62 },
            "111111", { edge = "000000", grow = 0.6, ew = 1.4 })
        for _, pouch in ipairs({ { 28.5, 56, 5.5 }, { 38, 57, 9 }, { 51, 56.5, 7.5 }, { 62, 56.5, 2.6 } }) do
            local x, y, w = pouch[1], pouch[2], pouch[3]
            fitting(x, y, w, 3.5, "626161", "242324")
            fitting(x - 0.4, y + 4.7, w + 0.6, 2.7, "494849", "181818")
        end
    elseif K.belt == "ammo" then
        -- (9x crops of axis_dead and officer_dead: three slanted lids on
        -- each side with a short metal end; shirt visible down the middle.)
        panel({ 28.5, 44, 34, 42, 39, 42, 43, 40.8, 46, 41.5, 47, 44, 45.5, 46.5,
            46, 48, 46.5, 51, 45.8, 52.3, 46.7, 54, 46, 57, 44, 58.5, 45, 62, 43, 64.5,
            28, 64.5, 27.5, 61, 29.5, 56, 30, 49 }, "080808")
        panel({ 49, 42, 51.5, 41, 54, 41.5, 60, 42, 63.5, 43.5, 64, 46.5, 62.8, 47.5,
            65.5, 48, 66, 51.8, 64, 53, 65.5, 54.8, 65.5, 58, 62.5, 59.5, 62, 62.5,
            64.5, 63.5, 64, 65, 52, 65, 51, 60, 52, 56, 50.5, 55, 50.5, 52, 49.5, 50,
            50.5, 46.5 }, "080808")
        for _, y in ipairs({ 43.4, 49, 54.4 }) do
            local x = 31 + (y - 43.4) * 0.13
            panel({ x, y + 2.5, x + 8.8, y - 0.8, x + 9.5, y + 0.2, x + 9.5, y + 2,
                x + 1.1, y + 4.4, x, y + 4 }, "716b67")
            panel({ 42.4, y - 0.9, 45.4, y - 1.6, 45.9, y + 0.5, 43, y + 1.4 }, "716b67")
            panel({ 51.3, y - 1.6, 53.7, y - 1.3, 53.9, y + 0.7, 51.5, y + 0.6 }, "716b67")
            panel({ 55.6, y - 0.9, 62.6, y - 0.1, 63.8, y + 1.2, 63.6, y + 2.2,
                56, y + 1.6 }, "716b67")
        end
        local leather = K.beltColor or "a17a38"
        panel({ 30.5, 60.5, 34.5, 59.2, 36.7, 59.6, 35.3, 63.4, 32, 63 }, shade(leather, -0.13))
        panel({ 54.3, 57.4, 56, 57.1, 55.9, 63.1, 53.7, 63 }, leather)
        shape({ 30, 63.5, 37, 64, 47, 65, 54, 64.4, 62.8, 62.5, 63, 66.9,
            53.5, 68.4, 43.5, 69, 33, 67.6, 30, 66.5 }, leather,
            { grow = 0, edge = "000000", ew = 1.1 })
        line({ 33, 65.1, 40, 66.3, 46, 66.7, 54, 66.1, 60, 64.8 }, shade(leather, 0.18), 0.8)
        if K.buckle then
            fitting(45.5, 62.5, 6, 5.8, "a4a6a4", "111111")
            panel({ 47.4, 64, 49.8, 63.8, 50, 66.2, 47.4, 66.4 }, "d0d0ca")
        end
    elseif K.belt == "smock" then
        -- (luft_dead: two broad brown pockets with square metal catches.)
        shape({ 30, 54, 63, 54, 63, 63.8, 29, 63.8 }, "564423", { grow = 0, ew = 1.5 })
        for _, x in ipairs({ 31, 52.5 }) do
            shape({ x, 52.5, x + 9.5, 52, x + 10.5, 62.5, x - 0.5, 63 }, "594121",
                { grow = 0, ew = 1.25 })
            panel({ x + 1, 57.3, x + 8.9, 57, x + 9, 60.5, x + 0.8, 61 }, "241b10")
            fitting(x + 2.8, 56, 4.7, 3.5, "a5a39a", "080909")
        end
        fitting(46, 55.5, 5.4, 7.3, "bdbcb5", "333333")
        panel({ 47.7, 57.2, 49.9, 57, 49.7, 61.2, 47.7, 61.4 }, "e1e0db")
    elseif K.bareForearms then
        -- (sarge_dead, rows 56-69: four slanted flap pouches, each with a
        -- dark fastener. The lower compartment catches the light.)
        local pouch = K.pouch
        shape({ 28, 56.5, 40, 56.5, 51, 57, 60, 54, 65, 53.5, 68.8, 59,
            70, 64.5, 67.5, 67.4, 55, 69.8, 27, 70, 26.5, 65 }, "16140e",
            { grow = 0, ew = 1.3 })
        for _, box in ipairs({ { 28, 57.4, 8.2, 0.3 }, { 37.5, 58.5, 9.5, 0.45 },
            { 48.5, 58, 9, -1.15 }, { 58.5, 55.7, 8.6, -1.05 } }) do
            local x, y, w, tilt = box[1], box[2], box[3], box[4]
            shape({ x, y, x + w, y + tilt, x + w + 1.4, y + tilt + 9, x, y + 11 },
                shade(pouch, -0.22), { grow = 0, ew = 0.95 })
            panel({ x + 0.9, y + 1, x + w - 0.6, y + tilt + 0.8, x + w, y + tilt + 4.8,
                x + 1.3, y + 4.6 }, pouch)
            line({ x + 0.8, y + 5.7, x + w + 0.5, y + tilt + 5.9 }, "17150f", 1.4)
            fitting(x + w * 0.42, y + 2.4 + tilt * 0.5, 2.65, 2.6, "2a2517", "100e09")
        end
    else
        -- (9x crop of allied_dead: three pouches on the broad dark webbing
        -- and four suspended below. The lids and bodies have separate faces.)
        local pouch = K.pouch or c.pouch or "67733d"
        local canvas = K.beltColor or "39372f"
        local function box(x, y, w, h, tilt)
            shape({ x, y, x + w, y + tilt, x + w + 0.25, y + h, x - 0.2, y + h + 0.3 },
                pouch, { grow = 0, ew = 1.2 })
            panel({ x + 0.9, y + 0.8, x + w - 0.85, y + tilt + 0.7, x + w - 0.8, y + 2.5,
                x + 1.0, y + 2.8 }, shade(pouch, 0.14))
            line({ x + 0.65, y + 3, x + w - 0.6, y + 2.75 }, shade(pouch, -0.53), 1)
        end
        shape({ 30, 49.2, 56, 49.2, 60.5, 48.4, 61.7, 51, 61.7, 58.2, 57, 60,
            34, 59.4, 29.4, 58 }, canvas, { grow = 0, ew = 1 })
        line({ 31, 50.1, 43, 50.3, 58.7, 49.6 }, shade(canvas, 0.17), 1)
        box(30.8, 50.3, 7.7, 7.6, 0.15)
        box(42.3, 50.6, 7.3, 7.3, -0.15)
        box(52.2, 49.6, 8.5, 8.2, -0.25)
        -- Hanging straps show between the lower pouches; the gap in the
        -- middle exposes the trousers and the pale hook against them.
        panel({ 28, 58.5, 38, 57.2, 61, 57.2, 65.3, 58.4, 65.8, 68.1, 57, 70.1,
            49.4, 69.5, 41.2, 70, 34.2, 69.3, 26, 70.8, 26, 60.5 }, edge)
        panel({ 42, 61, 48.8, 60.8, 49.7, 69.1, 41.5, 68.5 }, shade(c.trousers or c.uniform, -0.23))
        box(26.7, 60, 6.6, 9.7, 0.25)
        box(35.5, 60, 6.5, 9.3, -0.3)
        box(50.6, 60.2, 5.9, 9.6, -0.35)
        box(58.5, 59.4, 6.5, 9.1, -0.55)
        line({ 34, 60, 34.8, 66.5 }, shade(canvas, 0.13), 0.85)
        line({ 57.2, 60, 57.8, 66 }, shade(canvas, 0.13), 0.85)
        fitting(39.4, 53, 2.8, 5.8, "a5a499", "4f5045")
        fitting(50.4, 53.2, 2.35, 5.3, "8f9082", "46463d")
        fitting(41.8, 58.2, 8.5, 3.5, "93947c", "535345")
        fitting(58, 58.8, 2.7, 2.25, "c2bfad", "5d5748")
        fitting(46.4, 63.6, 3.8, 4.3, "c2b6a6", "585248")
    end
end

local function gasMask(c)
    shape({ 37, 10, 47, 9, 51.8, 11.8, 54.3, 17.8, 54.8, 22.5,
        51.5, 26, 46, 28, 40, 26, 36.5, 21.5, 35.7, 15 }, c.mask,
        { grow = 0, ew = 1.25, grad = { 38, 25, 51, 12, c.maskLight } })
    line({ 36.5, 16, 42, 17.2, 46, 16 }, c.maskLight, 1.4)
    lg.setColor(hex(c.helmetOutline))
    lg.ellipse("fill", 49, 14.5, 4, 4.2)
    lg.setColor(hex(c.lensRim))
    lg.ellipse("fill", 49, 14.5, 3.15, 3.4)
    lg.setColor(hex(c.lens))
    lg.ellipse("fill", 49.2, 14.7, 2.3, 2.45)
    lg.setColor(hex(c.lensLight))
    lg.ellipse("fill", 48.6, 13.5, 1.05, 0.7)

    shape({ 50.8, 20.6, 55.2, 18.3, 58.2, 20.4, 60, 25, 58.5, 28.5,
        53.7, 29.4, 51.4, 26.1 }, c.filter, { grow = 0, ew = 1.15 })
    line({ 54.5, 20.2, 56.4, 22.2, 58, 26.6 }, c.filterLight, 1.1)
end

local function head(kit, K)
    local c = kit.colors
    local skin = c.skin or "fcc898"
    -- (traced: forehead out to x 48; the brow cuts in, the nose sticks out
    -- to 50; the open mouth: an upper lip line out to 51, the notch empty
    -- back to 45, the jaw line out to 52; the chin juts to 51)
    -- (on the silhouette, rows 6-27, no growing, so the mouth's notch stays
    -- open: background shows between the lip line and the jaw line)
    local face = { 36, 6, 49, 6, 49.5, 10, 52, 10.2, 52, 15, 51, 16, 51, 17, 48, 17.2, 47, 18, 47, 20, 48, 21,
        52.5, 21, 52, 24.5, 49, 25.5 }
    local neck = K.bareForearms and { 45.3, 26, 44.6, 28.2, 49.6, 29.1, 49.1, 32.7, 46, 36.7, 41.5, 33.3, 39.5, 27 }
        or { 46, 26.1, 44.2, 29.6, 40.6, 27.2 }
    for _, segment in ipairs({ neck, { 38, 24, 37, 21, 35, 18.5, 34, 16, 34, 9 } }) do
        for _, point in ipairs(segment) do face[#face + 1] = point end
    end
    if K.gasMask then
        gasMask(c)
    else
        shape(face, skin, { grow = 0, ew = 1.35 })
    end
    if K.civilian then
        -- (volks_dead: a side-on felt hat, its soft brim still on the head.)
        shape({ 33.2, 7.8, 33.8, 0.1, 38.6, -1.2, 43.6, -2, 45.5, -1.3,
            48, 2.6, 51.2, 7.1, 54, 8.1, 48.8, 9.4, 36, 9.7 }, c.helmet,
            { grow = 0, ew = 1.1, grad = { 35, 2, 49, 6, c.hatBrim } })
        line({ 38.1, 1.7, 40.5, 4.6, 43.1, 6.4 }, c.helmetDark, 1.6)
        shape({ 25.8, 8.1, 33.6, 8.3, 41.4, 7.8, 50, 8.2, 57, 7.2, 56.8, 9.1,
            50, 10.3, 34, 10.4, 27, 9.6 }, c.hatBand, { grow = 0, ew = 0.65 })
    elseif K.belt == "french" then
        shape({ 29.3, 11.3, 30.4, 7.6, 36, 3.1, 42.3, 0.3, 47.7, 0.2, 50.3, 3.1,
            49.7, 6.6, 45.3, 8.8, 38.9, 11.9, 34.2, 13.6, 30.7, 13.1 },
            c.beretDark, { grow = 0, ew = 1.2, smooth = 1,
                grad = { 32, 12, 46, 2, c.beretLight } })
        line({ 32.3, 11.5, 38.3, 9.5, 47.4, 5.8 }, c.helmetOutline, 1.1)
    elseif K.belt == "para" then
        -- The airborne dead frame is bareheaded, with raised brown hair
        -- behind the forehead and a close cut above the ear.
        shape({ 31.6, 10.4, 31, 6.6, 33.1, 3.6, 35.4, 2.9, 37.5, 0.4, 43.7, -0.2, 49.4, 1.2,
            50.3, 4.4, 47.6, 6.6, 44.2, 7.5, 42.1, 10.6, 39.3, 12.5,
            38, 16, 34.9, 15.3, 35.4, 12.6, 33.1, 12.8 }, K.hair,
            { grow = 0, ew = 1.15, smooth = 1, grad = { 34, 11, 46.3, 3.2, K.hairShine } })
        line({ 36.1, 7.9, 40, 4.4, 45.7, 3.1 }, "94724d", 1)
    elseif K.steelHelmet then
        -- (vg_dead: forward dome, swept rear lip and a short brow rim.)
        local steel = shape({ 27, 12.8, 30.5, 9, 31.4, 2.6, 35.1, -1.6, 43.8, -2,
            49.5, -0.7, 53, 2.8, 54.2, 8.7, 56, 10.5, 50.4, 10.6, 44.1, 12.6, 37.9, 16.1, 28.2, 16 },
            c.helmetDark, { grow = 0, ew = 1.35, grad = { 38.3, 7.5, 51, 1.2, c.helmet } })
        if kit.parts.helmet.camo then camo(kit, grow(steel, -1.2), 28, -1, 55, 15) end
        line({ 31, 13.8, 38.4, 13.7, 44.8, 10.8, 52, 9.6 }, c.helmetOutline, 1.15)
    elseif K.sideCap then
        -- (a unit mod's side cap, italianBlackshirts' bustina, side on: a
        -- cloth wedge low at the back rising to its peak over the brow, no
        -- brim; the turned-up flap's seam runs along it)
        shape({ 29.5, 9.4, 29.8, 5.8, 34, 3.7, 40, 1.3, 45.6, -1.5, 49.3, -3.6, 50.6, -2.4,
            51.4, 2.2, 51.8, 5.6, 44, 7, 36, 8.8 }, K.sideCap,
            { grow = 0, edge = "131212", ew = 1.3, grad = { 31, 7, 48, 0, shade(K.sideCap, 0.18) } })
        line({ 31.5, 6.8, 38, 5.1, 45, 3.4, 50.8, 2.6 }, shade(K.sideCap, -0.35), 0.9)
    elseif K.fieldCap then
        -- (jager_dead, rows 0-15: angular dark crown and a flat black peak.)
        shape({ 29.3, 3.5, 38.7, 0, 49.2, -3.5, 50, -2.6, 47.6, 4.1, 44.1, 7.2, 32, 9.3 },
            K.fieldCap, { grow = 0, edge = "131212", ew = 1.35, grad = { 31, 5, 47, 0, "635f55" } })
        shape({ 31, 7.2, 43.8, 5.6, 50.7, 4.7, 59, 5.8, 59.5, 7.1, 49.4, 8.8, 34, 11 },
            "242325", { grow = 0, edge = "0b0b0c", ew = 0.95 })
    elseif K.cap then
        -- (officer_dead, rows 0-16: a thin wedge rising to x 49, a curved
        -- silver cord across it and a visor projecting above the nose.)
        local cap = K.cap
        shape({ 27, 4.5, 34, 3.8, 39, 2.1, 43.5, -0.8, 47.2, -4.3, 49.8, -7,
            49.2, -1, 48.6, 4, 44, 6.1, 34, 6.8, 28.5, 5.9 }, cap,
            { grow = 0, edge = "000000", ew = 1.15 })
        panel({ 32.5, 5.1, 38.4, 3.7, 42.6, 1.9, 47.4, -1.4, 47.1, 1.8, 43.8, 3.6,
            38.7, 4.8, 32.9, 5.6 }, "90908b")
        line({ 39, 4.05, 43, 2.5, 46.1, 0.45 }, "c5c5be", 0.95)
        shape({ 30, 6.2, 37, 6.1, 44, 5.5, 48.7, 4.4, 53.1, 5.9, 57, 7.7, 57.7, 8.8,
            49.8, 8.3, 42.5, 9.4, 33, 10, 31, 9.75 }, shade(cap, -0.42),
            { grow = 0, edge = "000000", ew = 0.95 })
        line({ 33.5, 8.5, 37.7, 8, 42.5, 7.4 }, "515751", 0.95)
        line({ 51.2, 6.5, 53.5, 7.35 }, "646460", 0.85)
    elseif K.beret then
        local b = K.beret
        -- (the front-view beret gets a soft fold and the same gold badge as
        -- the top-down kit, in the existing head space.)
        shape({ 30.3, 6.7, 32, 3.5, 35.4, 1.4, 40.3, 0.6, 46.3, 0.3, 51.5, 1.3,
            55.2, 3.6, 56.2, 5.7, 54.3, 7.6, 49.1, 8, 43.7, 8.2, 38.6, 9.4, 33, 9.2, 30.5, 8.1 }, b,
            { grow = 0, ew = 1.2, grad = { 51, 7.5, 37, 2.1, c.beretLight or shade(b, 0.2) } })
        panel({ 31.8, 7, 37, 7.2, 42.8, 6.2, 47.4, 6.3, 52.8, 6.7, 54.5, 6.1,
            53.3, 7.4, 43.6, 7.9, 38.5, 8.9, 33.4, 8.6 }, c.beretDark)
        line({ 33.5, 5.8, 36.4, 3.9, 40.1, 3.2, 43.3, 3.4 }, shade(b, 0.24), 0.8)
        panel({ 47.4, 3.7, 50.1, 3.5, 51.6, 4.9, 50.8, 6.6, 48.9, 7.2, 47.5, 5.9 }, "493015")
        panel({ 48.2, 4.2, 50, 4, 50.8, 5.1, 50.1, 6.2, 49, 6.5, 48.3, 5.6 }, c.badge)
        line({ 48.7, 4.7, 49.7, 4.5 }, shade(c.badge, 0.43), 0.8)
    elseif kit.parts.helmet.style == "uncovered" then
        shape({ 31.8, 7.4, 32.7, 4.2, 35.2, 2.1, 38.4, 1.7, 40.7, 0.1, 43.1, 1.2,
            46.5, 0.9, 48.8, 2.6, 52.2, 3.2, 54, 4.8, 52.7, 6.7,
            49.4, 6.2, 47.9, 8.1, 44.8, 7.5, 42.2, 8.5, 38.6, 8.3, 35.8, 11.2, 33.6, 10.1 },
            c.hair, { grow = 0, ew = 1.05, edge = c.hairShade,
                grad = { 34, 8, 46.6, 3, c.hairLight } })
        line({ 35.3, 6.5, 38.5, 4.9, 43.5, 3.3 }, c.hairLight, 1.2)
        line({ 43.2, 6.8, 46.5, 5.7, 50.2, 4.9 }, c.hairShade, 0.85)
    else
        -- (8x crops of allied_dead and axis_dead: short tufts at x 36-37
        -- and x 45-46, with a lock across the brow and a sweep of light.)
        local hair = K.hair or "3a3430"
        shape({ 36.2, 0.9, 37.7, 1.1, 38.3, 2.8, 40.2, 2.5, 41.6, 0.25, 42.9, 2,
            44.3, 1.25, 45.2, 0.15, 46.6, 0.35, 47, 2.1, 49, 2.7, 50.2, 1.8, 51, 3,
            53.6, 3.15, 53.6, 5.1, 50.7, 6.05, 48.4, 5.8, 45.4, 6.2, 41.5, 7.5, 38, 8.65,
            36.3, 10.1, 35.6, 8.4, 31.4, 8.1, 31.7, 6.2, 33.4, 4, 36, 3 }, hair,
            { grow = 0, ew = 1.05, edge = K.hairEdge or edge })
        local shine = K.blond or K.hairShine or shade(hair, -0.48)
        panel({ 34.1, 6.4, 37.8, 4.6, 41.2, 3.7, 45.5, 2.9, 46.1, 3.7, 42.4, 4.7,
            39.3, 5.7, 35.2, 7.05 }, shine)
        if K.blond then
            line({ 39.5, 5.2, 42.7, 4.2, 45.5, 3.4 }, "e4ce55", 0.85)
        elseif K.bareForearms then
            panel({ 34.4, 7.8, 38, 6.6, 39, 8.2, 39.3, 13.7, 36.7, 14.7, 35, 12.2 }, "080807")
        end
    end
end

local function backCloak(kit)
    local c = kit.colors
    shape({ 31, 26, 40, 24.5, 51.5, 24.3, 60, 27, 64.5, 35, 65.5, 47,
        69.5, 63.5, 76, 80.5, 70.7, 83.8, 62.2, 82.6, 54.1, 85, 43, 82.5,
        33.1, 85, 24.5, 81.6, 19.5, 79, 24.3, 65.5, 26.7, 47, 26.7, 33.5 },
        c.cloak, { grow = 0, ew = 1.6, smooth = 1, grad = { 36, 28, 62.5, 77, c.cloakLight } })
    line({ 31, 45, 29.6, 61.6, 24.8, 77.8 }, c.cloakShade, 2)
    line({ 62.5, 44, 64.6, 61.7, 71.1, 78.4 }, c.cloakShade, 2.15)
end

function D.draw(kit, pose)
    local K = kit.dead or {}
    edge = K.edge or "333333"
    -- K.dy: the whole figure that much lower in its frame (the officer's
    -- frame is 7 px taller and his body sits 7 px lower, the cap above)
    local h = pose and pose.size and pose.size[2] or 116
    lg.push("all")
    lg.translate(-47, -h / 2 + (K.dy or 0))
    if K.cloak then backCloak(kit) end
    feet(kit, K)
    legs(kit, K)
    edge = K.upperEdge or edge
    if K.coat then coat(kit, K) end
    armLeft(kit, K)
    armRight(kit, K)
    -- keep the canvas antialiasing on the silhouette; use solid strokes
    -- on the tiny seams, straps and fittings in the front layers.
    lg.setLineStyle("rough")
    if K.civilian then
        civilianTorso(kit)
    else
        torso(kit, K)
        belt(kit, K)
    end
    head(kit, K)
    lg.pop()
end

return soldierDead
