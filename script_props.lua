-- =========================================================
-- MODULAR SOLDIERS: PROPS
-- Things a soldier holds in some states (launchers, flares, the mortar, papers,
-- the radio handset, binoculars). Our own simple drawings, sized and placed by
-- measuring the game's sprites (reference only), in the same flat-and-outlined
-- style as the soldier.
-- A prop in a pose: { kind, x, y, angle, layer = "under"|"body"|"mid"|"top", ...size }
--   under: below the arms and torso
--   body:  over the arms, torso and pack, under the helmet and the hands
--   mid:   over the body and helmet, under the hands
--   top:   over the hands
-- joined = { x, y, angle, hand =, layer = }: what is different for a joined man (R.joinedPose in script_rig.lua)
-- x, y is the prop's centre (sprite px from the sprite centre); angle in degrees; scale: 1 as drawn.
-- A joined man (painted or drawn) holds the drawn ones of script_items.lua, in the same places and sizes.
-- =========================================================
soldierProps = soldierProps or {}
local lg = love.graphics

local function hex(s) return soldierRig.hex(s) end
local function color(s, a) local r, g, b = hex(s); lg.setColor(r, g, b, a or 1) end

-- outlined rounded rectangle centred on 0,0 (w x h inside the outline)
local function box(kit, w, h, fill, round, ow)
    ow = ow or kit.ow
    round = round or 1
    color(kit.colors.outline)
    lg.rectangle("fill", -w / 2 - ow, -h / 2 - ow, w + 2 * ow, h + 2 * ow, round + ow, round + ow)
    color(fill)
    lg.rectangle("fill", -w / 2, -h / 2, w, h, round, round)
end

-- a lighter strip down the middle of a long box, for a rounded tube look
local function tubeShine(w, h, fill, t)
    local r, g, b = hex(fill)
    lg.setColor(r + (1 - r) * t, g + (1 - g) * t, b + (1 - b) * t, 1)
    lg.rectangle("fill", -w * 0.18, -h / 2 + 1, w * 0.3, h - 2, 1, 1)
end

-- Every thing that can be a picture or a drawing of its own. The last four are another view of the one they begin with:
-- a prop with fired = true or bore = true is drawn as that one where there is one.
soldierProps.NAMES = { "bazooka", "faust", "panzerfaust", "flareTube", "flarePistol", "mortar", "shell", "paper", "map",
    "handset", "binoculars", "pistol", "knife", "radio", "wire", "panzerfaustFired", "flarePistolUp", "bazookaFired" }

-- The drawn ones, by name.
local drawn
function soldierProps.drawn(name)
    drawn = drawn or soldierItems and soldierLive and soldierLive.items(soldierLive.read(soldierItems), soldierProps.NAMES) or {}
    return drawn[name]
end

local DRAW = {}

-- bazooka: long olive tube with two sight/grip boxes (w x len)
function DRAW.bazooka(kit, p)
    local w, len = p.w or 11, p.len or 88
    box(kit, w, len, "4b5a2c", 2)
    tubeShine(w, len, "4b5a2c", 0.12)
    for _, y in ipairs({ -len * 0.25, len * 0.3 }) do
        lg.push()
        lg.translate(0, y)
        color("333333")
        lg.rectangle("line", -w * 0.25, -6, w * 0.5, 12, 1, 1)
        lg.pop()
    end
end

-- panzerfaust: a thinner, shorter dark tube
function DRAW.faust(kit, p)
    local w, len = p.w or 7, p.len or 44
    box(kit, w, len, "4a5232", 1)
    tubeShine(w, len, "4a5232", 0.1)
end

-- Panzerfaust (German): a thin olive tube along +y from x, y, and, unless
-- fired, the pointed warhead on its end (widest just past the tube's end)
function DRAW.panzerfaust(kit, p)
    local len, w = p.len or 30, p.w or 5.5
    lg.push()
    lg.translate(0, len / 2)
    box(kit, w, len, "6e7650", 0.5)
    tubeShine(w, len, "6e7650", 0.12)
    lg.pop()
    if p.fired then return end
    local hl, hw = p.head or 19, p.headW or 6.2
    local y0 = len
    local pts = { -w * 0.45, y0, w * 0.45, y0, hw, y0 + hl * 0.28, 0.6, y0 + hl, -0.6, y0 + hl, -hw, y0 + hl * 0.28 }
    color(kit.colors.outline)
    lg.setLineJoin("bevel")
    lg.setLineWidth(kit.ow * 2)
    lg.polygon("line", pts)
    lg.setLineWidth(1)
    color("7d8458")
    lg.polygon("fill", pts)
    color("a7ab86")
    lg.polygon("fill", -hw * 0.55, y0 + hl * 0.24, -hw * 0.1, y0 + hl * 0.2, -0.4, y0 + hl * 0.6)
end

-- flare tube (hand flare): grey tube with a brown paper band at the top
function DRAW.flareTube(kit, p)
    local w, len = p.w or 7, p.len or 26
    box(kit, w, len, "6f6c6a", 1)
    tubeShine(w, len, "6f6c6a", 0.25)
    color("7a5a28")
    lg.rectangle("fill", -w / 2, -len / 2, w, len * 0.3)
    color(kit.colors.outline)
    lg.rectangle("fill", -w / 2, -len / 2 + len * 0.3, w, 1)
end

-- flare pistol: x, y is the brown grip (where the hand holds it); the stubby
-- barrel runs from it along -y (angle 0 = muzzle up). bore = true shows the
-- dark muzzle hole (only when the barrel points at the viewer, flare4)
function DRAW.flarePistol(kit, p)
    local len, w = p.len or 14, p.w or 6.5
    lg.push()
    lg.translate(0, -(len / 2 + 2))
    box(kit, w, len, "5a5856", 1)
    tubeShine(w, len, "5a5856", 0.15)
    if p.bore then
        color("151515")
        lg.circle("fill", 0, -len / 2 + w * 0.4, w * 0.28)
    end
    lg.pop()
    box(kit, w * 0.85, 5, "7a5a28", 1)
end

-- mortar, seen from above and in front (the soldier crouches behind it): a
-- polished steel muzzle cap on top, the tube running down (+y) to a dark base
-- the right hand holds. Steel is shaded like a lit cylinder: a bright vertical
-- band left of centre fading to dark edges (measured on the game's mortar
-- frames). x, y is the cap's centre; base = how far down the base sits.
local function steelBand(w, h, round)
    for _, c in ipairs({ { 0.55, 0.75 }, { 0.72, 0.45 }, { 0.92, 0.2 } }) do
        lg.setColor(c[1], c[1], c[1], 1)
        local bw = w * c[2]
        lg.rectangle("fill", -w * 0.12 - bw / 2, -h / 2, bw, h, round or 0, round or 0)
    end
end
-- Measured on 9x crops: a mushroom. The flared muzzle is a dome, dark at the rim
-- and bright high in the middle; the narrow tube comes out of the dome's lower
-- half (drawn over it, so its outline shows as a dark ring where it leaves the
-- dome) and runs down to a dark rounded base block with a round clamp on it.
function DRAW.mortar(kit, p)
    local rx, ry, base = p.rx or 9.5, p.ry or 6.5, p.base or 20
    -- muzzle dome
    color(kit.colors.outline)
    lg.ellipse("fill", 0, 0, rx + kit.ow, ry + kit.ow)
    for i = 0, 6 do
        local t = i / 6
        local v = 0.24 + 0.72 * t * t
        lg.setColor(v, v, v, 1)
        lg.ellipse("fill", 0, -ry * 0.32 * t, rx * (1 - 0.82 * t), ry * (1 - 0.72 * t))
    end
    -- base block, held by the right hand
    lg.push()
    lg.translate(0, base)
    box(kit, 10, 8, "2b2b2b", 2.5)
    lg.setColor(0.3, 0.33, 0.32, 1)
    lg.circle("fill", -0.5, -0.5, 2.6)
    lg.pop()
    -- tube, from the middle of the dome down to the base
    local top, bottom = ry * 0.15, base - 4
    lg.push()
    lg.translate(0, (top + bottom) / 2)
    box(kit, 6.5, bottom - top, "505050", 1.5, 1.6)
    steelBand(6.5, bottom - top, 1)
    lg.pop()
end

-- mortar round seen nose-on: a small olive ball with a light spot
function DRAW.shell(kit, p)
    local r = p.r or 3.2
    color(kit.colors.outline)
    lg.circle("fill", 0, 0, r + 1.4)
    color("828450")
    lg.circle("fill", 0, 0, r)
    color("a2a46e")
    lg.circle("fill", -r * 0.3, -r * 0.3, r * 0.4)
end

-- sheet of paper with a few lines of writing
function DRAW.paper(kit, p)
    local w, h = p.w or 14, p.h or 19
    box(kit, w, h, "f4f4f2", 0, 1.5)
    color("444444")
    for i, y in ipairs({ -h * 0.2, h * 0.05, h * 0.3 }) do
        lg.rectangle("fill", -w * 0.3 + (i % 2) * 2, y, w * 0.45, 1)
    end
end

-- field map: a light board with water and land and red marks
function DRAW.map(kit, p)
    local w, h = p.w or 50, p.h or 36
    box(kit, w, h, "c8c0a0", 0, 1.6)
    color("1d6fa8")
    lg.rectangle("fill", -w / 2 + 2, -h / 2 + 2, w - 4, h - 4)
    color("69ad3d")
    lg.ellipse("fill", -w * 0.25, h * 0.05, w * 0.14, h * 0.2)
    lg.ellipse("fill", w * 0.15, -h * 0.3, w * 0.12, h * 0.14)
    lg.ellipse("fill", -w * 0.05, h * 0.32, w * 0.16, h * 0.14)
    color("c8c0a0")
    lg.setLineWidth(1.2)
    lg.ellipse("line", -w * 0.25, h * 0.05, w * 0.14, h * 0.2)
    lg.ellipse("line", -w * 0.05, h * 0.32, w * 0.16, h * 0.14)
    color("d81e1e")
    lg.setLineWidth(1.6)
    lg.line(w * 0.2, -h * 0.05, w * 0.3, h * 0.12)
    lg.line(w * 0.3, -h * 0.05, w * 0.2, h * 0.12)
    lg.line(-w * 0.12, -h * 0.3, -w * 0.1, h * 0.05)
    lg.setLineWidth(1)
end

-- radio handset: a small black block
function DRAW.handset(kit, p)
    color("111111")
    lg.ellipse("fill", 0, 0, p.rx or 4.5, p.ry or 3.5)
    lg.rectangle("fill", -2, -6, 4, 6)
end

-- binoculars held to the eyes, seen from above: a wide body by the face with
-- the hinge in the middle, and the two barrels pointing away (+y) with a gap
function DRAW.binoculars(kit, p)
    local w, len = p.w or 19, p.len or 19
    local bodyH = len * 0.5
    for _, x in ipairs({ -w * 0.3, w * 0.3 }) do
        lg.push()
        lg.translate(x, len * 0.22)
        box(kit, w * 0.36, len * 0.56, "2c2c2c", 1, 1.2)
        tubeShine(w * 0.36, len * 0.56, "2c2c2c", 0.12)
        lg.pop()
    end
    lg.push()
    lg.translate(0, -len / 2 + bodyH / 2)
    box(kit, w, bodyH, "262626", 1.5, 1.2)
    color("3e3e3e")
    lg.rectangle("fill", -2.2, -2.2, 4.4, 4.4, 0.8, 0.8)
    lg.pop()
end

-- pistol held up, barrel along -y (officer)
function DRAW.pistol(kit, p)
    local len = p.len or 11
    box(kit, 3.2, len, "37383a", 0.35, 1.35)
    color("626567")
    lg.rectangle("fill", -1.2, -len / 2 + 1, 0.8, len - 2)
    color("171b1b")
    lg.rectangle("fill", -0.4, -len * 0.12, 1.7, 2.2)
end

-- Knife aligned along +y, with the guard and pommel visible outside the grip.
function DRAW.knife(kit)
    lg.push()
    lg.translate(0, -0.7)
    box(kit, 3.8, 15.4, "6c5140", 0.7, 0.95)
    lg.pop()
    color(kit.colors.outline)
    lg.polygon("fill", -3, 7.3, 3, 7.3, 2.7, 17.1, -0.7, 23.7, -2.8, 19.6)
    color("73817a")
    lg.polygon("fill", -1.85, 8.7, 1.85, 8.7, 1.7, 17, -0.72, 21.55, -1.75, 19.1)
    color("dadfd1")
    lg.polygon("fill", -0.1, 8.9, 1.85, 8.7, 1.7, 17, -0.72, 21.55, 0.21, 16.4)
    lg.push()
    lg.translate(0, 7.8)
    box(kit, 7.2, 1.8, "797f74", 0.45, 0.65)
    lg.pop()
end

-- German field radio: an olive box with two darker strap bands
function DRAW.radio(kit, p)
    local w, h = p.w or 16, p.h or 10
    box(kit, w, h, "5f6030", 1)
    color("4a4a24")
    lg.rectangle("fill", -w * 0.28, -h / 2, 2, h)
    lg.rectangle("fill", w * 0.18, -h / 2, 2, h)
    color("74753c")
    lg.rectangle("fill", -w / 2 + 1, -h / 2 + 1, w - 2, 1.2)
end

-- a cable: a black line through the points pts = { x1, y1, x2, y2, ... }
function DRAW.wire(kit, p)
    color("111111")
    lg.setLineWidth(p.w or 1.4)
    lg.setLineJoin("bevel")
    local curve = love.math.newBezierCurve(p.pts)
    lg.line(curve:render(4))
    lg.setLineWidth(1)
end

-- one of the kit's parts (e.g. shoulderCap)
function DRAW.part(kit, p)
    soldierRig.drawPart(kit, { p.part, 0, 0, 0 })
end

function soldierProps.draw(kit, p)
    local f = DRAW[p[1]]
    if not f then return end
    lg.push()
    lg.translate(p[2] or 0, p[3] or 0)
    lg.rotate(math.rad(p[4] or 0))
    f(kit, p)
    lg.pop()
end

return soldierProps
