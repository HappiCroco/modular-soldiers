-- =========================================================
-- MODULAR SOLDIERS: KITS
-- One kit per faction. Sizes are interior radii in sprite px (the 2 px
-- outline goes around them); colours are the mean colours measured per part
-- from the game's allied sprites (reference only).
-- body = the body group, placed relative to the helmet centre at body angle 0
-- (measured on allied_idle; the same offsets fit aim / reload3 / reload8 once
-- turned by their body angle).
-- =========================================================
soldierKits = soldierKits or {}

soldierKits.allied = {
    name = "allied", -- the game's sprite prefix (allied_idle...)
    ow = 2,
    grow = 1.5, -- added to every part's radii (bands, straps and hands set their own)
    colors = {
        -- measured: everything is edged #333333, except the arms in the rifle-ready
        -- states (idle, aim, fire, faustFired, fragThrow1): pose.armEdge = "armOutline"
        outline = "333333", armOutline = "000000",
        uniform = "a4a280", uniformLight = "c7c2af", uniformMid = "aeab8f", uniformShade = "8a8b72",
        gear = "877049", gearShade = "7d6846", strap = "7b6646",
        skin = "fcc898", skinShade = "c08860",
        helmet = "7c7876", helmetDark = "564842", -- the game's dark spot is slightly warm
        -- legs (prone): dark green trousers, light canvas gaiters, dark boots;
        -- the belt's green pouches (palette of allied_proneAim)
        trousers = "3c4732", gaiter = "a7a592", boot = "484331", bootLight = "6a5f48",
        pouch = "667536", belt = "7b6646", tin = "7a7a78",
    },
    -- legs, interior radii; gaiter = where on the shin the gaiter starts (0 knee, 1 ankle)
    -- (the game's prone legs are fat: thighs ~17 px across with the edge)
    -- (boots flare wider than the ankle toward the sole)
    -- bootRy: ankle to sole; footLen: how far the toe reaches sideways past the shaft
    -- (12x crops: the side-lying boot is ~13 x 7 px, smaller than our first try)
    -- (tools/maskdiff on prone: the game's shins are ~14 px across with the
    -- edge, ours were 20: shinR is the trouser leg just above the gaiter)
    -- (12x crop of proneAim: the side-lying boot is a big flat oval ~11x6
    -- tilted well over, past a short gaiter)
    leg = { hipR = 9.5, kneeR = 7.5, shinR = 5, ankleR = 4, bootRx = 4.6, bootRy = 4.5, footLen = 8.6, footW = 3.5, toeR = 2.2,
        gaiter = 0.42, gaiterDown = 0.25, footAngle = 70 },
    parts = {
        helmet = { rx = 8.6, ry = 9.8 },
        -- the whole torso; only a strip shows between pack and helmet, the rest
        -- sits under the shoulders (the measured strip alone left gaps)
        -- sideLight: the game's torso is lighter at both ends (the tops of the
        -- shoulders), soft, with no outline of their own (fractions of rx / ry)
        torso = { rx = 17, ry = 9.5, tone = "uniform", sideLight = { x = 0.7, rx = 0.3, ry = 0.75 } },
        packBand = { kind = "band", rx = 14.1, ry = 2.5, tone = "gear", grow = 0.5 },
        packFlap = { kind = "band", rx = 9.5, ry = 1.6, tone = "gearShade", grow = 0.5 },
        strap = { kind = "band", rx = 9, ry = 1, tone = "strap", grow = 0 },
        -- the light tops of the shoulders, seen on their own when the arms are
        -- hidden (crew: the soldier sits in a vehicle)
        shoulderCap = { rx = 5.5, ry = 3.2, tone = "uniformLight" },
        -- sleeve end above an open hand: a squared box (reload3 left)
        cuff = { kind = "band", rx = 3.5, ry = 2.5, round = 0.8, grow = 0, tone = "uniformShade" },
        -- prone states: the lower back, the belt and its pouches (pose.back)
        lowerBack = { rx = 13, ry = 12, tone = "uniform" },
        beltBand = { kind = "band", rx = 15, ry = 2, tone = "belt", grow = 0 },
        beltPouch = { kind = "band", rx = 3, ry = 4, round = 1.2, tone = "pouch", grow = 0 },
        haversack = { kind = "band", rx = 8, ry = 5.5, round = 1.5, tone = "gear", grow = 0 },
        -- hunched (pinCover): the canteen and the haversack's top seen behind him
        canteen = { kind = "dot", rx = 3.4, tone = "tin", shine = "c8c8c4", grow = 0, edgeW = 1.8 },
        haversackTop = { kind = "band", rx = 7, ry = 3.4, round = 1.2, tone = "gearShade", grow = 0 },
    },
    -- arm thickness (interior radii) along shoulder -> elbow -> wrist. The arms
    -- go under the torso, which covers their tops. (capRx / capRy would add a
    -- light outlined oval on each shoulder: left out, the game has none.)
    arm = { shoulderR = 6, elbowR = 5, wristR = 3.5 },
    -- fallback hand sizes (hands without a shape in script_hands.lua)
    hand = { fingerTh = 2.6, fingerLen = 6, fingerGap = 1.9, edge = 1.6, mass = 1.2 },
    -- shoulder points relative to the helmet centre at body angle 0; they turn with the body
    shoulders = { left = { -18.5, -7.4 }, right = { 17.4, -7.1 } },
    -- relative to the helmet centre, turned with the body: { part, x, y, angle }
    torso = {
        { "torso", -0.5, -10, 0 },
    },
    -- drawn after the arms: straps and pack sit over the shoulders
    body = {
        { "strap", -12.4, -6.8, 90 },
        { "strap", 11.0, -6.7, 90 },
        { "packFlap", -0.8, -25.1, 0 },
        { "packBand", -0.2, -19.7, 0 },
    },
}

-- ---------------------------------------------------------------------------
-- Wehrmacht (the game's "axis" sprites). Same body, same poses; what changes is
-- the look (measured on axis_idle / aim / reload3):
--   field-grey uniform; black edges on the body and arms (the helmet and the
--   hands keep the dark grey); no flat pack: Y-strap suspenders curving round
--   the back of the helmet, a bread bag and a rolled, striped tent cloth on the
--   back, a mess tin lid and a small brown item at the left shoulder.
-- ---------------------------------------------------------------------------
local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == "table" and copy(v) or v end
    return out
end

local axis = copy(soldierKits.allied)
axis.name = "axis"
axis.parts.torso.edge = "torsoOutline"
axis._handImages = nil
-- Edges (checked on the sprites): black on everything (arms, gear, open
-- hands) except the torso, which keeps the dark grey; fists keep the grey
-- mass too, so in unjam one hand reads dark and the other light, as in the game.
axis.colors = {
    outline = "000000", armOutline = "000000", helmetOutline = "333333",
    handOutline = "333333", handEdge = "000000", torsoOutline = "333333",
    -- (a little darker than the measured mean, which reads light in game)
    uniform = "434d44", uniformLight = "5b6657", uniformMid = "4c564c", uniformShade = "353d36",
    strapY = "83692f", strapLight = "a68a48", bag = "666042", bagLight = "7d7650", roll = "8a9c63", rollShade = "4f5a3a", rollLight = "a6b87c",
    tin = "8a8a88", trinket = "6b4a2a", gearShadow = "111411",
    skin = "fcc898", skinShade = "c08860",
    helmet = "7c7876", helmetDark = "564842",
    -- legs: field-grey trousers into black jackboots (no gaiters); belt pouches
    -- (the German trousers are lighter than the tunic: a light stone
    -- grey, as the 5x crop of axis_proneAim reads)
    -- boots (9x crop): not black but dark olive-brown leather, lighter in the
    -- middle, no white shine; the soles show as a dark cap with a grey rim
    -- (the game's German boots are lighter khaki at the rim, dark in the
    -- middle: bootLight is the mesh's middle colour, so here it's the dark one)
    trousers = "a09ea0", boot = "6e6c4e", bootLight = "2c2b20", sole = "6c6c68",
    pouch = "3c3c34", belt = "2e2a22", gear = "666042", gearShade = "4f4a33",
}
-- (6x crop of axis_proneAim: the German trousers are wide blocks, ~20 px
-- across the thigh)
-- (8x crop of axis_pinned) the side-lying jackboot's foot is long and slim: ~18 px from
-- the ankle to the toe, ~7 px across; the heel a spur ~9 px long the other way
axis.leg = { hipR = 10.5, kneeR = 9, shinR = 5.4, ankleR = 4.4, bootRx = 5, bootRy = 4.5, footLen = 12, footW = 3, toeR = 2.3, gaiter = 0.3,
    heelL = 3.4, heelW = 2.8, heelOnShin = true }
-- Y-strap braces (measured on 9x crops of axis_idle): two separate straps
-- with a small gap between them behind the head; each runs fairly straight
-- down-out from the top, then bends down beside the helmet (a pointed arch,
-- not a circle). Narrow ochre with a black edge each side. Points are
-- relative to the helmet centre: top, bend (control point), bottom.
-- (the tops run up into the shadow under the gear, so they read as tied to the pack)
axis.parts.yStrapL = { kind = "curve", w = 1.5, edge = 1.4, tone = "strapY", shine = "strapLight",
    pts = { -3.2, -17.6, -12.9, -10.4, -14.2, 0.8 } }
axis.parts.yStrapR = { kind = "curve", w = 1.5, edge = 1.4, tone = "strapY", shine = "strapLight",
    pts = { 2.2, -17.6, 12.4, -10.4, 14.1, 0.8 } }
-- the gear's shadow on the back: a soft dark band right under the flap and the
-- roll (luminance dump of axis_idle: 2-3 px of near-black below the gear,
-- fading into the cloth; the straps run into it)
axis.parts.gearShadow = { kind = "shade", rx = 16, ry = 4, grow = 0, tone = "gearShadow", alpha = 1 }
-- (measured on 11x crops and luminance dumps of axis_idle / axis_aim)
-- the pack flap: a sloped sand wedge left of centre, its top edge lighter
-- (2 px lower and flatter on top than the first try)
axis.parts.flap = { kind = "poly", tone = "bag", top = "bagLight",
    pts = { -12.3, -21.2, -2, -24.6, 0.2, -18, -16, -17.6 } }
-- a small extra block above the flap's left end, ~4 x 2.5 px, same sand colour
axis.parts.flapBlock = { kind = "poly", tone = "bagLight", edgeW = 1.8,
    pts = { -17.4, -22.8, -12.6, -25.8, -11.4, -23.2, -16, -20.4 } }
-- the rolled shelter cloth on the right: dark green with two broad light
-- folds along it (thin lines alias into a checker at this size)
-- (one piece: what looked like a separate green knob at the top centre is
-- just this roll's end)
-- (in game the light folds blurred away at half size; now a light green
-- roll with two dark lines along it, which survive the downscale)
axis.parts.tentRoll = { kind = "band", rx = 11, ry = 2.6, round = 1.4, tone = "roll", grow = 0.4,
    stripes = 2, stripeTone = "rollShade", stripeW = 1.6 }
-- a row of three small round ends along the left shoulder: brown, steel, brown
-- (thick black edges, ~2 px, like the game's)
axis.parts.knobBrown = { kind = "dot", rx = 1.5, tone = "trinket", grow = 0, edgeW = 2 }
axis.parts.knobSteel = { kind = "dot", rx = 1.7, tone = "tin", shine = "f2f2f2", grow = 0, edgeW = 2 }
-- relative to the helmet centre at body angle 0 (axis_idle helmet at 4.3, 0.9)
axis.body = {
    { "gearShadow", -1, -15.4, 0 },
    { "yStrapL", 0, 0, 0 },
    { "yStrapR", 0, 0, 0 },
    { "tentRoll", 7.6, -22.8, 23 },
    { "flapBlock", 0, 0, 0 },
    { "flap", 0, 0, 0 },
    { "knobBrown", -18.7, -20.3, 0 },
    { "knobSteel", -21.5, -17.1, 0 },
    { "knobBrown", -25, -14.8, 0 },
}
-- hunched (pinCover, 5x crop of axis_pinCover): the rolled tent cloth lies
-- big across the back, the bread bag beside it, the mess tin on top
axis.parts.messTin = { kind = "dot", rx = 3.6, tone = "tin", shine = "d8d8d4", grow = 0, edgeW = 2 }
-- (the game's bread bag is a reddish brown, not the flap's sand)
axis.colors.breadBag = "7a5c4a"
axis.parts.breadBag = { kind = "band", rx = 4, ry = 6, round = 1.6, tone = "breadBag", grow = 0 }
-- (6x crop of axis_pinCover) above the roll, his entrenching tool lies slanted up to
-- the right: a dark rounded blade on the left, its black handle with a brown
-- line running up under the gas-mask can, a ribbed grey tin seen end-on
-- (a big round body and its lighter lid above it)
axis.colors.can = "48494a"
axis.colors.canLid = "6c6d6e"
axis.colors.blade = "38393a"
axis.colors.handle = "1e1a16"
axis.colors.handleLine = "8a6236"
axis.parts.spadeBlade = { kind = "band", rx = 7, ry = 5, round = 3.5, tone = "blade", grow = 0 }
axis.parts.spadeHandle = { kind = "band", rx = 9.5, ry = 1.7, round = 1.2, tone = "handle", grow = 0,
    stripes = 1, stripeTone = "handleLine", stripeW = 0.9 }
axis.parts.gasCan = { kind = "band", rx = 6.5, ry = 6, round = 5.5, tone = "can", grow = 0 }
axis.parts.gasCanLid = { kind = "dot", rx = 5.2, tone = "canLid", shine = "9a9b9c", grow = 0, edgeW = 2 }
axis.crouchGear = {
    { "spadeBlade", -8.5, -43, -39 },
    { "spadeHandle", 5.5, -51.5, -39 },
    { "breadBag", 19.5, -30.5, 0 },
    { "tentRoll", -5, -33, 14 }, -- rising to his left (the screen's right)
    { "gasCan", 19.5, -43, 0 },
    { "gasCanLid", 18, -51.5, 0 },
    { "knobSteel", 18, -23.5, 0 },
}
-- the hunched back under that: only the straps (the roll and flap moved up
-- into crouchGear)
axis.crouchBody = {
    { "gearShadow", -1, -15.4, 0 },
    { "yStrapL", 0, 0, 0 },
    { "yStrapR", 0, 0, 0 },
}
-- lying flat (4x crops of
-- axis_proneAim / pinned): the tent roll lies level across the middle of the
-- back just under the belt, nearly square to the body, with the bread bag
-- standing beside it on his left
axis.proneBody = {
    { "gearShadow", -1, -15.4, 0 },
    { "yStrapL", 0, 0, 0 },
    { "yStrapR", 0, 0, 0 },
    { "flapBlock", 0, 0, 0 },
    { "flap", 0, 0, 0 },
    { "breadBag", 18.5, -34, 0 },
    { "tentRoll", -1, -35.5, -8 },
}
-- (4x crops of the prone / pinned frames) lying flat the Wehrmacht soldier is
-- outlined in dark grey all round, legs and boots included; the officer and
-- the SS keep their black (both set this back to nil)
axis.proneEdges = { outline = "333333", armOutline = "333333", handEdge = "333333" }
-- pinned (12x crop of axis_pinned): a ~3 px black strip of shadow down the
-- body's side where the left arm leaves it (frame-centre coordinates)
axis.parts.pinShadow = { kind = "poly", tone = "gearShadow", edgeW = 0.6,
    pts = { -16, 18.5, -13, 18.5, -12, 30.5, -15.2, 31 } }
soldierKits.axis = axis

-- ---------------------------------------------------------------------------
-- German officer (the game's "officer" sprites): the Wehrmacht kit, darker.
-- Measured on officer_idle / reload3: near-black field-grey uniform (sleeves
-- #2b302c-#343a34), the same back gear and Y-straps, and a peaked cap instead
-- of the steel helmet: a round grey crown (7.7 x 7.5 px, #474747, brightest in
-- the middle) sitting on a near-black brim that sticks out further at the front.
-- ---------------------------------------------------------------------------
local officer = copy(axis)
officer.name = "officer"
-- the cloth is near-black with strong green-grey lights (palette of the left
-- sleeve in officer_idle: rim 0a0b0a -> 1c201d -> mid 343a34 -> light 505a51),
-- so the shading runs from almost black at the rim to that light in the middle
officer.colors.uniform = "161917"
officer.colors.uniformLight = "38403a"
officer.colors.uniformMid = "2a2f2a"
officer.colors.uniformShade = "0e100e"
officer.shading = { rimDark = 0.6, coreLight = 1, light = "56615a", steps = 7 }
-- (officer_idle / reload3: a dark seam sets off the cuff even when the
-- pose has no separate cuff part.)
officer.arm.cuffSeam = true
officer.parts.cuff.tone = "uniformMid"
officer.colors.trousers = "1e221f"
officer.colors.boot = "5e5c44"
officer.colors.bootLight = "1e1e18"
-- lying down, his long tunic's skirt lies over the tops of both thighs: two
-- broad angular flaps from the belt (outlines read off a 5x crop of
-- officer_proneAim, helmet-relative), drawn as meshes (complex shapes
-- are meshes): dark cloth, lighter in the middle of each flap, a soft fold
-- line down it masked to the flap
-- (angular, not smoothed: the game's flaps have hard corners; they cover
-- only the upper thighs, the knees and boots show past them)
officer.parts.skirtL = { kind = "mesh", tone = "uniformShade", light = "uniformLight", smooth = 0,
    pts = { -5.5, -43, -18, -43, -27, -51, -30, -58, -15, -64, -5, -60 },
    shine = { -10, -45, -21, -60, 1.6, "56615a", 0.5 } }
officer.parts.skirtR = { kind = "mesh", tone = "uniformShade", light = "uniformLight", smooth = 0,
    pts = { -3, -43, -3, -62, 1, -68, 23, -58, 21, -43 },
    shine = { 8, -45, 10, -64, 1.6, "56615a", 0.5 } }
officer.legWear = { { "skirtL", 0, 0, 0 }, { "skirtR", 0, 0, 0 } }
officer.colors.helmet = "565656"
officer.colors.helmetDark = "2c2c2c"
officer.colors.helmetOutline = "000000"
officer.colors.brim = "151815"
-- (8x crop of officer_idle: broad grey crown and a blunted visor with a
-- dark lip, 14 px in front of the crown centre.)
officer.parts.helmet = { rx = 8.3, ry = 9.4, style = "peaked",
    brim = { base = 6.5, w = 7.2, tip = 14.2 } }
officer.proneEdges = nil -- black edges lying down too
soldierKits.officer = officer

-- ---------------------------------------------------------------------------
-- Waffen-SS (the game's "ss" sprites): the Wehrmacht body, poses and back
-- gear (same flap, tent roll, Y-straps, knobs: 8x crop of ss_idle beside
-- axis_idle), in an autumn camouflage smock and trousers, with a darker
-- helmet. Palettes of ss_idle / ss_proneAim (reference only):
--   cloth: orange-brown, light a46747 -> mid 774930 / 693d25 -> rim 351c0d,
--   blotches of grey-brown 674e43 and small dark grey 373737 dots; the
--   trousers the same pattern on a darker brown (472d23); helmet 453f39 ->
--   272421 at the rim.
-- ---------------------------------------------------------------------------
local ss = copy(axis)
ss.name = "ss"
-- (7x crop beside ours: the game's orange reads brighter, so the base sits
-- nearer the light end of the palette)
ss.colors.uniform = "8d5636"
ss.colors.uniformLight = "a86a49"
ss.colors.uniformMid = "6d3f24"
ss.colors.uniformShade = "4e2c18"
ss.colors.torsoOutline = "000000"
ss.colors.helmetOutline = "000000" -- (the SS helmet's edge is black, not the Wehrmacht's grey)
ss.colors.trousers = "4b3024"
ss.proneEdges = nil -- black edges lying down too
-- The SS helmet is the other way round
-- from the Wehrmacht's: near-black at the rim, lighter in the middle; the
-- default helmet puts helmetDark in the middle, so the light goes there
ss.colors.helmet = "26231f"
ss.colors.helmetDark = "4b443e"
ss.colors.camoA = "674e43"
ss.colors.camoB = "373737"
ss.shading = { rimDark = 0.45, coreLight = 1, light = "ad6d4b", steps = 6 }
ss.legShading = { rimDark = 0.3, coreLight = 1, light = "5a3a2c", steps = 5 }
-- (sleeve 11x13 px: ~5 grey-brown blotches and a few dark dots; at 7x the
-- game's are chunkier than our first try: blotches 2-4 px, dots ~2 px)
ss.camo = { seed = 7, density = 0.05, spots = { { "camoA", 5, 1.3, 2.5 }, { "camoB", 5, 0.9, 1.6 } } }
soldierKits.ss = ss

-- ---------------------------------------------------------------------------
-- Luftwaffe infantry (luft_*). The 4x crops of idle / reload3 and proneAim
-- show a navy helmet, slate-blue sleeves and trousers, a brown and green
-- smock, tan Y-straps and an olive roll with dark ribs across the pack.
-- ---------------------------------------------------------------------------
local luft = copy(axis)
luft.name = "luft"
local lc = luft.colors
lc.uniform, lc.uniformLight, lc.uniformMid, lc.uniformShade = "773f15", "966733", "835022", "38271a"
lc.torsoOutline = "000000"
lc.sleeve, lc.sleeveLight, lc.sleeveShade = "3b5665", "567b8d", "27373f"
lc.trousers, lc.boot, lc.bootLight = "486775", "67634d", "282820"
lc.helmet, lc.helmetDark, lc.helmetOutline = "26292b", "202e4c", "000000"
lc.camoSand, lc.camoGreen, lc.smockHem = "a18749", "286b3a", "696743"
lc.strapY, lc.strapLight = "916c34", "b29656"
lc.roll, lc.rollShade, lc.rollLight = "4c5731", "292e19", "6f8052"
lc.packWebbing, lc.packNub = "6c633c", "cbc4a7"
luft.camo = { seed = 23, density = 0.021, margin = 5, spots = {
    { "camoSand", 5, 2.3, 5.1 }, { "camoGreen", 4, 2.3, 4.6 },
} }
luft.shading = { rimDark = 0.4, coreLight = 1, light = "966733", steps = 5 }
luft.arm.forearmTone = "sleeve"
luft.arm.cuffSeam = true
luft.arm.forearmShading = { rimDark = 0.35, coreLight = 1, light = lc.sleeveLight, steps = 5 }
luft.arm.smockShoulder = 0.3
luft.legShading = luft.arm.forearmShading
luft.leg.camo = false
luft.parts.cuff.tone = "sleeveShade"
luft.parts.helmet = { rx = 8.4, ry = 9.5 }
luft.parts.smockRoll = { kind = "mesh", tone = "roll", light = "rollLight", smooth = 1, edgeW = 1.5,
    pts = { -16, 2.8, -17, -1.5, -13.7, -5, 12.2, -5, 16.5, -2.5, 17, 1.7, 13.4, 4.1, -11.7, 4.5 } }
luft.parts.rollLoop = { kind = "curve", w = 1.5, edge = 1, tone = "packWebbing", shine = "strapLight",
    pts = { 0, -3.7, 0.8, 0.3, -0.2, 4 } }
luft.parts.rollCatch = { kind = "dot", rx = 1.25, grow = 0, tone = "packNub", shine = "eeeeee", edgeW = 0.9 }
local roll = {
    { "smockRoll", 0, -18.4, 2 }, { "rollLoop", -11.5, -18.7, 4 }, { "rollLoop", -6.2, -18.6, 1 },
    { "rollLoop", 7.5, -18.2, 1 }, { "rollLoop", 12, -18.2, -3 },
}
luft.body = {
    { "gearShadow", -1, -15.4, 0 }, { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 },
    { "tentRoll", 6.5, -23.5, 16 }, { "breadBag", -12.9, -18.1, 36 }, { "rollCatch", -14.3, -20.1, 0 },
}
luft.proneBody = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 }, { "breadBag", 14.5, -33, 5 },
    { "tentRoll", -2, -35.5, -13 },
}
for _, part in ipairs(roll) do
    luft.body[#luft.body + 1] = part
    luft.proneBody[#luft.proneBody + 1] = part
end
luft.crouchGear = {
    { "spadeBlade", -7.5, -36, -27 }, { "spadeHandle", -3, -43.5, -39 },
    { "breadBag", 14.5, -34, 0 }, { "tentRoll", -4, -35, -12 },
    { "gasCan", 12.5, -43, 0 }, { "gasCanLid", 13.9, -47, 0 },
}
for _, part in ipairs(roll) do
    luft.crouchGear[#luft.crouchGear + 1] = { part[1], part[2], part[3] - 8.5, part[4] }
end
luft.parts.smockSkirtL = { kind = "mesh", tone = "uniform", edgeW = 1.4, camo = { -29, -67, -3, -41 },
    pts = { -6, -41, -20, -42, -27, -51, -29, -63, -18, -67, -11, -61, -4, -49 } }
luft.parts.smockSkirtR = { kind = "mesh", tone = "uniform", edgeW = 1.4, camo = { -4, -65, 25, -42 },
    pts = { -4, -42, -3, -55, 1, -63, 19, -65, 25, -57, 21, -45, 11, -42 } }
luft.legWear = { { "smockSkirtL", 0, 0, 0 }, { "smockSkirtR", 0, 0, 0 } }
-- (luft_attack2 / unjam2 include the swing arc and flying rounds.)
luft.parts.swing = { kind = "poly", tone = "ffffff", noEdge = true,
    pts = { 25, -22, 32, -15, 37, -7, 41, 3, 42, 15, 37, 26, 29, 35, 19, 40,
        1, 36, 12, 31, 23, 25, 29, 17, 32, 8, 32, -2, 29, -13 } }
luft.parts.jamTrail = { kind = "poly", tone = "c8fa42", noEdge = true,
    pts = { 0, 0, 4, 2, 13, 11, 16, 15, 15, 18, 13, 18, 9, 15, 4, 8 } }
luft.parts.jamCase = { kind = "poly", tone = "ddff73", noEdge = true,
    pts = { -2.4, -2, 2.1, -2.2, 2.5, 2, -2, 2.4 } }
luft.proneEdges = nil
soldierKits.luft = luft

-- Volkssturm (volks_idle / proneAim): grey felt hat, brown civilian coat and
-- trousers, a plain sleeve band and one olive satchel.
local volks = copy(axis)
volks.name = "volks"
local vc = volks.colors
vc.outline, vc.armOutline, vc.handEdge = "33312e", "33312e", "33312e"
vc.uniform, vc.uniformLight, vc.uniformMid, vc.uniformShade = "524438", "89745c", "685747", "42382d"
vc.helmetOutline, vc.helmet, vc.helmetDark = "373533", "77736e", "484542"
vc.hatBrim, vc.hatBand = "888381", "514d49"
vc.armband, vc.armbandShade = "b8231c", "6c201b"
vc.trousers, vc.boot, vc.bootLight = "775338", "34352a", "6a6956"
vc.satchel, vc.satchelFlap, vc.satchelStrap = "4b4d29", "61613b", "5d5538"
vc.coatBelt, vc.shirt, vc.tie = "514433", "e4dfbb", "363725"
volks.shading = { rimDark = 0.37, coreLight = 0.8, light = vc.uniformLight, steps = 6 }
volks.legShading = { rimDark = 0.29, coreLight = 0.8, light = "8d674b", steps = 6 }
volks.leg.gaiter, volks.leg.footLen, volks.leg.heelOnShin = 0.8, 9, nil
volks.arm.cuffSeam = true
-- The sleeve band stays with the same arm when the back gear is mirrored.
volks.arm.bandSide = "right"
volks.parts.helmet = { rx = 8.2, ry = 10.4, style = "felt" }
volks.parts.lowerBack.ry = 14
volks.parts.satchel = { kind = "band", rx = 9.1, ry = 4.5, round = 2.1, grow = 0, tone = "satchel" }
volks.parts.satchelFlap = { kind = "band", rx = 7.5, ry = 1.8, round = 1.1, grow = 0, tone = "satchelFlap" }
volks.parts.satchelCatch = { kind = "dot", rx = 1.45, grow = 0, tone = "coatBelt", shine = "959287", edgeW = 1.1 }
volks.parts.crossStrap = { kind = "curve", w = 2, edge = 1.1, tone = "satchelStrap", shine = "satchelFlap",
    pts = { -15.5, -32, -4, -25.5, 9.8, -13 } }
volks.parts.coatBelt = { kind = "band", rx = 16, ry = 1.2, round = 0.5, tone = "coatBelt", grow = 0 }
volks.parts.coatLoop = { kind = "band", rx = 1.4, ry = 2.9, round = 0.4, tone = "uniformMid", grow = 0 }
volks.body = {
    { "satchel", 11, -19.5, 13 }, { "satchelFlap", 11.3, -20.8, 13 }, { "satchelCatch", 12.5, -19, 0 },
}
volks.proneBody = {
    { "satchel", -18, -37, -53 }, { "satchelFlap", -18.8, -37.8, -53 },
    { "crossStrap", 0, 0, 0 },
}
volks.crouchBody = { { "crossStrap", 0, 0, 0 } }
volks.crouchGear = {
    { "satchel", -14.5, -38, -23, rx = 9.5, ry = 8.7 }, { "satchelFlap", -16, -42.5, -23 },
    { "satchelCatch", -13.5, -38.5, 0 }, { "gasCanLid", 14, -43.5, 0 }, { "gasCan", 14, -37.5, 0 },
}
-- (volks_proneAim: the coat skirt is split into two broad angular tails.)
volks.parts.coatTailL = { kind = "mesh", tone = "uniformShade", light = "uniformLight", edgeW = 1.5,
    pts = { -7, -40, -18, -38, -26, -48, -28, -56, -18, -61, -6, -55, -1, -46 },
    shine = { -20, -55, -14, -44, 1.3, "42382d", 0.65 } }
volks.parts.coatTailR = { kind = "mesh", tone = "uniformShade", light = "uniformLight", edgeW = 1.5,
    pts = { 1, -40, -2, -45, 0, -59, 18, -61, 20, -54, 25, -47, 20, -40 },
    shine = { 13, -55, 16, -44, 1.3, "42382d", 0.65 } }
volks.legWear = { { "coatTailL", 0, 0, 0 }, { "coatTailR", 0, 0, 0 },
    { "coatBelt", 0, -40, 0 }, { "coatLoop", -8, -40, 0 }, { "coatLoop", 9, -40, 0 } }
volks.parts.swing, volks.parts.jamTrail, volks.parts.jamCase = luft.parts.swing, luft.parts.jamTrail, luft.parts.jamCase
volks.proneEdges = nil
soldierKits.volks = volks

-- Feldgendarmerie (feld_idle / proneAim, 4x crops): pale steel helmet,
-- green greatcoat, dark shoulder boards and a curved belt of small fittings.
local feld = copy(axis)
feld.name = "feld"
local fc = feld.colors
fc.torsoOutline = "080e09"
fc.uniform, fc.uniformLight, fc.uniformMid, fc.uniformShade = "334f37", "5c785f", "416049", "243b29"
fc.helmet, fc.helmetDark, fc.helmetOutline = "45463c", "b2ad92", "10130f"
fc.armband, fc.armbandShade = "e32620", "751b18"
fc.belt, fc.webbing, fc.bag, fc.bagLight = "18251a", "405e44", "645533", "88774b"
fc.tin, fc.trinket, fc.leatherTab = "92938a", "6c4c34", "72433a"
fc.roll, fc.rollLight, fc.rollShade = "697749", "8c9861", "303b28"
feld.shading = { rimDark = 0.38, coreLight = 1, light = fc.uniformLight, steps = 6 }
feld.legShading = { rimDark = 0.28, coreLight = 0.7, light = "a9a6a0", steps = 5 }
feld.proneEdges = nil
feld.arm.cuffSeam = true
feld.arm.bandSide, feld.arm.bandHalfWidth = "right", 3.5
feld.parts.cuff.tone = "uniformShade"
feld.parts.helmet = { rx = 7.9, ry = 9.3 }

feld.parts.rearBelt = { kind = "mesh", tone = "belt", light = "uniformShade", edgeW = 1.55,
    pts = { -25, -12.5, -22, -20, -15.5, -24.5, -7.5, -27.5, 6, -27,
        14.5, -24.5, 21, -20, 25, -13, 20, -12, 13, -17, 6, -19.5, -7, -19.5,
        -15.5, -17.5, -21, -12 } }
feld.parts.beltKeeper = { kind = "band", rx = 1.65, ry = 2.9, round = 0.5, grow = 0, tone = "webbing", edgeW = 1.1 }
feld.parts.leatherTab = { kind = "band", rx = 1.5, ry = 2.5, round = 0.35, grow = 0, tone = "leatherTab", edgeW = 1.1 }
feld.parts.beltStud = { kind = "band", rx = 2.8, ry = 1.45, round = 0.7, grow = 0, tone = "tin", edgeW = 1.15 }
feld.parts.strapBoard = { kind = "band", rx = 5.7, ry = 1.9, round = 0.55, grow = 0, tone = "webbing", edgeW = 1.25 }
local boards = {
    { "strapBoard", -14, -6.5, -5 }, { "strapBoard", 14, -6.5, 5 },
    { "beltStud", -18.5, -6.7, 86 }, { "beltStud", 18.5, -6.7, 94 },
}
feld.body = {
    { "rearBelt", 0, 0, 0 }, { "knobBrown", -23, -15.6, 0 }, { "knobSteel", -21, -19, 0 },
    { "beltKeeper", -13.5, -21.5, -27 }, { "beltKeeper", -8, -23, -13 },
    { "beltStud", -2, -25, -3 }, { "beltKeeper", 6.5, -23.3, 14 },
    { "knobBrown", 10, -24.5, 0 }, { "beltKeeper", 14.5, -21.6, 31 },
    { "leatherTab", 20.5, -16.7, 60 },
}
for _, item in ipairs(boards) do feld.body[#feld.body + 1] = item end

-- (feld_proneAim / pinned / pinCover: two tan pouches behind a green pack
-- with a small silver latch; angular coat skirts frame the grey knees.)
feld.parts.lowerBack.ry = 15
feld.parts.fieldPouch = { kind = "mesh", tone = "bag", light = "bagLight", edgeW = 1.55,
    pts = { -7.5, -9, 6.5, -9, 7.5, -6, 7, 8, -6, 9, -7.5, 6 } }
feld.parts.fieldPack = { kind = "band", rx = 13.3, ry = 6.25, round = 1.2, grow = 0, tone = "roll", edgeW = 1.8 }
feld.parts.fieldFlap = { kind = "mesh", tone = "webbing", light = "uniformLight", edgeW = 1.1,
    pts = { -12, -5, 11, -5.5, 12, -0.5, 0.5, 2.3, -11.5, 0.7 } }
feld.parts.fieldLatch = { kind = "band", rx = 2.2, ry = 1.9, round = 0.6, grow = 0, tone = "tin", edgeW = 1.2 }
feld.proneBody = {
    { "fieldPouch", -13.1, -36, -11 }, { "fieldPouch", 13.4, -39.5, 8 },
    { "fieldPack", 0.7, -33.9, -7 }, { "fieldFlap", 0.7, -33.9, -7 },
    { "fieldLatch", 1.5, -34.6, -7 }, { "fieldLatch", -12.5, -33, 0 },
}
feld.crouchBody = {}
feld.crouchGear = {
    { "gasCan", 17.8, -38.5, 0 }, { "gasCanLid", 20.5, -46.5, 0 },
    { "fieldPouch", -13.3, -32.5, -12 }, { "fieldPouch", 10, -32, 22 },
    { "fieldPack", -1, -25, 7 }, { "fieldFlap", -1, -25, 7 }, { "fieldLatch", -1.5, -25, 7 },
}
feld.parts.coatSkirtL = { kind = "mesh", tone = "uniformShade", light = "uniformLight", edgeW = 1.55,
    pts = { -4, -40, -16, -41, -23, -48, -32, -58, -26, -62, -11, -67, -6, -59 },
    shine = { -21, -49, -10, -55, 1.6, "18291c", 0.9 } }
feld.parts.coatSkirtR = { kind = "mesh", tone = "uniformShade", light = "uniformLight", edgeW = 1.55,
    pts = { 1, -42, 0, -61, 6, -67, 17, -65, 29, -65, 23, -58, 17, -50, 16, -43 },
    shine = { 8, -59, 18, -56, 1.6, "18291c", 0.9 } }
feld.legWear = { { "coatSkirtL", 1.5, 0, 0 }, { "coatSkirtR", 0, 0, 0 } }
feld.parts.swing = copy(luft.parts.swing)
feld.parts.jamTrail = copy(luft.parts.jamTrail)
feld.parts.jamCase = copy(luft.parts.jamCase)
soldierKits.feld = feld

-- Jäger (jager_idle / proneAim, 5x crops): sand jacket, dark peaked cap,
-- olive roll, stone-grey trousers and short boots with green gaiters.
local jager = copy(axis)
jager.name = "jager"
local jc = jager.colors
jc.uniform, jc.uniformLight, jc.uniformMid, jc.uniformShade = "9b844c", "c9ad69", "a68d50", "6d5b32"
jc.torsoOutline = "1b190f"
jc.strapY, jc.strapLight = "927137", "c1a05a"
jc.helmet, jc.helmetDark, jc.helmetOutline, jc.brim = "45433f", "242429", "0c0c0d", "262522"
jc.roll, jc.rollShade, jc.rollLight = "91a46a", "344126", "adb97a"
jc.bag, jc.bagLight, jc.breadBag = "5e5636", "7b6f4b", "8e765a"
jc.trousers, jc.gaiter, jc.boot, jc.bootLight = "777471", "486349", "68634e", "29271d"
jc.gaiterStrap = "222a1e"
jc.pouch, jc.belt = "8c9454", "28291a"
jager.shading = { rimDark = 0.36, coreLight = 1, light = jc.uniformLight, steps = 6 }
jager.legShading = { rimDark = 0.28, coreLight = 0.8, light = "a7a3a0", steps = 5 }
jager.parts.helmet = { rx = 7.4, ry = 8.7, style = "peaked",
    brim = { base = 7.1, w = 6.9, tip = 13.2 } }
jager.arm.cuffSeam = true
jager.leg.gaiter, jager.leg.gaiterDown = 0.53, 0.56
jager.leg.hipR, jager.leg.kneeR = 9.5, 8.1
jager.leg.gaiterShading = { rimDark = 0.32, coreLight = 0.75, light = "759174", steps = 5 }
jager.leg.footLen, jager.leg.heelOnShin = 9.6, nil
jager.parts.yStrapL.pts = { -1.8, -17.1, -14.9, -11.3, -15.5, 2.5 }
jager.parts.yStrapR.pts = { 1.8, -17.1, 14.9, -11.3, 15.5, 2.5 }
jager.parts.yStrapL.w, jager.parts.yStrapR.w = 2.0, 2.0
jager.parts.tentRoll.rx, jager.parts.tentRoll.ry = 10.2, 3.2
jager.parts.tentRoll.stripeW = 1.35
jager.parts.packY = { kind = "curve", w = 1.65, edge = 1, tone = "strapY",
    pts = { -13, -16, -4, -22, -3, -44 } }
jager.parts.packYR = { kind = "curve", w = 1.65, edge = 1, tone = "strapY",
    pts = { 13.5, -15, 5, -19.5, -3, -27 } }

-- (jager_proneAim / pinCover: diagonal olive roll, side bread bag and
-- exposed Y-straps. The spade lies across the belt when prone.)
jager.proneBody = {
    { "packY", 0, 0, 0 }, { "packYR", 0, 0, 0 },
    { "beltBand", 0, -43.1, -2 }, { "breadBag", 14.9, -32.9, 5, rx = 4.2, ry = 7.8 },
    { "tentRoll", -5.2, -33.4, -18 }, { "spadeHandle", -19.4, -47, 53, rx = 8.4 },
    { "spadeBlade", -11.5, -42.5, 18, rx = 6, ry = 3.4 },
}
jager.crouchBody = { { "packY", 0, 0, 0 }, { "packYR", 0, 0, 0 } }
jager.crouchGear = {
    { "spadeBlade", -13.5, -41, -38 }, { "spadeHandle", -5.5, -45.7, -38 },
    { "breadBag", 12.4, -34.5, 2, rx = 4.5, ry = 8.5 },
    { "gasCan", 14.2, -45.5, 10, rx = 5.7, ry = 5.9 }, { "gasCanLid", 16.4, -51, 0, rx = 4.4 },
    { "tentRoll", -5.7, -34.4, -17 },
}
jager.parts.swing = copy(luft.parts.swing)
jager.parts.jamTrail = copy(luft.parts.jamTrail)
jager.parts.jamCase = copy(luft.parts.jamCase)
soldierKits.jager = jager

-- Fallschirmjäger (fj_idle / proneAim): olive helmet and dark trousers,
-- green splinter camouflage on a grey-tan smock, and yellow webbing.
local fj = copy(axis)
fj.name = "fj"
local fjc = fj.colors
fjc.uniform, fjc.uniformLight, fjc.uniformShade = "6e6956", "a49b7c", "403c33"
fjc.helmet, fjc.helmetDark, fjc.helmetOutline = "1c2417", "879b66", "0b1009"
fjc.strapY, fjc.strapLight = "a69208", "d0bb2e"
fjc.camoGreen, fjc.camoOlive, fjc.camoBrown = "268743", "3b6541", "5e503c"
fjc.trousers, fjc.boot, fjc.bootLight = "303825", "5c5946", "1b1b18"
fjc.pouch, fjc.belt = "7a7028", "24231a"
fj.camo = { seed = 42, density = 0.051, spots = {
    { "camoGreen", 4, 1.5, 2.5 }, { "camoOlive", 2, 1.1, 1.9 }, { "camoBrown", 4, 1.2, 2.4 },
} }
fj.shading = { rimDark = 0.4, coreLight = 0.77, light = fjc.uniformLight, steps = 6 }
fj.legShading = { rimDark = 0.42, coreLight = 0.84, light = "626e4c", steps = 5 }
fj.leg.camo, fj.leg.angularTrousers = false, true
fj.proneEdges = nil
fj.arm.cuffSeam = true
fj.parts.helmet = { rx = 8.5, ry = 9.7 }
fj.parts.tentRoll.rx, fj.parts.tentRoll.ry = 10.8, 3.8
fj.parts.smockSkirtL = copy(luft.parts.smockSkirtL)
fj.parts.smockSkirtR = copy(luft.parts.smockSkirtR)
fj.legWear = copy(luft.legWear)
fj.parts.swing = copy(luft.parts.swing)
fj.parts.jamTrail = copy(luft.parts.jamTrail)
fj.parts.jamCase = copy(luft.parts.jamCase)

-- Small shovel strapped diagonally above the pack in the prone ground frames.
local groundSpade = {
    { "spadeHandle", -15, -52, 49 }, { "spadeBlade", -7.5, -41.5, 49 },
}
fj.proneGear = copy(groundSpade)
soldierKits.fj = fj

-- Volksgrenadier (vg_idle / proneAim): dark steel helmet, olive coat with
-- wide pale green sleeves and split tails, and stone grey trousers.
local vg = copy(axis)
vg.name = "vg"
local vgc = vg.colors
vgc.uniform, vgc.uniformLight, vgc.uniformShade = "515437", "787f51", "38352a"
vgc.sleeve, vgc.sleeveLight, vgc.sleeveShade = "748269", "b3c5a1", "434c3e"
vgc.helmet, vgc.helmetDark, vgc.helmetOutline = "505d53", "090e0c", "232923"
vgc.strapY, vgc.strapLight = "715b2f", "a7894c"
vgc.trousers, vgc.boot, vgc.bootLight = "858581", "66634d", "1c1d16"
vgc.pouch, vgc.belt = "4a6144", "2c271e"
vg.shading = { rimDark = 0.45, coreLight = 0.76, light = vgc.uniformLight, steps = 6 }
vg.legShading = { rimDark = 0.3, coreLight = 0.77, light = "a9a8a4", steps = 5 }
vg.leg.angularTrousers = true
vg.proneEdges = nil
vg.arm.forearmTone, vg.arm.smockShoulder, vg.arm.cuffSeam = "sleeve", 0.59, true
vg.arm.forearmShading = { rimDark = 0.34, coreLight = 0.95, light = vgc.sleeveLight, steps = 6 }
vg.parts.helmet = { rx = 9.3, ry = 10.8 }
vg.parts.cuff.tone = "sleeveShade"
vg.parts.coatTailL = copy(volks.parts.coatTailL)
vg.parts.coatTailR = copy(volks.parts.coatTailR)
for _, tail in ipairs({ vg.parts.coatTailL, vg.parts.coatTailR }) do
    tail.tone, tail.light, tail.shine = "sleeveShade", "sleeveLight", nil
    tail.cy = -56
end
vg.legWear = { { "coatTailL", 0, 0, 0 }, { "coatTailR", 0, 0, 0 } }
vg.proneGear = copy(groundSpade)
vg.parts.swing = copy(luft.parts.swing)
vg.parts.jamTrail = copy(luft.parts.jamTrail)
vg.parts.jamCase = copy(luft.parts.jamCase)
soldierKits.vg = vg

-- Brandenburg (frie_idle / proneAim): dark green helmet and trousers,
-- mottled khaki sleeves, crossed webbing on a square pack, and a belt of
-- brass cartridges against its lower edge in the ground poses.
local frie = copy(axis)
frie.name = "frie"
local bc = frie.colors
bc.uniform, bc.uniformLight, bc.uniformShade = "554a3e", "99846b", "392f2b"
bc.helmet, bc.helmetDark, bc.helmetOutline = "0b120d", "354436", "060907"
bc.camoKhaki, bc.camoBrown = "93825a", "65564d"
bc.strapY, bc.strapLight, bc.crossWebbing = "806935", "ac935a", "5a6349"
bc.bag, bc.bagLight, bc.bagFold = "61502c", "8e773e", "3f3522"
bc.trousers, bc.boot, bc.bootLight = "222f25", "353938", "121618"
bc.trouserStrap = "806e4e"
bc.ammoBelt, bc.ammoBrass = "b09a27", "e4cd50"
bc.pouch, bc.belt = "4a4930", "2d2517"
frie.camo = { seed = 31, density = 0.052, spots = {
    { "camoKhaki", 5, 1.2, 2.7 }, { "camoBrown", 5, 0.8, 2.05 },
} }
frie.shading = { rimDark = 0.4, coreLight = 0.91, light = bc.uniformLight, steps = 6 }
frie.legShading = { rimDark = 0.37, coreLight = 0.83, light = "455646", steps = 5 }
frie.leg.camo, frie.leg.angularTrousers = false, true
frie.proneEdges = nil
frie.arm.cuffSeam = true
frie.parts.helmet = { rx = 8.7, ry = 9.9 }
frie.parts.seat = { kind = "mesh", tone = "trousers", light = "36483b", edgeW = 0,
    cx = 4, cy = -51,
    pts = { -25, -51, -17, -53, -8, -48, -4, -49, -1, -54, 5, -57,
        14, -57, 22, -54, 22, -44, 18, -36, 8, -33, -11, -33, -20, -40 } }
frie.parts.waistBelt = { kind = "band", rx = 18.4, ry = 2.5, grow = 0, round = 1.2, tone = "belt" }
frie.parts.pack = { kind = "mesh", tone = "bag", light = "bagLight", edgeW = 1.8,
    pts = { -12.4, -8, 11.7, -8.4, 13.2, -2, 12, 7.4, -11.9, 7.8, -13, 0 } }
frie.parts.packPocket = { kind = "mesh", tone = "bagFold", light = "bagLight", edgeW = 1.35,
    pts = { -4.2, -7, 4, -6.5, 4.6, 6.9, -4, 6.5 } }
frie.parts.packStrapL = { kind = "curve", w = 2.2, edge = 1, tone = "crossWebbing",
    pts = { -11.4, -5.7, 0, 1, 11.1, 6.8 } }
frie.parts.packStrapR = { kind = "curve", w = 2.2, edge = 1, tone = "crossWebbing",
    pts = { 10.4, -5.6, -0.7, 0.5, -10.8, 6.9 } }
frie.parts.ammoBelt = { kind = "curve", w = 4, edge = 0.95, tone = "ammoBelt", shine = "ammoBrass",
    pts = { -17.3, -17.3, -9.1, -30, 8.7, -30.8, 18, -18.4 } }
frie.body = {
    { "gearShadow", -1, -15.4, 0 }, { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 },
    { "haversack", 0, -27, 0 }, { "pack", 0, -21.5, 0 },
    { "packPocket", -15, -21.4, 4 }, { "packPocket", 15, -21.4, -4 },
    { "packStrapL", 0, -21.5, 0 }, { "packStrapR", 0, -21.5, 0 },
    { "knobSteel", -17.1, -21, 0 }, { "knobBrown", 17.2, -21, 0 },
}
frie.proneBody = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 },
    { "breadBag", 17.5, -35.5, 0 }, { "haversack", -1, -32, 0 }, { "pack", 0, -22.5, 0 },
    { "packStrapL", 0, -22.5, 0 }, { "packStrapR", 0, -22.5, 0 },
    { "packPocket", 9.2, -35.5, 16 }, { "knobBrown", 11, -34.4, 0 },
}
frie.proneGear = copy(groundSpade)
frie.proneGear[#frie.proneGear + 1] = { "ammoBelt", 0, 0, 0 }
frie.crouchBody = copy(frie.proneBody)
frie.crouchGear = {
    { "spadeBlade", -8.5, -43, -39 }, { "spadeHandle", 5.5, -51.5, -39 },
    { "gasCan", 19.5, -43, 0 }, { "gasCanLid", 18, -51.5, 0 }, { "ammoBelt", 0, 1, 0 },
}
frie.parts.swing = copy(luft.parts.swing)
frie.parts.jamTrail = copy(luft.parts.jamTrail)
frie.parts.jamCase = copy(luft.parts.jamCase)
soldierKits.frie = frie

-- ---------------------------------------------------------------------------
-- Commando (our own design; the game draws commandos with the rifleman's
-- sprites). The brief, from Mud and Blood 2: darker clothing, a
-- backpack, a red beret. Same body and poses as the US kit; what changes:
--   dark green-brown battledress, a red beret pulled down to his right with a
--   brass badge, and a big khaki rucksack in place of the flat pack.
-- ---------------------------------------------------------------------------
local commando = copy(soldierKits.allied)
commando.name = "commando"
commando.colors.uniform = "4c5140"
commando.colors.uniformLight = "666c55"
commando.colors.uniformMid = "565b47"
commando.colors.uniformShade = "3a3e30"
commando.colors.trousers = "3d4232"
commando.colors.gaiter = "85826a"
commando.colors.boot = "35302a"
-- (dark red, maroon; the MnB2 rework's vector sprite fills it #660000)
commando.colors.beret = "660000"
commando.colors.beretDark = "420000"
commando.colors.beretLight = "862020"
commando.colors.hair = "3a2a1c"
commando.colors.badge = "d9b452"
commando.colors.helmetOutline = "333333"
-- (the rucksack is green, and big)
-- (second screenshot: round bulging pouches; the rework's vector sprite fills
-- the big pack mass dark olive #666633)
commando.colors.pack = "666633"
commando.colors.packDark = "4f4f27"
commando.colors.packLight = "7d7d45"
-- the head is smaller than a helmet (no steel shell), the beret a flat disc
-- shifted to his right and a little back
commando.parts.helmet = { rx = 7.4, ry = 8.4, style = "beret",
    -- (not a helmet shape) a soft rounded box,
    -- wider than long, pulled over to his right, tipped a few degrees
    -- (third screenshot: the beret is big, most of the head, softer corners;
    -- the zoomed vector shot, which is his firing frame, body turned: very
    -- rounded; in head space it lies sideways, wider than long, with the
    -- badge on the front of the head, and has some volume in the top-down
    -- view, next to the other kits' helmets)
    beret = { dx = 0.9, dy = -0.4, w = 20.5, h = 16, round = 7.1, angle = 6, badge = { -1.6, 6.7 } } }
-- the rucksack: a tall box on his back with a flap and two side pockets
-- (zoomed vector shot: not a box but a lumpy cluster of round olive pouches
-- round the back, each with its own thick edge, lit a little greener on top,
-- and a small pale-green cap on one of them)
commando.colors.packLight = "73884f"
commando.colors.cap = "b8d8a8"
commando.parts.ruck = { rx = 12, ry = 7, tone = "pack", grow = 0.3 }
commando.parts.ruckPocket = { rx = 4.6, ry = 4.8, tone = "pack", grow = 0 }
commando.parts.ruckPouch = { rx = 4.2, ry = 3.8, tone = "packLight", grow = 0 }
commando.parts.ruckCap = { kind = "dot", rx = 1.3, tone = "cap", grow = 0, edgeW = 1.2 }
commando.body = {
    { "strap", -12.4, -6.8, 90 },
    { "strap", 11.0, -6.7, 90 },
    { "ruckPocket", -14, -18.5, 0 },
    { "ruckPocket", 14, -18.5, 0 },
    { "ruckPouch", -8, -27.5, -15 },
    { "ruckPouch", 8, -27.5, 15 },
    { "ruck", 0, -21.5, 0 },
    { "ruckCap", -15, -16.5, 0 },
}
soldierKits.commando = commando

-- ---------------------------------------------------------------------------
-- Sarge (the game's "sarge" sprites; grunts are drawn with the same ones,
-- main.lua loads every grunt_* from sarge_*). The US rifleman's body and
-- poses; the look, measured on 8-9x crops and palettes of sarge_idle /
-- reload3 / proneAim (reference only):
--   black edges everywhere; a deep green uniform with dark rims; sleeves
--   rolled above the elbow (bare skin forearms); an olive helmet, dark at the
--   back and bright toward the front; on his back a wide olive blanket roll
--   with ribs, olive braces curving down beside the helmet, a grey rivet at
--   each end of the roll; dark trousers and tall dark boots (no gaiters).
-- ---------------------------------------------------------------------------
local sarge = copy(soldierKits.allied)
sarge.name = "sarge"
sarge.ow = 2.8
sarge.colors = {
    outline = "000000", armOutline = "000000", helmetOutline = "000000",
    -- (the sarge's fists are dark; palettes: black in reload8 and the
    -- melee frames, but the fists on the rifle stay #333333: kit.greyHands)
    handOutline = "000000", handEdge = "000000", greyHand = "333333",
    -- (sleeve palette: rim 132a15 -> 1c411f -> mid 255729 -> light 2c6931)
    uniform = "255729", uniformLight = "2f7234", uniformMid = "28612d", uniformShade = "163118",
    skin = "ffcc99", skinShade = "997f66",
    -- the default helmet puts helmetDark in a spot toward the front; the
    -- sarge's is the other way round (bright front, dark back), so the
    -- bright olive goes there
    helmet = "302e16", helmetDark = "7d7320",
    roll = "343013", rollLight = "81771f", rollShade = "46451a",
    strapO = "675f1d", strapLight = "877c22", tin = "a2a2a0",
    -- prone: dark olive trousers, tall dark boots, olive belt kit
    trousers = "2c3a18", boot = "4e4c3d", bootLight = "1d1d17", sole = "333333",
    pouch = "4d4715", belt = "28250a", gear = "5f581c", gearShade = "4a4519",
}
sarge.shading = { rimDark = 0.66, coreLight = 1, light = "2c6a31", steps = 8 }
-- (sarge_proneAim trousers: 263612 -> 2c3a18 -> 323e1e, dark olive, barely lit)
sarge.legShading = { rimDark = 0.3, coreLight = 1, light = "3a4722", steps = 5 }
sarge.leg = copy(axis.leg) -- tall boots: no gaiter colour, so drawLeg draws a shaft
sarge.leg.hipR, sarge.leg.kneeR = 9, 7.5 -- but not the German's wide trousers
sarge.leg.footLen, sarge.leg.footW = 7.8, 3.4 -- nor his long jackboot foot
sarge.leg.heelL, sarge.leg.heelW, sarge.leg.heelOnShin = nil, nil, nil
sarge.arm.bare = true
sarge.greyHands = { fistDiag = true, fistSide = true, fistStack = true, fistBino = true, grip = true }
sarge.arm.sleeve = 0.55 -- (reload3: the sleeve ends well above the elbow)
sarge.parts.cuff = { hidden = true }
sarge.parts.helmet = { rx = 8.6, ry = 10.2 }
-- (luminance dump of sarge_idle, helmet centre 53.5, 48: everything below is
-- helmet-relative) one olive brace each side, nearly upright at x = +-14.5,
-- from the dark band under the roll (y -14) down beside the helmet
sarge.parts.brace = { kind = "curve", w = 2.2, edge = 1.3, tone = "strapO", shine = "strapLight",
    pts = { -13.6, -15, -15.4, -7, -14.4, 1 } }
sarge.parts.braceR = { kind = "curve", w = 2.2, edge = 1.3, tone = "strapO", shine = "strapLight",
    pts = { 13.6, -15, 15.4, -7, 14.4, 1 } }
-- In sarge_idle the olive fabric occupies about 25 x 8 px between the canteens.
-- Two webbing straps divide it into a lit middle and two smaller ends.
sarge.parts.roll = { kind = "mesh", tone = "roll", light = "rollLight", smooth = 2, edgeW = 2,
    cx = 0, cy = -20.6,
    pts = { -13, -18, -12.5, -22, -10, -24.5, -4, -25, 5, -25, 10, -24.2,
        13, -21.5, 13, -17.6, 7, -16.8, -6, -17.1 } }
sarge.parts.rollStrap = { kind = "curve", w = 1.8, edge = 1.25, tone = "rollShade", shine = "5e5d20",
    pts = { 0.9, -24.4, -0.7, -21.3, -0.9, -17.4 } }
sarge.parts.canteenCover = { kind = "ellipse", rx = 2.35, ry = 5, grow = 0, tone = "141610", flat = true }
sarge.parts.canteenTab = { kind = "poly", noEdge = true, tone = "706b2a",
    pts = { -1.6, 0, -0.9, -0.65, 1.4, -0.6, 1.45, 0.45, -0.95, 0.7 } }
sarge.parts.rivet = { kind = "dot", rx = 1.4, tone = "tin", shine = "eeeeee", grow = 0, edgeW = 1.6 }
sarge.body = {
    { "brace", 0, 0, 0 },
    { "braceR", 0, 0, 0 },
    { "canteenCover", -17.5, -17, 50 }, { "canteenCover", 16.5, -16, -42 },
    { "canteenTab", -15.4, -19.5, 32 }, { "canteenTab", -20, -14.9, 32 },
    { "canteenTab", 14.4, -18.4, -42 }, { "canteenTab", 18.6, -13.6, -42 },
    { "roll", 0, 0, 0 },
    { "rollStrap", -6.4, 0, 0 }, { "rollStrap", 6.6, 0.1, 0 },
    { "rivet", -17.5, -17, 0 }, { "rivet", 16.5, -16, 0 },
}
-- lying down (3x crops of sarge_proneAim / pinned): a spade strapped down
-- his back, its dark grey blade just behind the helmet and the wooden handle
-- running up the spine to a small metal cap
sarge.colors.blade = "3a3a3a"
sarge.colors.bladeLight = "6a6c6b"
sarge.colors.wood = "6b4a2a"
sarge.parts.spadeHandle = { kind = "curve", w = 2, edge = 1.2, tone = "wood", pts = { -2, -24, -1.5, -36, -1, -48 } }
sarge.parts.spadeBlade = { kind = "mesh", tone = "blade", light = "bladeLight", smooth = 2,
    pts = { -4.5, -30, 0.5, -30, 4, -24, 4.8, -14, 2, -7, -2, -5, -6, -7, -8.8, -14, -8, -24 } }
sarge.parts.spadeCap = { kind = "dot", rx = 1.2, tone = "tin", grow = 0, edgeW = 1.2 }
sarge.proneGear = {
    { "spadeHandle", 0, 0, 0 },
    { "spadeCap", -1, -48.5, 0 },
    { "spadeBlade", 0, 0, 0 },
}
soldierKits.sarge = sarge

-- ---------------------------------------------------------------------------
-- How each kit is dressed in the front-view dead body (script_dead.lua;
-- 4x / 8x crops of allied / axis / sarge / ss / officer_dead). The colours
-- come from the kit; this says which pieces he wears.
-- ---------------------------------------------------------------------------
soldierKits.allied.dead = { hair = "2a2420", belt = "pouches", boots = "gaiters" }
-- (no game frame: the commando keeps his beret)
soldierKits.commando.dead = { beret = "660000", belt = "pouches", boots = "gaiters" }
-- sleeves rolled to the elbow, light braces, a torn trouser knee
soldierKits.sarge.dead = { hair = "1c1a16", hairShine = "505052", belt = "pouches", boots = "tall", bareForearms = true, tear = true,
    straps = "c2b58a", pouch = "b8a77a", edge = "000000", boot = "4b4e4d" } -- (sarge_dead boots: grey, #484b4a)
-- ochre Y-straps over two stacks of ammo pouches, jackboots
soldierKits.axis.dead = { hair = "2a2420", blond = "c8a840", belt = "ammo", boots = "tall", straps = "b08a3a",
    edge = "000000", hairEdge = "333333" }
soldierKits.ss.dead = { hair = "2a2420", blond = "c8a840", belt = "waist", boots = "tall", straps = "525052",
    edge = "000000", camoScale = 1.7 }
-- the peaked cap and the long coat
soldierKits.officer.dead = { cap = "2e332e", shirt = "626333", belt = "ammo", boots = "tall", straps = "70512f",
    coat = true, beltColor = "896530", upperEdge = "000000", buckle = true, dy = 7,
    edge = "000000", trousers = "5a6050" } -- (officer_dead: black-edged boots, grey-green trousers)
soldierKits.luft.dead = { hair = "2a2420", blond = "c8a840", belt = "smock", boots = "tall", straps = "b19658",
    edge = "000000", coat = true, smock = true, camoScale = 1.2, camoDensity = 0.018 }
-- Front-view bandSide is named for the side of the sprite, like the rig arms.
soldierKits.volks.dead = { civilian = true, coat = true, edge = "33312e", dy = 2, bandSide = "left" }
soldierKits.feld.dead = { hair = "26251d", blond = "bfa648", coat = true, boots = "tall",
    belt = "feld", gorget = "c6c097", edge = "0b100d", bandSide = feld.arm.bandSide }
soldierKits.jager.dead = { fieldCap = "3b3937", belt = "jager", boots = "gaiters",
    edge = "2f2b21", dy = 4 }
soldierKits.fj.dead = { hair = "261f15", blond = "dfbf20", belt = "fj", boots = "tall",
    straps = "a78e25", edge = "10110d", coat = true, camoScale = 1.03 }
soldierKits.vg.dead = { steelHelmet = true, belt = "vg", boots = "tall",
    shirt = "52593c", straps = "796436", edge = "10120e", coat = true, dy = 2 }
soldierKits.frie.dead = { hair = "241e13", blond = "dfbf20", belt = "frie", boots = "tall",
    straps = "776b46", edge = "10110d", camoScale = 1.12 }

-- French resistance (french_idle / proneAim): navy work jacket, dark
-- beret, tan trousers over white socks, a satchel and a grey round bundle.
local french = copy(axis)
french.name = "french"
local fciv = french.colors
fciv.uniform, fciv.uniformLight, fciv.uniformShade = "29324a", "394662", "161e2d"
fciv.trousers, fciv.gaiter, fciv.boot, fciv.bootLight = "8a7046", "e0ded1", "272b2a", "555754"
fciv.beretDark, fciv.beretLight = "1c2023", "65676a"
-- From above the beret is oval, with the light spot on its forward side.
fciv.helmet, fciv.helmetDark, fciv.helmetOutline = "212224", "525356", "0c0d0e"
fciv.bag, fciv.bagLight, fciv.breadBag = "493725", "775c3c", "715339"
fciv.strapY, fciv.strapLight = "645239", "9e8655"
fciv.bundle, fciv.bundleLight, fciv.binding = "5b5958", "8f8b85", "b39a64"
fciv.trouserFold = "584323"
fciv.armband, fciv.armbandShade = "e6e5d8", "111824"
french.shading = { rimDark = 0.4, coreLight = 0.81, light = fciv.uniformLight, steps = 6 }
french.legShading = { rimDark = 0.28, coreLight = 0.8, light = "b29a6a", steps = 5 }
french.leg.gaiter, french.leg.gaiterDown, french.leg.heelOnShin = 0.09, 0.13, nil
french.leg.angularTrousers = "straight"
french.leg.hipR, french.leg.kneeR = 8.5, 7.6
french.leg.gaiterTop, french.leg.footLen, french.leg.footW = 3, 8.2, 2.7
french.leg.gaiterShading = { rimDark = 0.22, coreLight = 0.95, light = "fcfaf0", steps = 5 }
french.arm.bandHalfWidth, french.arm.cuffSeam = 3.45, true
french.arm.bandStripes = { "364a72", "e6e5d8", "963c37" }
french.proneEdges = nil
french.parts.helmet = { rx = 8.6, ry = 9.8 }
french.parts.seat = copy(frie.parts.seat)
french.parts.seat.light = "a68a5a"
french.parts.waistFold = { kind = "curve", tone = "trouserFold", w = 1.4, edge = 0,
    pts = { -8.4, -48.5, 0.4, -49.8, 5.6, -44.7 } }
french.parts.bundle = { kind = "mesh", tone = "bundle", light = "bundleLight", edgeW = 1.7, smooth = 1,
    pts = { -10, 2.6, -9, -3.9, -4.5, -7.8, 3.8, -8.3, 9.6, -4.4, 10.3, 2.2,
        4.4, 5.2, -4.5, 5.6 } }
french.parts.bundleTie = { kind = "curve", tone = "binding", w = 2.1, edge = 0.55,
    pts = { -4.5, 3, 1.1, 1, 4.2, -5.6 } }
french.parts.bundleKnot = { kind = "mesh", tone = "binding", light = "c3ac7e", edgeW = 0.55,
    pts = { -2.2, 2.4, -2.7, -0.1, -3.2, -6.4, -1.5, -6.6, 0, -2.4,
        2.4, -5.3, 3.8, -4.5, 2.2, 0.1, 1.7, 2.7 } }
french.parts.satchel = { kind = "mesh", tone = "bag", light = "bagLight", edgeW = 1.4,
    pts = { -5.6, -7.6, 4.3, -7.4, 5.8, -4.3, 5.9, 4.8, 3.4, 7.4, -5.5, 6.9 } }
french.parts.satchelFlap = { kind = "band", tone = "bagLight", rx = 4.3, ry = 1.7, grow = 0, round = 0.85 }
french.body = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 },
    { "satchel", 13, -18, 19 }, { "satchelFlap", 14.1, -21.5, 19 },
    { "bundle", -5.5, -20.5, -8 }, { "bundleTie", 0.9, -21.5, -12 }, { "bundleKnot", 5.4, -24.6, 5 },
}
french.proneBody = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 }, { "satchel", 13, -33, -10 },
    { "satchelFlap", 12.2, -36.9, -10 }, { "bundle", -3.8, -27, -30 }, { "bundleTie", 0, -23, -42 },
    { "bundleKnot", 5.8, -17.7, 72 },
}
french.crouchBody = french.proneBody
french.crouchGear = { { "gasCan", -11, -41, -8 }, { "gasCanLid", -10.3, -46, 0 } }
french.dead = { belt = "french", socks = true, bandSide = "left", tricolor = true, dy = 1,
    edge = "121418" }
soldierKits.french = french

-- Allied airborne (para_idle / proneAim): a dark olive helmet, tan canvas
-- gaiters, a square pack laced in an X, and a broad rolled bundle.
local para = copy(frie)
para.name = "para"
local pc = para.colors
pc.uniform, pc.uniformLight, pc.uniformShade = "57523b", "8c8060", "332f23"
pc.helmet, pc.helmetDark, pc.helmetOutline = "404b37", "313c2b", "1c2117"
pc.trousers, pc.gaiter, pc.boot, pc.bootLight = "63573e", "9c8b64", "3e2b23", "513830"
pc.strapY, pc.strapLight, pc.crossWebbing = "665536", "a39160", "9c8854"
pc.bag, pc.bagLight, pc.bagFold = "514820", "7d713f", "342f17"
pc.roll, pc.rollShade, pc.rollLight = "8f834d", "554c29", "c4b477"
pc.pouch, pc.belt = "87826a", "433c27"
pc.trouserStrap = nil
para.camo = nil
para.shading = { rimDark = 0.42, coreLight = 0.9, light = pc.uniformLight, steps = 6 }
para.legShading = { rimDark = 0.34, coreLight = 0.84, light = "857758", steps = 5 }
para.leg.angularTrousers = "straight"
para.leg.hipR, para.leg.kneeR = 8.7, 7.8
para.leg.heelOnShin = nil
para.leg.gaiter, para.leg.gaiterDown = 0.2, 0.18
para.leg.gaiterTop, para.leg.gaiterEnd, para.leg.footLen = 6.4, 5.2, 9.8
para.leg.gaiterShading = { rimDark = 0.28, coreLight = 0.85, light = "c3b084", steps = 5 }
para.parts.helmet = { rx = 8.5, ry = 9.7 }
para.parts.seat.light = "746744"
para.parts.airRoll = { kind = "mesh", tone = "roll", light = "rollLight", edgeW = 1.45, smooth = 1,
    pts = { -17.8, 1, -16.4, -3.9, -11.9, -5.3, 11.8, -5.8, 16.3, -3.5,
        17.7, 0.5, 15.7, 4.5, 8.8, 5.3, -9.7, 5.1, -15.3, 3.9 } }
para.parts.airRollTie = { kind = "band", tone = "rollShade", rx = 1.35, ry = 4.35, grow = 0, round = 0.7 }
para.parts.airRollRib = { kind = "poly", tone = "rollLight", noEdge = true,
    pts = { -0.8, -2.9, 0.45, -3.1, 1.05, -1.7, 0.55, 2.3, -0.55, 2.7, -0.9, 1.4 } }
para.parts.airPackCatch = { kind = "band", tone = "tin", rx = 1.55, ry = 1, grow = 0, round = 0.45 }
local airRoll = {
    { "airRoll", 0, -17, 0 }, { "airRollTie", -11.8, -16.8, -6 }, { "airRollTie", 11.3, -17, 6 },
    { "airPackCatch", -12.1, -17.7, -6 }, { "airPackCatch", 11.4, -17.7, 6 },
}
for _, x in ipairs({ -8.8, -6, -3.2, -0.4, 2.4, 5.2, 8 }) do
    airRoll[#airRoll + 1] = { "airRollRib", x, -17.5, 7 }
end
para.body = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 }, { "pack", 0, -23.5, 0 },
    { "packPocket", -14, -20, 0 }, { "packPocket", 14, -20.3, 0 },
}
para.proneBody = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 }, { "pack", 0, -27.8, 0 },
    { "packPocket", -14, -27, 4 }, { "packPocket", 14, -27, -4 },
    { "packStrapL", 0, -27.8, 0 }, { "packStrapR", 0, -27.8, 0 },
    { "beltPouch", -8, -40, 0 }, { "beltPouch", 0, -41, 0 }, { "beltPouch", 8, -40, 0 },
}
for _, part in ipairs(airRoll) do
    para.body[#para.body + 1] = part
    para.proneBody[#para.proneBody + 1] = part
end
para.proneGear = nil
para.crouchBody = para.proneBody
para.crouchGear = { { "gasCan", -10.5, -43.5, 12 } }
para.dead = { belt = "para", boots = "tall", dy = 1,
    hair = "36261a", hairShine = "755231", straps = "756245", edge = "14130e" }
soldierKits.para = para

-- German vehicle crew (crew_idle / proneAim): slate wrap jacket, dark
-- side cap, small rear pouch and mottled olive trousers.
local crew = copy(axis)
crew.name = "crew"
local cc = crew.colors
cc.uniform, cc.uniformLight, cc.uniformShade = "27383a", "526c6b", "111f22"
cc.helmet, cc.helmetDark, cc.helmetOutline = "4e6869", "15292b", "080f11"
cc.capPiping = "8e7639"
cc.trousers, cc.boot, cc.bootLight = "6d755c", "4b4c3e", "22221d"
cc.strapY, cc.strapLight = "7b6843", "a38c5c"
cc.bag, cc.bagLight, cc.belt = "5d5844", "84795e", "594131"
cc.trouserKhaki, cc.trouserGreen = "9c8e6b", "778c6f"
crew.shading = { rimDark = 0.42, coreLight = 0.84, light = cc.uniformLight, steps = 6 }
crew.legShading = { rimDark = 0.3, coreLight = 0.82, light = "9aa080", steps = 5 }
crew.leg.angularTrousers = "straight"
crew.leg.hipR, crew.leg.kneeR = 8.7, 7.8
crew.camo = { trousersOnly = true, seed = 22, density = 0.044, spots = {
    { "trouserKhaki", 6, 0.9, 1.9 }, { "trouserGreen", 4, 1.25, 2.3 },
} }
crew.proneEdges = nil
crew.arm.cuffSeam = true
crew.parts.helmet = { rx = 8.6, ry = 10.5, style = "sidecap" }
crew.parts.seat = copy(frie.parts.seat)
crew.parts.seat.light = "838669"
crew.parts.seat.camo = { -27, -58, 24, -32 }
crew.parts.rearPouch = { kind = "mesh", tone = "bag", light = "bagLight", edgeW = 1.55,
    pts = { -11.6, -8.8, 10.2, -8.3, 11.6, -3.8, 11.2, 7.7, 2.6, 9,
        -11, 8.3, -12.2, 2.1 } }
crew.parts.rearCatch = copy(feld.parts.fieldLatch)
crew.parts.rearCatch.tone = "bagLight"
crew.parts.rearFlap = copy(feld.parts.fieldFlap)
crew.parts.rearFlap.tone, crew.parts.rearFlap.light = "bag", "bagLight"
crew.parts.diagonalStrap = { kind = "curve", tone = "strapY", shine = "strapLight", w = 2.3, edge = 0.85,
    pts = { -13, -4, -5, -20, 8, -37 } }
crew.body = {
    { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 },
    { "breadBag", -4, -21.4, 68, rx = 4, ry = 10, tone = "bag" },
    { "breadBag", 3.5, -25.4, 70, rx = 2.1, ry = 4.2, tone = "bagLight" },
}
crew.proneBody = {
    { "diagonalStrap", 0, 0, 0 }, { "rearPouch", 10.5, -36, -7, tone = "bag" },
    { "rearFlap", 10.5, -37.8, -7 }, { "rearCatch", 10.5, -36.8, -7 },
}
crew.crouchBody = crew.proneBody
crew.crouchGear = { { "gasCan", 17, -43, 0 }, { "gasCanLid", 17.8, -48.5, 0 } }
crew.dead = { belt = "crew", boots = "tall", hair = "241c11", blond = "c7a335",
    edge = "121417" }
soldierKits.crew = crew
for _, kit in ipairs({ french, para, crew }) do
    kit.parts.swing = copy(luft.parts.swing)
    kit.parts.jamTrail = copy(luft.parts.jamTrail)
    kit.parts.jamCase = copy(luft.parts.jamCase)
end

-- Brandenburg Infiltrator: the Brandenburg uniform beneath a dark olive
-- cloak. The head is uncovered, with swept golden-blond hair.
local infiltrator = copy(frie)
infiltrator.name = "infiltrator"
local ic = infiltrator.colors
ic.hair, ic.hairShade, ic.hairLight = "aa7937", "664422", "edbd61"
ic.cloak, ic.cloakLight, ic.cloakShade = "293428", "536344", "172018"
ic.cloakHem = "626548"
infiltrator.parts.helmet = { rx = 7.4, ry = 8.9, style = "uncovered",
    crown = { -7.1, 2.5, -8.4, -2.4, -6.7, -7.1, -3.8, -9.4, -1.1, -8.9,
        1, -10.2, 4.8, -8.5, 7.2, -5.9, 7.8, -1.7, 7, 3.6, 4.7, 5,
        3.3, 3.5, 0.6, 5.7, -1.9, 3.9, -4.2, 4.4 } }
infiltrator.parts.cloak = { kind = "mesh", tone = "cloak", light = "cloakLight", edgeW = 1.9, smooth = 1,
    cx = -6, cy = -21,
    pts = { -23, -8, -22.5, -16, -18, -23, -9, -27, 1, -28, 12, -25,
        20, -20, 23, -13, 22, -7, 16, -4, 10, -7, 7, -12, 0, -14,
        -7, -12, -11, -7, -17, -5 } }
infiltrator.parts.cloakFoldL = { kind = "curve", tone = "cloakShade", w = 2.2, edge = 0,
    pts = { -11.5, -23.5, -17, -19.6, -18, -9.2 } }
infiltrator.parts.cloakFoldR = { kind = "curve", tone = "cloakShade", w = 2, edge = 0,
    pts = { 7.1, -23.7, 14.8, -21.2, 17.8, -10 } }
infiltrator.parts.cloakCollar = { kind = "curve", tone = "cloakHem", w = 1.75, edge = 0.85,
    pts = { -12.8, -8.3, -6.1, -17.6, 6, -17.4, 13.5, -8.1 } }
infiltrator.parts.cloakLong = { kind = "mesh", tone = "cloak", light = "cloakLight", edgeW = 1.9, smooth = 1,
    cx = -9, cy = -37,
    pts = { -17, -14, -20, -22, -16.5, -32, -18, -43, -24, -55, -18.5, -59.5,
        -13, -62, -5, -58, 3, -61, 10, -58.5, 20, -61, 24, -54, 20, -43,
        16, -34, 17, -26, 20, -21, 17.5, -15, 12, -12.5, 7, -16, -7, -16, -12, -12.5 } }
infiltrator.parts.cloakDrapeL = { kind = "curve", tone = "cloakShade", w = 2.5, edge = 0,
    pts = { -7, -18, -13, -32, -12, -46.5, -18, -55.5 } }
infiltrator.parts.cloakDrapeR = { kind = "curve", tone = "cloakShade", w = 2.65, edge = 0,
    pts = { 7, -18, 6, -32, 14, -44, 17.3, -55.2 } }
infiltrator.parts.cloakCrease = { kind = "curve", tone = "cloakLight", w = 1.5, edge = 0,
    pts = { -3.5, -22, -1, -32, 4.5, -45, 1.2, -55 } }
infiltrator.body = {
    { "cloak", 0, 0, 0 }, { "cloakFoldL", 0, 0, 0 }, { "cloakFoldR", 0, 0, 0 }, { "cloakCollar", 0, 0, 0 },
}
infiltrator.proneBody = {
    { "cloakLong", 0, 0, 0 }, { "cloakDrapeL", 0, 0, 0 }, { "cloakDrapeR", 0, 0, 0 },
    { "cloakCrease", 0, 0, 0 }, { "cloakCollar", 0, 0, 0 },
}
infiltrator.crouchBody = infiltrator.proneBody
infiltrator.crouchGear = {}
infiltrator.proneGear = nil
infiltrator.dead.cloak = true
soldierKits.infiltrator = infiltrator

-- For unit mods built on this one (sturmGrenadiers...): a deep copy of a kit
-- to start their own from, e.g. soldierKits.copy(soldierKits.vg).
soldierKits.copy = copy

return soldierKits
