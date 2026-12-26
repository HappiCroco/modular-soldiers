-- =========================================================
-- MODULAR SOLDIERS: POSES
-- Named like the game's states (allied_<pose>). Numbers are measured from the
-- game's sprites (reference only), in sprite px from the sprite centre,
-- facing +y:
--   helmet = { x, y, angle }   the helmet oval's centre and tilt (0 = long axis
--                              along y, dark spot to the front; = fitted angle - 90)
--   body   = { angle }         torso/pack turn around the helmet centre
--   left / right = { elbow = {x,y}, hand = {x,y}, open, handAngle, tone }
--                              (shoulders come from the kit and turn with the body)
--   front  = the arm drawn over the helmet
--   armEdge = colour name for the arms' outline (default "outline", grey like
--             everything else; the rifle-ready states use "armOutline", black)
--   grip   = { map = hand shape } or { hidden = true } (hand behind a prop)
--   extra  = loose parts on top (cuffs...)
-- =========================================================
soldierPoses = soldierPoses or {}
local P = soldierPoses

-- Rifle held across the body (the game turns the gun -1.1 rad).
-- Hands (grip.map = a shape in script_hands.lua, measured in that pose).
--   idle left: sideways fist, one long finger bar with the thumb bar above it
--   idle right / reload8 left: four finger bars fanned along a diagonal
--   aim: finger bars stacked across the rifle, thumb across the side
--   reload: open palms, and a curled hook for the reaching left hand
P.idle = {
    helmet = { 4.3, -0.4, -3.5 },
    body = { angle = 0 },
    armEdge = "armOutline",
    -- Both arms are folded flat (10x crops + luminance dump of allied_idle):
    -- the upper arm goes straight out sideways from the shoulder, and the
    -- forearm lies folded under it, pointing back in towards the hand, with a
    -- dark line between the two (they read as two parts, not one blob).
    -- The cloth joins around the outside of the elbow, with a short fold
    -- on the inside (8x crops of feld_idle / luft_idle).
    -- Left: upper arm rows -12..-3 out to x -28; forearm a thinner bar at y ~1
    -- from x -27 in to the C fist. Right: upper arm out to x ~29; the forearm
    -- runs from there down-left to the fist.
    left = { elbow = { -22.8, -7.5 }, foreFrom = { -23.5, 1.5 }, foreR = 3.4, crease = "fold",
        hand = { -11, 9 }, radii = { 5.5, 5, 3 }, grip = { map = "fistSide" } },
    right = { elbow = { 24, -6.5 }, foreFrom = { 25, 0 }, foreR = 4.4, crease = "fold",
        hand = { 12.5, 21 }, radii = { 5.5, 5, 3.5 }, grip = { map = "fistDiag" } },
}

-- Shouldered rifle, straight ahead on the left of centre. Body turned 44 deg;
-- left elbow raised out to the side, both hands stacked on the rifle.
P.aim = {
    helmet = { 0.5, -0.4, -1.2 },
    body = { angle = 44 },
    armEdge = "armOutline",
    -- Left arm: only the upper arm shows, a fat blob up at the top-left (x -25..-13,
    -- y -27..-8); the forearm points down into the screen, and the hand is a small
    -- grip tucked beside the helmet on the stock. Right arm: forearm comes in from
    -- the right at y ~15 to the fist on the front of the rifle (three finger bars,
    -- thumb on the right). The rifle stays visible between the two hands.
    left = { elbow = { -19.5, -17 }, hand = { -15.5, -2 }, radii = { 7, 7, 2 },
        grip = { map = "grip" } },
    right = { elbow = { 11, 15.5 }, hand = { -8.5, 18 }, radii = { 6, 5, 4 },
        grip = { map = "fistStack" } },
}
P.fire = P.aim

-- Reload: body turned the other way, right hand up on the rifle (open),
-- left arm reaching down-left (open hand).
P.reload3 = {
    helmet = { -7.6, -1.8, -31.1 },
    body = { angle = -43.5 },
    armEdge = "outline",
    left = { elbow = { -29.5, 17 }, hand = { -32.5, 34 }, tone = "uniformShade", grip = { map = "hook" } },
    right = { elbow = { 19, -11.5 }, hand = { 25, 3 }, grip = { map = "palmUp" } },
    extra = { { "cuff", -32.5, 27, 8 } },
}

-- Reload end: rifle back in both hands, left forearm across the front.
P.reload8 = {
    helmet = { 0.6, -2.2, -30.9 },
    body = { angle = -43.6 },
    armEdge = "outline",
    -- (sleeve: only for kits with rolled sleeves; the sarge's cloth covers
    -- the elbow and about half the forearm here)
    left = { elbow = { -15, 14 }, hand = { 11.5, 21.5 }, tone = "uniformShade", grip = { map = "reloadGrab" }, sleeve = 1.12 },
    right = { elbow = { 21.5, -14 }, hand = { 18.3, 1.5 }, grip = { map = "palm" } },
    front = "left",
}

-- ---------------------------------------------------------------------------
-- The rest of the states. Measured the same way (helmet and pack fitted, elbows
-- and hands read off a coordinate grid, then checked in the viewer's overlay).
-- Helmet angle = fitted angle - 90, picked within 90 deg of the body angle.
-- ---------------------------------------------------------------------------

-- Reload, frame by frame. The right hand stays up on the rifle (open), the left
-- goes down for a clip and comes back. Reload frames edge the arms grey.
local R_RIGHT_UP = { elbow = { 19, -11.5 }, hand = { 25, 3 }, grip = { map = "palmUp" } }
local R_RIGHT_HIGH = { elbow = { 24, -16 }, hand = { 26, 3 }, grip = { map = "palm", flip = true } }

P.reload1 = {
    helmet = { -7.3, -1.9, -36.6 }, body = { angle = -43.3 }, armEdge = "outline",
    left = { elbow = { -22, 13 }, hand = { -15, 21 }, tone = "uniformShade", grip = { map = "fistWide" }, handAngle = 4 },
    right = R_RIGHT_UP,
}
-- Left arm in 4, 7: the upper arm is tucked under the torso and only the
-- forearm shows, coming out from under its lower edge (shoulder moved in under
-- the torso, arm drawn under it), not one long limb from the shoulder.
-- In 2 and 5 the arm is folded: the upper arm comes down over the first half of
-- the forearm (foreFrom), so it reads as two parts and not one long block.
P.reload2 = {
    helmet = { -7.3, -1.8, -31.5 }, body = { angle = -43 }, armEdge = "outline",
    left = { elbow = { -9, 17 }, foreFrom = { -16, 13 }, hand = { 22, 22.5 }, tone = "uniformShade",
        grip = { map = "hook" }, handAngle = -90 },
    right = R_RIGHT_UP,
}
P.reload4 = {
    helmet = { -7.2, -1.8, -34 }, body = { angle = -43.9 }, armEdge = "outline",
    -- (the upper arm must show: a bulge down at the bottom-left,
    -- then the forearm runs right under the helmet to the hand)
    left = { shoulder = { -20, 1 }, elbow = { -21, 9 }, hand = { 2, 10 }, tone = "uniformShade", radii = { 6, 5, 3 },
        grip = { map = "fistSide" }, handAngle = 15 },
    right = R_RIGHT_UP,
}
P.reload5 = {
    helmet = { -1.3, -3.9, -39.3 }, body = { angle = -43.3 }, armEdge = "outline",
    left = { elbow = { -5, 16 }, foreFrom = { -12, 12 }, hand = { 16, 21 }, tone = "uniformShade",
        grip = { map = "hook" }, handAngle = -90 },
    right = R_RIGHT_HIGH,
}
P.reload6 = {
    helmet = { -1.3, -3.8, -33.4 }, body = { angle = -43.9 }, armEdge = "outline",
    left = { shoulder = { -18, 2 }, elbow = { -14, 17 }, hand = { -6, 36 }, tone = "uniformShade",
        grip = { map = "reloadMagazine" }, handAngle = 12 },
    right = R_RIGHT_HIGH,
    extra = { { "cuff", -9, 29, -20 } },
}
P.reload7 = {
    helmet = { -1.3, -3.8, -33.4 }, body = { angle = -43.9 }, armEdge = "outline",
    -- (the upper arm must show: a full sleeve from the shoulder
    -- at the bottom-left, bending at the elbow, the forearm out to the right)
    left = { shoulder = { -18, 2 }, elbow = { -10, 16 }, hand = { 16, 22 }, tone = "uniformShade", radii = { 6, 5, 3.5 },
        grip = { map = "reloadMagazine", restAngle = 40 }, handAngle = -40 },
    right = R_RIGHT_HIGH,
}
P.reload9 = {
    helmet = { -0.3, -1.2, -35.7 }, body = { angle = -43.5 }, armEdge = "outline",
    left = { elbow = { -16, 15 }, hand = { 10.3, 22.6 }, tone = "uniformShade", grip = { map = "reloadGrab" } },
    right = { elbow = { 11, -34 }, hand = { 24, -13 }, grip = { map = "palmUp" }, handAngle = -20 },
    front = "left",
}
P.reload10 = P.reload8

-- Clearing a jam: rifle up by the face, right hand working the bolt.
P.unjam1 = {
    helmet = { -11, -17.8, -35.5 }, body = { angle = -42.7 }, armEdge = "outline",
    left = { elbow = { -27, 2 }, hand = { -20.5, 7 }, tone = "uniformShade", grip = { map = "fistWide" } },
    right = { elbow = { 7, -15 }, hand = { -3, -4 }, grip = { map = "palm" }, handAngle = 21 },
}
P.unjam2 = {
    helmet = { -12.1, -16.6, -33.2 }, body = { angle = -43.3 }, armEdge = "outline",
    left = { elbow = { -27, 2 }, hand = { -19.5, 7 }, tone = "uniformShade", grip = { map = "fistWide" } },
    right = { elbow = { 18, -30 }, hand = { 6, -8 }, grip = { map = "palm" }, handAngle = 25 },
}

-- Melee (attack1 = attack4: wind-up; attack2/3: the swing, body turned the other way).
P.attack1 = {
    helmet = { -7.3, -1.9, -35.8 }, body = { angle = -43.3 }, armEdge = "outline",
    -- The thumb sits beside three diagonal fingers, as on the first reload.
    left = { elbow = { -22, 12 }, hand = { -16.5, 20.5 }, tone = "uniformShade", grip = { map = "fistWide", bare = true } },
    -- open hand traced off the sprite as it stands (wrist up, two fingers
    -- down), so no turn; the sleeve stops ~8 px above the hand point (at
    -- y 47, as in the game) so the skin wrist shows below it
    right = { elbow = { 19, -14 }, hand = { 24, 5 }, grip = { map = "spread", gap = 8 } },
}
P.attack4 = P.attack1
P.attack3 = {
    helmet = { -14.5, -5.6, -3.5 }, body = { angle = 19 }, armEdge = "outline",
    left = { elbow = { -35, -13 }, hand = { -37, -5 }, grip = { map = "fistFront" } },
    -- its own traced hand (wrist up-right, fingers left and down-left;
    -- luminance dump of allied_attack3), the sleeve stopping at the wrist
    right = { elbow = { 9, 8 }, hand = { -8, 25 }, grip = { map = "spread3", gap = 7.4 } },
}
P.attack2 = P.attack3 -- (the game's attack2 also has the white swing arc; not drawn here)

-- Parry: both arms down in front, open hands.
P.parry = {
    helmet = { -1.2, 0.2, 7 }, body = { angle = 2.5 },
    left = { elbow = { -19, 8 }, hand = { -17, 21 }, grip = { map = "bag" } },
    right = { elbow = { 19, 8 }, hand = { 16.5, 21 }, grip = { map = "bag", flip = true } },
}

-- Reading orders (analyze) and briefing over a map.
P.analyze = {
    helmet = { -3.6, -14.4, -26 }, body = { angle = -16.5 },
    left = { elbow = { -28, -8 }, hand = { -16, 2 }, grip = { map = "pinch" }, handAngle = 4 },
    right = { elbow = { 20, -27 }, hand = { 27, -18.5 }, grip = { map = "mitten" } },
    props = { { "paper", -4, 4, -15, layer = "body" } }, -- under the helmet and the hand
}
P.brief = {
    helmet = { -2.6, -15.5, -21.1 }, body = { angle = -16.2 },
    left = { elbow = { -30, -5 }, hand = { -20, 12 }, grip = { map = "pinch" } },
    right = { elbow = { 20, -26 }, hand = { 28, -19.5 }, grip = { map = "mitten" } },
    -- held against the chest: over the arms, under the helmet and the left hand
    -- measured corners: (-12,31) (35,12) (24,-14) (-24,-11): turned -21 deg
    props = { { "map", 5.5, 4.5, -21, w = 50, h = 42, layer = "body" } },
}

-- Radio call: handset at the ear (the game draws this one a bit bigger).
P.call = {
    scale = 1.12,
    helmet = { 8.8, -0.4, -6 }, body = { angle = -11.9 },
    left = { elbow = { -19.6, 2.7 }, hand = { -7, 13.4 }, grip = { map = "fistDiag", gap = 0 }, handAngle = 25 },
    right = { elbow = { 29.5, -2.7 }, hand = { 35.2, 5.2 }, grip = { map = "knuckles" } },
    props = { { "handset", 2.7, 16, 0, layer = "top", kit = "allied" } },
}

-- Crew: sitting in a vehicle, arms out of sight; only the shoulder tops show.
P.crew = {
    helmet = { 0, 8.4, -1.3 }, body = { angle = 0 },
    props = { { "part", -19, 0, 0, part = "shoulderCap", layer = "under" },
        { "part", 19, 0, 0, part = "shoulderCap", layer = "under" } },
}

-- Observe: binoculars up to the eyes.
P.observe = {
    helmet = { 9.9, -3.4, -1.8 }, body = { angle = 0.5 },
    -- left hand wrapped round the left side of the binoculars, fingers across
    -- (the fingers tucked right against the binoculars)
    left = { elbow = { -14, -2 }, hand = { -3.6, 13.5 }, grip = { map = "fistBino" } },
    right = { elbow = { 28, -3 }, hand = { 34.7, 5.8 }, grip = { map = "knuckles" }, handAngle = -20 },
    props = { { "binoculars", 10, 17.5, 0, w = 19, len = 19 } },
}

-- Panzerfaust: thrown away (toss) and fired from the shoulder (drawn bigger).
P.faustToss = {
    scale = 1.09,
    helmet = { 8.2, 0.5, -0.7 }, body = { angle = 43.1 },
    left = { elbow = { -18.3, -18.3 }, hand = { -36.7, -8.3 }, grip = { map = "palmUp" }, handAngle = 90 },
    right = { elbow = { 18.3, 13.8 }, hand = { -4.1, 24.8 }, grip = { map = "palmUp" }, handAngle = 150 },
}
P.faustFired = {
    scale = 1.08,
    helmet = { 1.9, 1.5, -1.2 }, body = { angle = 43.1 }, armEdge = "armOutline",
    left = { elbow = { -19.5, -17 }, hand = { -13, -1 }, radii = { 7, 7, 2 }, grip = { map = "grip" } },
    right = { elbow = { 10, 19 }, hand = { -7.4, 22 }, radii = { 6, 5, 4 }, grip = { map = "fistStack" } },
    props = { { "faust", -8.3, 23, 0, w = 7.4, len = 41 } },
}

-- Grenade throw: wind-up (1, 2 = the same pose further along) and release (3).
P.fragThrow1 = {
    size = { 53, 63 },
    helmet = { -0.5, -1.5, 2.2 }, body = { angle = 43.9 },
    left = { elbow = { -20, -18 }, hand = { -13, -3 }, radii = { 7, 7, 2 }, grip = { map = "grip" } },
    right = { elbow = { 14, 10 }, hand = { 18.4, 23.2 }, grip = { map = "mitten" } },
}
P.fragThrow2 = {
    size = { 66, 67 },
    helmet = { 7.1, 1.5, 6.3 }, body = { angle = 43.6 },
    -- wind-up: the left arm swung up and out with the grenade
    left = { elbow = { -9, -28 }, hand = { -27, -27 }, grip = { map = "knuckles" }, handAngle = 85 },
    right = { elbow = { 21.6, 13 }, hand = { 26.1, 26.2 }, grip = { map = "mitten" } },
}
P.fragThrow3 = {
    size = { 63, 76 },
    helmet = { -6.5, -9.7, 0 }, body = { angle = -22.2 },
    left = { elbow = { -27, 5 }, hand = { -19.6, 29.2 }, grip = { map = "palm" } },
    right = { elbow = { 17, -24 }, hand = { 24.8, -17.6 }, grip = { map = "mitten" }, handAngle = -65 },
    extra = { { "cuff", -20, 21.5, 0 } },
}

-- Flares: pistol (1/7 ready, 2/6 aimed out to the side, 4 held down) and the
-- hand flare tube (3/5).
P.flare1 = {
    helmet = { 0, -2.9, 2.3 }, body = { angle = 43.9 },
    left = { elbow = { -19.5, -19.4 }, hand = { -12.5, -4.4 }, radii = { 7, 7, 2 }, grip = { map = "grip" } },
    right = { elbow = { 14.5, 8.6 }, hand = { 18.8, 21.9 }, grip = { map = "mitten" } },
}
P.flare7 = P.flare1
P.flare2 = {
    helmet = { 11, -13, 2.4 }, body = { angle = 43.8 },
    -- the hand on the grip, the barrel pointing down-left away from it
    left = { elbow = { -15, -38 }, hand = { -29, -17 }, grip = { map = "palm" }, handAngle = 25 },
    right = { elbow = { 28, -2 }, hand = { 29.9, 11.7 }, grip = { map = "mitten" } },
    props = { { "flarePistol", -29, -10, -127, len = 19 } },
}
P.flare6 = P.flare2
P.flare3 = {
    helmet = { -4.3, -10, 0.4 }, body = { angle = -25.1 },
    left = { elbow = { -28, -3 }, hand = { -25, 20 }, grip = { hidden = true } },
    right = { elbow = { 19, -25 }, hand = { 27.2, -22 }, grip = { map = "mitten" }, handAngle = -70 },
    props = { { "flareTube", -24, 31, 0, w = 8, len = 26, layer = "top" } },
}
P.flare5 = P.flare3
P.flare4 = {
    helmet = { -7.3, -9.7, -1.1 }, body = { angle = -25.3 },
    -- pistol held low, muzzle up toward the arm: fingers show under the grip
    left = { elbow = { -30, -3 }, hand = { -29, 15 }, grip = { map = "fistSide" }, handAngle = 90 },
    right = { elbow = { 17, -25 }, hand = { 24.2, -22 }, grip = { map = "mitten" }, handAngle = -70 },
    props = { { "flarePistol", -29, 11, 0, len = 9, bore = true, layer = "top" } }, -- muzzle seen end-on
}

-- Mortar: the soldier crouched behind it (body turned 90 deg), loading a round.
local M_RIGHT = { elbow = { -5, 21 }, hand = { -23, 19 }, grip = { map = "fistSide" } }
P.mortar1 = {
    helmet = { 2, 3.2, 28 }, body = { angle = 90 },
    -- left hand brings a round (green ball) up, then drops it into the muzzle (2),
    -- and holds the tube while it fires (3)
    -- (measured on 6x crops: the fingers curl over the top of the round, which
    -- sits under the hand)
    left = { elbow = { -4, -25 }, hand = { -19, -24 }, grip = { map = "hook" }, handAngle = 10 },
    right = M_RIGHT,
    props = { { "mortar", -23.5, -6, 0, base = 22 }, { "shell", -20.3, -19, 0, r = 4.2, layer = "top" } },
}
P.mortar2 = {
    helmet = { 2.8, 3.3, 25.7 }, body = { angle = 90 },
    left = { elbow = { -12, -14 }, hand = { -25.5, -8.5 }, grip = { map = "hook" }, handAngle = 8 },
    right = M_RIGHT,
    props = { { "mortar", -23.5, -6, 0, base = 22 }, { "shell", -25.3, -3.3, 0, r = 4.2, layer = "top" } },
}
P.mortar3 = {
    helmet = { 2.4, 3.2, 26.4 }, body = { angle = 90 },
    left = { elbow = { -10, -8 }, hand = { -22.5, 9 }, grip = { map = "hook" }, handAngle = 0 },
    right = M_RIGHT,
    props = { { "mortar", -23.5, -6, 0, base = 22, layer = "under" },
        { "shell", -21.8, 16, 0, r = 3.1, layer = "top" } },
}
P.mortar4 = {
    helmet = { 2.4, 3.2, 26.4 }, body = { angle = 90 },
    left = { elbow = { -15, -27 }, hand = { -25, -27 }, grip = { map = "hook" }, handAngle = 25 },
    right = M_RIGHT,
    props = { { "mortar", -23.5, -6, 0, base = 22 } },
}

-- Bazooka on the shoulder (ready, and fired with the tube swung out).
P.bazooka = {
    size = { 51, 94 },
    helmet = { 1.1, 6, -1.6 }, body = { angle = 43.5 },
    left = { elbow = { -20, -10 }, hand = { -12, -2 }, radii = { 7, 7, 2 }, grip = { hidden = true } },
    right = { elbow = { 12, 24 }, hand = { -3, 31 }, grip = { map = "fistSide" } },
    props = { { "bazooka", -14, 0, 0, len = 90 } },
}
P.bazookaFired = {
    size = { 76, 86 },
    helmet = { 9, -2.3, 0.9 }, body = { angle = 43.5 },
    left = { elbow = { -12, -18 }, hand = { -5, -8 }, radii = { 7, 7, 2 }, grip = { map = "grip" } },
    right = { elbow = { 30, 16 }, hand = { 32, 28.4 }, grip = { map = "hook" } },
    props = { { "bazooka", -12, 0, 22, len = 88, fired = true } },
}

-- ---------------------------------------------------------------------------
-- Per-kit differences. The Wehrmacht (kit "axis") uses the same poses, except:
-- * gearFlip: in these states the game draws its lopsided back gear mirrored
--   (tent roll on the left); checked frame by frame on the axis sprites
-- * a pose named "<state>@<kit>" replaces the shared one for that kit
-- ---------------------------------------------------------------------------
for _, name in ipairs({ "reload1", "reload2", "reload3", "reload4", "reload5", "reload6", "reload7", "reload8",
    "reload9", "unjam1", "unjam2", "attack1", "attack3", "parry", "observe", "flare4", "analyze", "brief" }) do
    P[name].gearFlip = true
end

-- German radio call: not the allied handset pose. Turned slightly left, the left
-- hand holds a field radio box against the chest, its wire trailing off to the
-- left; the right arm hangs out to the side with the rifle.
P["call@axis"] = {
    helmet = { 11.6, 0.5, -14 }, body = { angle = -15 }, gearFlip = true,
    left = { elbow = { -13, 3 }, hand = { -2, 20 }, grip = { map = "fistDiag" }, handAngle = 15 },
    right = { elbow = { 31, -4 }, hand = { 37.9, 5.9 }, grip = { map = "knuckles" }, handAngle = -20 },
    props = { { "wire", 0, 0, 0, layer = "under", pts = { -9, 10, -22, 5, -36, -5, -45, -21 } },
        { "radio", 0, 14.5, 45, w = 17, h = 10, layer = "mid" } },
}

-- German anti-tank: the Panzerfaust (not the allied bazooka). Ready over the
-- right shoulder, warhead pointing ahead (1); fired, the empty tube (2); the
-- tube thrown away, arms flung out (3). The game's axis_bazooka and
-- axis_bazookaDitch are frames 1 and 3 drawn upside down (flipY).
P["bazooka1@axis"] = {
    helmet = { 1.6, -7.1, -2.7 }, body = { angle = -45 }, gearFlip = true,
    left = { elbow = { -12, 8 }, hand = { 5, 13 }, grip = { map = "pinch" }, handAngle = 70 },
    right = { elbow = { 23, -20 }, hand = { 13.5, -11 }, grip = { map = "fistSide" }, handAngle = 90 },
    props = { { "panzerfaust", 13.5, -12.5, 0, len = 30.5, layer = "mid" } },
}
P["bazooka2@axis"] = {
    helmet = { 1.6, -7.1, -2.7 }, body = { angle = -45 }, gearFlip = true,
    left = P["bazooka1@axis"].left, right = P["bazooka1@axis"].right,
    props = { { "panzerfaust", 13.5, -12.5, 0, len = 30.5, fired = true, layer = "mid" } },
}
P["bazooka3@axis"] = {
    helmet = { -11.7, -7.1, 1 }, body = { angle = -45 }, gearFlip = true,
    left = { elbow = { -12, 14 }, hand = { -4.2, 28.3 }, grip = { map = "palm" }, handAngle = -32 },
    right = { elbow = { 16, -21 }, hand = { 32.5, -15 }, grip = { map = "palmUp" }, handAngle = -60 },
}
P["bazooka@axis"] = { size = { 56, 72 }, flipY = P["bazooka1@axis"] }
P["bazookaDitch@axis"] = { size = { 82, 72 }, flipY = P["bazooka3@axis"] }

-- ---------------------------------------------------------------------------
-- German officer's own states. These measurements use the source art's
-- upward coordinates. The pistol, rally and hand-to-hand poses are turned
-- down before applying any edits from Soldier Viewer.
-- ---------------------------------------------------------------------------
local UP = 180
-- fists up in guard: the last frame of the officer's own punching set
-- (handtohand1-4, drawn facing up like the rest of that set; the game loads
-- it but never uses it). The game's officer_parry.png is this same frame, so
-- in game his parry turned him round to face away and shrank him (seen
-- with the cheats' always-parrying officer). The parry below keeps that
-- compact guard turned toward the enemy.
P["handtohand4@officer"] = {
    size = { 58, 57 },
    helmet = { -0.6, -1.9 }, body = { angle = 180 },
    left = { elbow = { 17.5, -8 }, hand = { 16.5, -21.6 }, grip = { map = "mitten" }, handAngle = UP },
    right = { elbow = { -17.5, -8 }, hand = { -17.4, -21.6 }, grip = { map = "mitten" }, handAngle = UP },
}
P["parry@officer"] = {
    size = { 58, 57 }, scale = 0.93, helmet = { 0.6, 1.9 }, body = { angle = 0 },
    left = { elbow = { -17.5, 8 }, hand = { -16.5, 21.6 }, grip = { map = "mitten" }, handAngle = 0 },
    right = { elbow = { 17.5, 8 }, hand = { 17.4, 21.6 }, grip = { map = "mitten" }, handAngle = 0 },
}
-- pistol raised overhead (firing a signal / rallying), other hand down by the side
P["pistol@officer"] = {
    size = { 63, 99 },
    helmet = { -3.1, 14.1 }, body = { angle = 150 },
    -- (officer_pistol, 6x crop): narrow wrist under the straight pistol,
    -- with the thumb visible on the outside of the grip.
    left = { shoulder = { 15.6, 9 }, elbow = { 14.5, -2.2 }, hand = { 14.2, -31.2 },
        radii = { 4.8, 4.4, 2.8 }, grip = { map = "officerPistolGrip" }, handAngle = 0,
        sleeveShape = { 10.2, -25.4, 17.4, -25.1, 17.8, -19.5, 17.5, -12.5,
            18.7, -6, 20.3, -0.7, 20.1, 5.2, 17.9, 11.3, 12, 11.4,
            11.6, 5.2, 10.3, 0.4, 10.4, -7, 10.8, -15.8, 10, -20.8 } },
    right = { shoulder = { -11.5, 25.3 }, elbow = { -17.9, 31.5 }, hand = { -27, 36.5 },
        radii = { 5.5, 4.7, 3 }, grip = { map = "pistolFree" }, handAngle = 0 },
    bodyParts = { officer = {
        { "gearShadow", -1, -15.4, 0 }, { "yStrapL", 0, 0, 0 }, { "yStrapR", 0, 0, 0 },
        { "tentRoll", 7, -22.1, 10 }, { "flapBlock", 0, 0, 0 }, { "flap", 0, 0, 0 },
        { "knobBrown", -18.7, -20.3, 0 }, { "knobSteel", -21.5, -17.1, 0 }, { "knobBrown", -25, -14.8, 0 },
    } },
    props = { { "pistol", -1.6, -7.9, 0, hand = "left", len = 15.8, layer = "top" } },
}
-- pointing forward with the arm up
P["point@officer"] = {
    size = { 63, 96 },
    helmet = { -0.2, 9.5 }, body = { angle = 145 },
    left = { elbow = { 14, -10 }, hand = { 13.4, -32 }, grip = { map = "point" } },
    right = { elbow = { -17, 31 }, hand = { -23.9, 36.3 }, grip = { map = "mitten" }, handAngle = 60 },
}
-- rallying the men: fist up (1, 2), then pointing the way (3)
P["rally1@officer"] = {
    size = { 66, 66 },
    helmet = { 1.8, 0.3 }, body = { angle = -120 },
    right = { elbow = { -18, -14 }, hand = { -16.7, -25.4 }, grip = { map = "mitten" }, handAngle = UP },
    left = { elbow = { 20, 17 }, hand = { 16, 4 }, grip = { map = "grip" }, handAngle = 155 },
}
P["rally2@officer"] = {
    size = { 69, 75 },
    helmet = { 1.3, -4 }, body = { angle = -120 },
    right = { elbow = { -19, -17 }, hand = { -18.5, -29.9 }, grip = { map = "mitten" }, handAngle = UP },
    left = { elbow = { 10, 22 }, hand = { 23, 18 }, grip = { map = "grip" }, handAngle = -88 },
}
P["rally3@officer"] = {
    size = { 68, 79 },
    helmet = { 3.4, 5.3 }, body = { angle = 180 },
    right = { elbow = { -19, 9 }, hand = { -27, 4.9 }, grip = { map = "mitten" }, handAngle = 120 },
    left = { elbow = { 25, -5 }, hand = { 26, -25 }, grip = { map = "point" } },
}
-- hand to hand: grab and punch
P["handtohand1@officer"] = {
    size = { 77, 66 },
    helmet = { -3, 0.2 }, body = { angle = -120 },
    right = { elbow = { -21, -12 }, hand = { -12, -23 }, grip = { map = "fistDiag" }, handAngle = UP },
    left = { elbow = { 15, 15 }, hand = { 29, -7 }, grip = { map = "spread", flip = true }, handAngle = 180 },
}
P["handtohand2@officer"] = {
    size = { 85, 82 },
    helmet = { -12.6, 4.3 }, body = { angle = 165 },
    right = { elbow = { -26, 14 }, hand = { -29, 6 }, grip = { map = "fistDiag" }, handAngle = 120 },
    left = { elbow = { 3, -12 }, hand = { -7, -27.5 }, grip = { map = "spread3", flip = true }, handAngle = 180 },
}
P["handtohand3@officer"] = {
    size = { 64, 76 },
    helmet = { -1.4, 1.9 }, body = { angle = 167 },
    right = { elbow = { -20, 12 }, hand = { -25, 3 }, grip = { map = "fistDiag" }, handAngle = 120 },
    left = { elbow = { 20, -10 }, hand = { 8.3, -29 }, grip = { map = "spread3", flip = true }, handAngle = 180 },
}
-- the officer's Panzerfaust frames are the Wehrmacht's, drawn upside down
P["faust1@officer"] = { size = { 66, 79 }, flipY = P["bazooka1@axis"] }
P["faust2@officer"] = { size = { 66, 79 }, flipY = P["bazooka2@axis"] }
P["faust3@officer"] = { size = { 90, 84 }, flipY = P["bazooka3@axis"] }

-- states the game only has for some kits (others draw nothing for them)
local ALLIED = { allied = true }
P.ONLY = { analyze = ALLIED, brief = ALLIED, crew = ALLIED, faustToss = ALLIED,
    faustFired = ALLIED, bazookaFired = ALLIED,
    bazooka = { allied = true, axis = true }, bazookaDitch = { axis = true } }
-- a kit that borrows another kit's own poses (name@family) before the shared ones
-- (the commando is a rifleman to the game: the US kit's states and props)
P.FAMILY = { officer = "axis", commando = "allied", sarge = "allied", ss = "axis",
    luft = "axis", volks = "axis", feld = "axis", jager = "axis",
    fj = "axis", vg = "axis", frie = "axis", infiltrator = "frie",
    french = "allied", para = "allied", crew = "axis" }
-- kits that take every pose from their family kit, its own ones first
P.BORROWS_ALL = { infiltrator = true }

-- For unit mods built on this one: a new kit that moves like an existing one
-- (sturmGrenadiers: soldierPoses.addKit("sturm", "vg", true)).
function P.addKit(kitName, family, borrowAll)
    P.FAMILY[kitName] = family
    P.BORROWS_ALL[kitName] = borrowAll or nil
end

-- the pose for a state and kit (nil when that kit has no such state)
function P.get(name, kitName)
    if not kitName then return P[name] end
    if P[name .. "@" .. kitName] then return P[name .. "@" .. kitName] end
    local family = P.FAMILY[kitName]
    if P.BORROWS_ALL[kitName] then return P.get(name, family) end
    if P.ONLY[name] and not (P.ONLY[name][kitName] or (family and P.ONLY[name][family])) then return nil end
    if family and P[name .. "@" .. family] then return P[name .. "@" .. family] end
    return P[name]
end

-- ---------------------------------------------------------------------------
-- Lying flat and ducking (grids of allied_proneAim / pinned / pinCover).
-- Prone: the head low in a tall frame, the back running up to the belt and its
-- pouches, a haversack on the small of the back, the legs up top (left knee
-- bent out, right leg straight). Positions are first passes: fix them in the
-- viewer's pose editor (it saves legs too).
-- ---------------------------------------------------------------------------
-- the prone body, shifted by (dx, dy): legs and the lower back with the belt.
-- mirror: the legs swapped left for right (the bent one on his right, the
-- straight one on his left), as in the US pinned frame
local function proneBody(dx, dy, mirror, german)
    local function p(x, y) return { x + dx, y + dy } end
    if german then
        -- (6x crop of axis_proneAim)
        -- the legs are two wide blocks: the left thigh flung out to a knee
        -- high on the far left, the short shin running right along the top
        -- to the boot; the right leg straight up, further out than the US one
        local b = proneBody(dx, dy)
        b.legs = {
            -- (8x crop: the boot's toe points up-left, ~80 deg off the shin)
            left = { hip = p(-9, -10), knee = p(-25, -30), foot = p(-2, -37), toe = -1, footAngle = 100 },
            right = { hip = p(14, -9), knee = p(14.5, -32), foot = p(16.5, -53) },
        }
        return b
    end
    if mirror then
        local b = proneBody(dx, dy)
        local function m(q) return { 2 * dx - q[1], q[2] } end
        local L0, R0 = b.legs.left, b.legs.right
        b.legs = {
            -- the straight leg on the left now, toe down; the bent one on the
            -- right, its foot on its side: the heel by the other leg, the toe
            -- up and out, on the same side as the kneecap (US pinned crop)
            left = { hip = m(R0.hip), knee = m(R0.knee), foot = m(R0.foot), toe = "down" },
            right = { hip = m(L0.hip), knee = m(L0.knee), foot = m(L0.foot), toe = 1, footAngle = 78 },
        }
        return b
    end
    return {
        legs = {
            -- the thigh to the knee, then the shin turns its own way so the
            -- gaiter and boot show (left: back up-right; right: straight on)
            -- (maskdiff: our left leg sat ~7 px too far out left)
            left = { hip = p(-7, -8), knee = p(-21, -23), foot = p(-9, -46) },
            -- (the toe-down boot grew a wider end: foot 2 px lower so it
            -- stops short of the frame's top like the game's)
            right = { hip = p(10, -8), knee = p(12.5, -32), foot = p(16, -53) },
        },
        -- body space (helmet-relative), drawn under the arms and torso
        back = {
            { "lowerBack", 0, -24, 0 },
            { "beltBand", 0, -38, 0 },
            { "beltPouch", -14, -37.5, 0 },
            { "beltPouch", -7, -38, 0 },
            { "beltPouch", 7, -38, 0 },
            { "beltPouch", 14, -37.5, 0 },
            { "haversack", 0, -28.5, 0 },
        },
    }
end

local prone = proneBody(0, 0)
P.proneAim = {
    size = { 67, 126 },
    helmet = { 2.5, 38 }, body = { angle = 0 },
    legs = prone.legs, back = prone.back,
    -- left arm: down past the head, the forearm along the bottom to the stock;
    -- right arm folded flat beside the head, the hand on the grip under the
    -- head (only finger tips show round the helmet)
    left = { elbow = { -26, 42 }, hand = { 8.5, 57 }, grip = { map = "ball" } },
    right = { elbow = { 26, 26 }, foreFrom = { 25.5, 32 }, foreR = 4, crease = "edge",
        hand = { 12.5, 37 }, grip = { map = "wrap", under = true } },
}
P.proneFire = P.proneAim

-- the sarge's own prone hands (7x crop of sarge_proneAim): his bare front
-- forearm ends in a closed fist with no edge across the wrist, and of the
-- back hand a round knob shows past the helmet's lower right
P["proneAim@sarge"] = {
    size = P.proneAim.size, helmet = P.proneAim.helmet, body = P.proneAim.body,
    legs = P.proneAim.legs, back = P.proneAim.back,
    left = { elbow = { -26, 42 }, hand = { 7.5, 54 }, grip = { map = "fistEnd", merge = true } },
    right = { elbow = { 26, 26 }, foreFrom = { 25.5, 32 }, foreR = 4, crease = "edge",
        hand = { 14.5, 43 }, grip = { map = "knob", under = true } },
}
P["proneFire@sarge"] = P["proneAim@sarge"]

-- the Germans (family axis: Wehrmacht, officer, SS) lie with their own legs
local proneDE = proneBody(0, 0, false, true)
P["proneAim@axis"] = {}
for k, v in pairs(P.proneAim) do P["proneAim@axis"][k] = v end
P["proneAim@axis"].legs = proneDE.legs
P["proneFire@axis"] = P["proneAim@axis"]

local pin = proneBody(-4, 4, false, true) -- the shared pinned frame is the Germans'
-- (8x crops: in the shorter pinned frame the toe-down boot ends ~2 px below
-- the frame's top; at proneAim's length it ran off the edge)
pin.legs.right.foot = { pin.legs.right.foot[1], pin.legs.right.foot[2] + 3 }
P.pinned = {
    size = { 67, 115 },
    helmet = { -1.5, 42 }, body = { angle = 0 },
    legs = pin.legs, back = pin.back,
    -- hands clamped on the helmet: the elbows flung out wide, the forearms
    -- back under the upper arms to the head; only one hand shows, a round
    -- knob beside the helmet's foot (Germans: the right one)
    -- (that arm lies over the helmet, not under it: its forearm's
    -- edge cuts into the helmet's side and the hand sits on top)
    front = "right",
    -- (the arm lies UNDER the torso) drawn with the other arm; only
    -- where it crosses the helmet does it go on top
    frontUnderTorso = true,
    -- (no little cuts; 12x crop) the arm with the hidden hand is one
    -- smooth blob, its top edge level, its end ~7 px in from the frame's
    -- edge, and a black strip of shadow where it leaves the body
    left = { elbow = { -18, 36 }, hand = { -8, 42 }, grip = { hidden = true }, oneShape = true },
    extra = { { "pinShadow", 0, 0, 0 } },
    -- (on the German and SS frames: the forearm goes UNDER the upper
    -- arm, and a dark band shows on it along the upper arm's edge) the
    -- whole arm over the helmet, the upper arm's round end on top at the
    -- elbow
    -- (10x crop: the upper arm is foreshortened, a round lobe ~9 x 15 px at
    -- x 57-66 of the frame, so its shoulder point sits just inside it)
    right = { shoulder = { 25, 31.5 }, elbow = { 27, 35 }, radii = { 4.5, 4.5, 4.5 }, hand = { 15.5, 46.5 }, grip = { map = "knob" },
        upperTop = true },
}

-- (checked on the sprites: the US pinned frame has the legs the other
-- way round from proneAim: left straight, right bent; the German and officer
-- pinned frames keep proneAim's legs. The commando borrows the US frame.)
local pinUS = proneBody(-4, 4, true)
pinUS.legs.left.foot = { pinUS.legs.left.foot[1], pinUS.legs.left.foot[2] + 3 }
-- (8x crop: the bent leg's boot sits lower and further out, clear of the
-- straight leg's toe)
pinUS.legs.right.foot = { pinUS.legs.right.foot[1] + 2, pinUS.legs.right.foot[2] + 5 }
P["pinned@allied"] = {
    size = P.pinned.size, helmet = { P.pinned.helmet[1], P.pinned.helmet[2] }, body = { angle = 0 },
    legs = pinUS.legs, back = pinUS.back,
    -- (the US frame shows the left hand instead)
    front = "left",
    left = { elbow = { -31, 29 }, foreFrom = { -25, 33 }, hand = { -15.5, 48.5 }, grip = { map = "knob" }, foreTop = true },
    right = { elbow = { 24, 33 }, hand = { 5, 44 }, grip = { hidden = true } },
}

-- ducking: head tucked low at the front, back hunched up behind it, arms
-- flung out to the sides with the hands spread
P.pinCover = {
    helmet = { -5, 13 }, body = { angle = 0 },
    -- (hunched over, more of his kit shows on his back) the hunched
    -- back rises behind the pack; on it the belt pouches either side, the
    -- haversack over the pack, the canteen on top (kit.crouchGear replaces
    -- this list for kits with other gear: the Germans)
    back = { { "lowerBack", 0, -30, 0, rx = 16, ry = 13 } },
    gear = {
        { "beltPouch", -17, -33, 0 },
        { "beltPouch", 19, -34, 0 },
        { "haversack", 0, -31, 0 },
        { "haversackTop", 0, -38, 0 },
        { "canteen", -6, -45, 0 },
    },
    left = { elbow = { -28, -6 }, hand = { -27, 9 }, grip = { map = "palm" }, handAngle = 70 },
    right = { elbow = { 24, 2 }, hand = { 27, 13 }, grip = { map = "palm" }, handAngle = -70 },
}

-- the Germans duck differently (luminance dump of axis_pinCover, the
-- SS and officer frames match): the head lower in the frame; the left arm
-- out to the left and its forearm back along the bottom, the open hand
-- clamped on top of the helmet (wrist up, fingers down over the front); the
-- right arm straight out to the right, its open hand at the end, fingers
-- pointing on out
-- (the arms lie on top, and the forearm doesn't go under the helmet) the
-- left arm over everything, the helmet too, its forearm across
-- the head's foot to the hand on top; the right arm over the body and gear
P["pinCover@axis"] = {
    helmet = { -6, 20.5 }, body = { angle = 0 }, front = "left", over = { right = true },
    back = P.pinCover.back, gear = P.pinCover.gear,
    -- (the sleeve stops at the helmet's edge so the helmet still shows; the
    -- hand lies on it)
    left = { elbow = { -31, 17 }, hand = { -5, 25 }, grip = { map = "clamp", gap = 6 } },
    right = { elbow = { 15, 15 }, hand = { 27, 13 }, grip = { map = "pistolFree", flip = true }, handAngle = 5 },
}

-- Not rebuilt yet: attack (bigger lunge with the rifle).

-- the dead body: the front-view figure (script_dead.lua), its frame size
-- the game's (the officer's is taller for his cap)
-- The joints are for a man whose sheet has him in pieces (script_rig.lua: R.FALLEN), as the game's lie: on his back, one arm thrown
-- down and out, the other straight out, one knee bent outwards. Everything is as in the other poses, but seen from the front.
P.dead = { dead = true, size = { 94, 116 }, helmet = { -2.25, -30.05, 0.05 }, body = { angle = -2.3, x = -0.55, y = -0.25 }, waist = 2,
    left = { hand = { -35.95, -11.3 }, elbow = { -22.4, -18.25 }, settled = { -35.95, -11.3, -22.4, -18.25 }, grip = { map = "knuckles" }, wrist = 0.35, wide = { 1.23, 0.96, 0.99 }, cuff = 8 },
    right = { hand = { 36.75, -17.6 }, elbow = { 21, -20.3 }, settled = { 36.75, -17.6, 21, -20.3 }, grip = { map = "palm" }, wrist = -1.8, wide = { 0.96, 0.84, 0.91 }, cuff = 9.1 },
    legs = { left = { hip = { -7.8, 12.5 }, knee = { -8.5, 26.45 }, foot = { -10.95, 42.15 }, wide = { 0.96, 0.94, 0.92 }, toe = -1 },
        right = { hip = { 6.7, 13.35 }, knee = { 14.5, 26.1 }, foot = { 6.2, 41.55 }, wide = { 1.1, 0.94, 1.01 }, toe = 1 } } }
P["dead@officer"] = { dead = true, size = { 94, 123 } }
P["dead@volks"] = { dead = true, size = { 94, 118 } }

local function clone(t)
    local out = {}
    for k, v in pairs(t) do out[k] = type(v) == "table" and clone(v) or v end
    return out
end

-- Volkssturm uses the German motion set, with a few different crops and
-- a compact guard. Its fists point forward even though volks_parry faces up.
P["parry@volks"] = {
    size = { 49, 57 }, scale = 0.86, helmet = { -0.7, 2.6 }, body = { angle = 0 }, hideArmband = true,
    left = { elbow = { -17, 5 }, hand = { -17, 21 }, grip = { map = "mitten" }, handAngle = 0 },
    right = { elbow = { 17, 5 }, hand = { 17, 21 }, grip = { map = "mitten" }, handAngle = 0 },
}
P["idle@volks"] = clone(P.idle)
P["idle@volks"].helmet = { 2.8, -1.1, -3.5 }
P["aim@volks"] = clone(P.aim)
P["aim@volks"].helmet = { 1.8, 0, -1.2 }
P["fire@volks"] = P["aim@volks"]
P["call@volks"] = {
    helmet = { 12, 1.7, -9 }, body = { angle = -5 }, gearFlip = true, hideArmband = true,
    left = { elbow = { -9.8, -1.2 }, hand = { -1.7, 24 }, grip = { map = "fistSide" }, handAngle = 35 },
    right = { elbow = { 31, -2.5 }, hand = { 36.7, 10 }, grip = { map = "knuckles" }, handAngle = -20 },
    props = { { "radio", -0.8, 18.7, -42, w = 16, h = 14, layer = "mid" } },
}
P["proneAim@volks"] = clone(P["proneAim@axis"])
P["proneAim@volks"].back = { { "lowerBack", 0, -25, 0 } }
P["proneAim@volks"].legs.left.knee[1] = -22
P["proneAim@volks"].legs.right.foot[2] = -56
P["proneAim@volks"].left.elbow[1] = -24.5
P["proneAim@volks"].left.hand[2] = 55
P["proneFire@volks"] = P["proneAim@volks"]
P["pinned@volks"] = clone(P.pinned)
P["pinned@volks"].size = { 67, 116 }
P["pinned@volks"].back = P["proneAim@volks"].back
P["pinned@volks"].legs.left.knee[1] = -22.5
P["pinned@volks"].legs.right.foot[2] = -51.5
P["pinned@volks"].right.elbow[1] = 25.8
P["pinned@volks"].extra = nil
P["pinCover@volks"] = clone(P["pinCover@axis"])
P["bazooka3@volks"] = clone(P["bazooka3@axis"])
P["bazooka3@volks"].size = { 82, 72 }
P["bazooka3@volks"].scale = 0.94
P["faustToss@volks"] = P["bazooka3@volks"]
-- Leave room for the full hand shapes in the narrower Volkssturm crops.
P["fragThrow1@volks"] = clone(P.fragThrow1)
P["fragThrow1@volks"].size = { 54, 59 }
P["fragThrow1@volks"].scale = 0.85
P["fragThrow2@volks"] = clone(P.fragThrow2)
P["fragThrow2@volks"].scale = 0.91
P["fragThrow2@volks"].helmet[1] = 4.7
P["fragThrow2@volks"].right.hand[1] = 22
P["fragThrow3@volks"] = clone(P.fragThrow3)
P["fragThrow3@volks"].size = { 63, 74 }
P["fragThrow3@volks"].scale = 0.9

-- (4x grids of luft_idle / aim / reload3 and the ground frames: the helmet
-- centre is a few pixels away from the shared pose. The rifle grips still
-- sit against the weapon, whose draw offset comes from the game.)
P["idle@luft"] = clone(P.idle)
P["idle@luft"].helmet = { 2.9, -1.7, 0 }
P["aim@luft"] = clone(P.aim)
P["aim@luft"].helmet = { -1.1, -1.8, 0 }
P["fire@luft"] = P["aim@luft"]
P["reload3@luft"] = clone(P.reload3)
P["reload3@luft"].helmet = { -7.2, -0.9, -31 }
P["reload6@luft"] = clone(P.reload6)
P["reload6@luft"].left.hand = { -8.8, 42 }
P["reload6@luft"].left.grip = { map = "hook" }
P["reload6@luft"].left.handAngle = 210
P["proneAim@luft"] = clone(P["proneAim@axis"])
P["proneAim@luft"].helmet = { 1, 38.7 }
P["proneAim@luft"].size = { 67, 127 }
P["proneAim@luft"].legs.left.knee = { -22, -29 }
P["proneAim@luft"].legs.right.foot = { 16.5, -57 }
P["proneFire@luft"] = P["proneAim@luft"]
P["pinned@luft"] = clone(P.pinned)
P["pinned@luft"].helmet = { 3.6, 42.3 }
P["pinned@luft"].size = { 67, 116 }
P["pinned@luft"].legs.left.knee = { -24, -25 }
P["pinned@luft"].legs.right.foot = { 13.2, -53.5 }
P["pinCover@luft"] = clone(P["pinCover@axis"])
P["pinCover@luft"].helmet = { -1.3, 16.8 }
P["pinCover@luft"].left.hand = { -5.5, 24.1 }
P["pinCover@luft"].right.hand = { 27.6, 12.7 }

-- (4x crops of luft_attack2 and luft_unjam2: the motion marks are part of
-- these frames. Give them their own shapes beside the shared body poses.)
P["attack2@luft"] = clone(P.attack3)
P["attack2@luft"].extra = { { "swing", 0, 0, 0 } }
P["unjam2@luft"] = clone(P.unjam2)
P["unjam2@luft"].right.elbow = { 13, -24 }
P["unjam2@luft"].extra = { { "jamCase", 12, 16.5, 8 }, { "jamCase", 22, 8.5, 4 },
    { "jamTrail", 15.5, 21.5, 22 }, { "jamTrail", 26, 12.5, -6 } }
P["attack2@volks"] = clone(P["attack2@luft"])
P["unjam2@volks"] = clone(P["unjam2@luft"])

-- (luft_parry, 58x57: turn the original guard 180 degrees so its fists
-- point along +y, the forward direction before the game applies rotation.
-- Both compact guards scale slightly to fit their original frame.)
P["parry@luft"] = {
    size = { 58, 57 }, scale = 0.96, helmet = { 0.2, 2.8 }, body = { angle = 0 },
    left = { elbow = { -16.1, 3.5 }, hand = { -16.6, 21.8 }, grip = { map = "mitten" }, handAngle = 0 },
    right = { elbow = { 16.3, 3.5 }, hand = { 17.4, 21.7 }, grip = { map = "mitten" }, handAngle = 0 },
}

-- (luft_bazooka2 / 3: both hands spread, with frame 2 flipped vertically.
-- main.lua also loads the third image under luft_faustToss.)
P["bazooka3@luft"] = {
    size = { 82, 72 }, helmet = { -10.6, -6.5 }, body = { angle = -45 }, gearFlip = true,
    left = { elbow = { -15, 13 }, hand = { -2.5, 27 }, grip = { map = "spread" }, handAngle = 21 },
    right = { elbow = { 16, -17 }, hand = { 33, -13.6 }, grip = { map = "spread" }, handAngle = -83 },
}
P["bazooka2@luft"] = { size = { 90, 84 }, flipY = P["bazooka3@luft"] }
P["faustToss@luft"] = P["bazooka3@luft"]

-- (luft_fragThrow: same motions on larger frames, with the throwing hand
-- raised farther out. luft_mortar4 is a tighter crop of the last pose.)
P["fragThrow1@luft"] = clone(P.fragThrow1)
P["fragThrow1@luft"].size = { 65, 67 }
P["fragThrow1@luft"].helmet = { -2.5, 1.6 }
P["fragThrow1@luft"].right.hand = { 17.6, 26 }
P["fragThrow2@luft"] = clone(P.fragThrow2)
P["fragThrow2@luft"].size = { 74, 72 }
P["fragThrow2@luft"].helmet = { 2.4, 4 }
P["fragThrow2@luft"].left.hand = { -31.5, -24.5 }
P["fragThrow2@luft"].right.hand = { 21.2, 28.5 }
P["fragThrow3@luft"] = clone(P.fragThrow3)
P["fragThrow3@luft"].size = { 70, 84 }
P["fragThrow3@luft"].helmet = { -2, -6.7 }
P["fragThrow3@luft"].left.hand = { -17.3, 33 }
P["fragThrow3@luft"].right.hand = { 28.3, -13 }
P["fragThrow3@luft"].extra = { { "cuff", -19, 25.5, -6 } }
P["mortar4@luft"] = clone(P.mortar4)
P["mortar4@luft"].size = { 71, 67 }
P["mortar4@luft"].helmet = { 3.6, 10.5, 26.4 }
P["mortar4@luft"].left.hand = { -27.1, -18.8 }
P["mortar4@luft"].left.elbow = { -7, -16 }
P["mortar4@luft"].right = { elbow = { -0.5, 27.5 }, hand = { -18.5, 26 }, grip = { map = "fistSide" } }
P["mortar4@luft"].props = { { "mortar", -22, 7, 0, base = 22 } }

-- (feld_idle / aim / parry: keep the forward guard and the weapon grip
-- offsets. The helmet sits slightly lower in the Feld ready poses.)
P["idle@feld"] = clone(P.idle)
P["idle@feld"].helmet = { 2.3, 0.8, -4 }
P["idle@feld"].right.elbow = { 26.2, -4.5 }
P["idle@feld"].right.foreFrom = { 26.2, 0.8 }
P["aim@feld"] = clone(P.aim)
P["aim@feld"].helmet = { -0.3, 0.4, -2 }
P["fire@feld"] = P["aim@feld"]
P["parry@feld"] = {
    helmet = { 0.7, 1, 0 }, body = { angle = 0 },
    left = { elbow = { -17, 5 }, hand = { -16.5, 23 }, grip = { map = "mitten" }, handAngle = 0 },
    right = { elbow = { 17, 5 }, hand = { 17.5, 23 }, grip = { map = "mitten", flip = true }, handAngle = 0 },
}
P["attack2@feld"] = clone(P["attack2@luft"])
P["unjam2@feld"] = clone(P["unjam2@luft"])

-- (feld_proneAim / pinned: the longer frames show the coat down to the
-- knees. The wider pinned crop leaves more room for the curled boot.)
P["proneAim@feld"] = clone(P["proneAim@luft"])
P["proneAim@feld"].size = { 65, 126 }
P["proneAim@feld"].scale = 0.975
P["proneAim@feld"].helmet = { 1.5, 39 }
P["proneAim@feld"].back = { { "lowerBack", 0, -25, 0 } }
P["proneAim@feld"].legs.left.knee = { -22, -31 }
P["proneAim@feld"].legs.left.foot = { -9, -46 }
P["proneAim@feld"].legs.right.foot = { 18, -56.5 }
P["proneAim@feld"].left.hand = { 8.5, 55.5 }
P["proneAim@feld"].right.elbow = { 25, 27 }
P["proneFire@feld"] = P["proneAim@feld"]
P["pinned@feld"] = clone(P.pinned)
P["pinned@feld"].size = { 75, 122 }
P["pinned@feld"].helmet = { 0.8, 42 }
P["pinned@feld"].back = P["proneAim@feld"].back
P["pinned@feld"].legs.left.knee = { -25.5, -26 }
P["pinned@feld"].legs.left.foot = { -13, -45 }
P["pinned@feld"].legs.right.foot = { 15, -55 }
P["pinCover@feld"] = clone(P["pinCover@axis"])
P["pinCover@feld"].helmet = { -1, 15.5 }
P["pinCover@feld"].left.hand = { -1, 25 }
P["pinCover@feld"].right.elbow = { 17, 10 }
P["pinCover@feld"].right.hand = { 26, 12 }

-- (feld_observe, 64x61: binoculars at the top of the crop, shoulders and
-- belt below the helmet. The throwing and mortar frames also have own crops.)
P["observe@feld"] = {
    size = { 64, 61 }, helmet = { -1.5, 0.5, 178 }, body = { angle = 180 },
    left = { elbow = { 20.5, 1.5 }, hand = { 23.2, -4.5 }, grip = { map = "mitten" }, handAngle = 190 },
    right = { elbow = { -23, 0 }, hand = { -11.5, -18 }, grip = { map = "fistBino" }, handAngle = 180 },
    props = { { "binoculars", -1.5, -18, 180, w = 17, len = 18 } },
}
local feldActionCrops = {
    fragThrow1 = { base = P["fragThrow1@luft"], size = { 68, 74 }, scale = 0.98 },
    fragThrow2 = { base = P["fragThrow2@luft"], size = { 77, 72 }, scale = 0.97 },
    fragThrow3 = { base = P["fragThrow3@luft"], size = { 76, 89 } },
    mortar1 = { size = { 68, 55 }, scale = 0.83 },
    mortar2 = { size = { 68, 56 }, scale = 0.89 },
    mortar3 = { size = { 68, 53 }, scale = 0.87 },
    mortar4 = { base = P["mortar4@luft"], size = { 71, 67 }, scale = 0.9 },
}
for name, crop in pairs(feldActionCrops) do
    local pose = clone(crop.base or P[name])
    pose.size, pose.scale = crop.size, crop.scale
    P[name .. "@feld"] = pose
end
P["mortar4@feld"].right.hand[2] = 24.5

-- (feld_bazooka1 / 2: the tube points down in these frames; bazooka3 is
-- also loaded as feld_faustToss.)
P["bazooka1@feld"] = clone(P["bazooka1@axis"])
P["bazooka1@feld"].helmet = { 3.5, 0.5, 2 }
P["bazooka1@feld"].left.hand = { 13, 13 }
P["bazooka1@feld"].props = { { "panzerfaust", 14, -8, 0, len = 27, head = 17, layer = "mid" } }
P["bazooka2@feld"] = clone(P["bazooka1@feld"])
P["bazooka2@feld"].props[1].fired = true
P["bazooka@feld"] = { size = { 69, 79 }, scale = 0.96, flipY = P["bazooka1@feld"] }
P["bazooka3@feld"] = clone(P["bazooka3@luft"])
P["bazooka3@feld"].size = nil
P["faustToss@feld"] = P["bazooka3@feld"]

-- (jager_idle / aim: the cap lies lower than the rifleman's helmet.)
P["idle@jager"] = clone(P.idle)
P["idle@jager"].helmet = { 3.6, 0.9, -5 }
P["aim@jager"] = clone(P.aim)
P["aim@jager"].helmet = { 1.9, 1.2, -9 }
P["fire@jager"] = P["aim@jager"]
P["jagerMove@jager"] = {
    helmet = { -0.6, 5.6, -4 }, body = { angle = 20 }, gearFlip = true,
    -- Screen left: raised elbow above a hanging forearm, with the thumb turned in.
    left = { shoulder = { -14.5, -15.6 }, elbow = { -21.5, -12.6 }, hand = { -21.5, 2.2 },
        radii = { 4.8, 4.6, 3.2 }, upperTop = true, grip = { map = "jagerRunOpen" }, handAngle = -7 },
    -- Screen right: elbow tucked low, forearm angled back up to the fist.
    right = { shoulder = { 13.8, -3 }, elbow = { 17.5, 1.1 }, hand = { 32, 0 },
        radii = { 5, 6.4, 3.1 }, grip = { map = "jagerRunFist" }, handAngle = -32 },
    extra = { { "knobSteel", 5.5, -14.3, 0, rx = 2.4 } },
}
-- (jager_parry, 49x57: the stock guard faces up; turn it to face forward.)
P["parry@jager"] = clone(P["parry@volks"])
P["parry@jager"].scale = 0.84
P["attack2@jager"] = clone(P["attack2@luft"])
P["unjam2@jager"] = clone(P["unjam2@luft"])

-- (jager_proneAim / pinned: the raised boot and knee have the Luftwaffe
-- shape; Jäger wears shorter boots and carries the roll lower on his back.)
P["proneAim@jager"] = clone(P["proneAim@luft"])
P["proneAim@jager"].scale = 0.96
P["proneAim@jager"].helmet = { 1.1, 37.1 }
P["proneAim@jager"].back = { { "lowerBack", 0, -24, 0, rx = 14, ry = 19 } }
P["proneAim@jager"].left.hand = { 8.4, 55.7 }
P["proneFire@jager"] = P["proneAim@jager"]
P["pinned@jager"] = clone(P["pinned@volks"])
P["pinned@jager"].scale = 0.95
P["pinned@jager"].back = P["proneAim@jager"].back
P["pinCover@jager"] = clone(P["pinCover@axis"])
P["pinCover@jager"].helmet = { -1.3, 18.3 }
P["pinCover@jager"].left.hand = { -1.2, 25.1 }
P["pinCover@jager"].right.hand = { 27.4, 13.5 }
P["dead@jager"] = { dead = true, size = { 94, 120 } }

-- (jager_fragThrow / mortar4: the actions use smaller native canvases.)
P["fragThrow1@jager"] = clone(P["fragThrow1@volks"])
P["fragThrow1@jager"].size = { 53, 63 }
P["fragThrow1@jager"].scale = 0.82
P["fragThrow2@jager"] = clone(P["fragThrow2@volks"])
P["fragThrow2@jager"].size = { 66, 67 }
P["fragThrow2@jager"].scale = 0.85
P["fragThrow3@jager"] = clone(P["fragThrow3@volks"])
P["fragThrow3@jager"].size = { 63, 76 }
P["fragThrow3@jager"].helmet[1] = -1.7
P["fragThrow3@jager"].left.elbow[1] = -22.1
P["mortar4@jager"] = clone(P["mortar4@feld"])
P["mortar4@jager"].size = { 68, 60 }
P["mortar4@jager"].scale = 0.81
P["bazooka3@jager"] = clone(P["bazooka3@luft"])
P["bazooka3@jager"].scale = 0.91
P["faustToss@jager"] = P["bazooka3@jager"]

-- Sarge shares the officer's pistol stance, dressed in his own kit.
-- Build each frame in the reference coordinates, then turn the sequence down.
P["sidearmAim@sarge"] = clone(P["pistol@officer"])
-- The off hand swings wide while the Thompson turns from front to back.
P["sidearmAim@sarge"].size = { 99, 127 }
P["sidearmAim@sarge"].left.sleeveShape = nil
P["sidearmAim@sarge"].left.grip = { map = "sidearmGrip", merge = true }
-- Keep the muzzle in place and extend the rear of the slide over the thumb
-- so the grip stays seated through the whole sequence.
P["sidearmAim@sarge"].props = {
    { "pistol", -1.2, -7.5, 0, hand = "left", len = 15.8, layer = "top" },
}
P["sidearmAim@sarge"].right.grip = { map = "fistEnd", merge = true }
P["sidearmAim@sarge"].right.handAngle = 150
P["sidearmAim@sarge"].heldWeapon = { hand = "right", angle = -75 }
P["sidearmDraw@sarge"] = clone(P["sidearmAim@sarge"])
P["sidearmDraw@sarge"].left.elbow = { 24.8, 13 }
P["sidearmDraw@sarge"].left.hand = { 20.6, -2.9 }
P["sidearmDraw@sarge"].left.handAngle = -12
P["sidearmDraw@sarge"].right.elbow = { -24, 28 }
P["sidearmDraw@sarge"].right.hand = { -32.52, 14.48 }
P["sidearmDraw@sarge"].right.handAngle = -35
P["sidearmDraw@sarge"].heldWeapon.angle = 95
P["sidearmRaise@sarge"] = clone(P["sidearmAim@sarge"])
P["sidearmRaise@sarge"].left.elbow = { 19, 4.2 }
P["sidearmRaise@sarge"].left.hand = { 16.7, -18 }
P["sidearmRaise@sarge"].left.handAngle = -5
P["sidearmRaise@sarge"].right.elbow = { -25, 25 }
P["sidearmRaise@sarge"].right.hand = { -20.66, 33.05 }
P["sidearmRaise@sarge"].right.handAngle = -108
P["sidearmRaise@sarge"].heldWeapon.angle = 18
P["sidearmFire@sarge"] = clone(P["sidearmAim@sarge"])
P["sidearmFire@sarge"].left.elbow = { 15.2, -0.8 }
P["sidearmFire@sarge"].left.hand = { 14.1, -28.6 }
P["sidearmFire@sarge"].left.handAngle = -2

-- Grip locations in the game's side-view weapon sprites.
local heldGrips = {
    tommy = { 70, 51 }, m3 = { 69, 51 }, mp40 = { 71, 51 }, mp41 = { 70, 51 },
    sten = { 72, 51 }, stenMKVI = { 72, 51 }, m38 = { 71, 53 }, ppsh41 = { 74, 51 },
    m1 = { 72, 51 }, matchGarand = { 72, 51 }, scopedGarand = { 72, 51 },
    m1Shorty = { 70, 51 }, t20 = { 72, 51 }, t22 = { 72, 51 },
    m1941 = { 72, 52 }, johnson = { 72, 54 }, bar = { 70, 52 },
    m1Carbine = { 72, 51 }, m2Carbine = { 72, 51 }, m1A1Carbine = { 72, 51 },
    m1CarbinePara = { 76, 52 }, m2A1Carbine = { 76, 52 }, m2CarbineA1 = { 75, 52 },
    springfield = { 71, 53 }, scopedSpringfield = { 71, 53 }, scopedEnfield = { 72, 51 },
    shotgun = { 70, 53 }, slamShotgun = { 70, 53 }, mas36 = { 71, 53 },
    k98 = { 68, 51 }, scopedK98 = { 68, 51 }, g98 = { 74, 54 }, g33 = { 72, 51 },
    g43 = { 70, 53 }, fg42 = { 71, 51 }, stg44 = { 66, 51 }, irstg44 = { 66, 51 },
    svt40 = { 77, 55 }, vg15 = { 69, 54 }, bren = { 70, 51 }, zb26 = { 72, 54 },
    chauchat = { 74, 55 }, vicker = { 86, 49 }, m1919 = { 57, 51 },
    mg15 = { 73, 50 }, mg34 = { 108, 59 }, mg42 = { 72, 50 }, ["1917"] = { 72, 52 },
}

function P.heldWeaponOrigin(tag, width, height)
    local grip = heldGrips[tag]
    if grip then return grip[1], grip[2] end
    return width * 0.70, height * 0.51
end

-- Fallschirmjäger (fj_proneAim / pinned): keep the kit's olive helmet in
-- both frames. The prone aiming crop is narrower than pinned.
P["proneAim@fj"] = clone(P["proneAim@feld"])
P["proneAim@fj"].left.hand = { 7.5, 56.1 }
P["proneAim@fj"].legs.left.footAngle = 70
P["proneFire@fj"] = P["proneAim@fj"]
P["pinned@fj"] = clone(P["pinned@feld"])
P["pinned@fj"].right.hand = { 11.5, 45 }
P["pinned@fj"].legs.left.footAngle = 64
P["pinCover@fj"] = clone(P["pinCover@axis"])
P["pinCover@fj"].right.hand = { 26.4, 12.5 }
P["parry@fj"] = clone(P["parry@feld"])
P["pistol@fj"] = clone(P["pistol@officer"])
P["point@fj"] = clone(P["point@officer"])
for name, size in pairs({ mortar1 = { 68, 55 }, mortar2 = { 68, 56 },
    mortar3 = { 68, 53 }, mortar4 = { 71, 67 } }) do
    P[name .. "@fj"] = clone(P[name .. "@feld"])
    P[name .. "@fj"].size = size
end

-- (fj_fragThrow / frie_fragThrow: the same roomier set and long wind-up.)
for _, kit in ipairs({ "fj", "frie" }) do
    P["fragThrow1@" .. kit] = clone(P["fragThrow1@feld"])
    P["fragThrow1@" .. kit].left.radii = { 6, 6, 2 }
    P["fragThrow1@" .. kit].right.hand = { 15.5, 27.5 }
    local windup = clone(P["fragThrow2@feld"])
    windup.size = { 78, 75 }
    windup.left = { elbow = { -15, -26.5 }, hand = { -32.8, -24.8 },
        grip = { map = "fistDiag", gap = 0 }, handAngle = -50 }
    windup.right.hand = { 19, 29.2 }
    P["fragThrow2@" .. kit] = windup
    local release = clone(P["fragThrow3@feld"])
    release.left.elbow, release.left.hand = { -20, 6.8 }, { -15.2, 34.2 }
    release.right.elbow, release.right.hand = { 19, -13.5 }, { 30.4, -11.4 }
    release.extra = { { "cuff", -16.8, 26, -6 } }
    P["fragThrow3@" .. kit] = release
end

-- (vg_idle / aim: the rifle grips sit a little farther right than axis.)
P["idle@vg"] = clone(P.idle)
P["idle@vg"].left.hand = { -10.8, 10.9 }
P["idle@vg"].right.hand = { 14.9, 23.6 }
P["aim@vg"] = clone(P.aim)
P["aim@vg"].helmet = { 2, -0.7, -1.2 }
P["aim@vg"].left.hand = { -14, -2.5 }
P["aim@vg"].right.hand = { -6.7, 17.4 }
P["fire@vg"] = P["aim@vg"]
P["proneAim@vg"] = clone(P["proneAim@volks"])
P["proneAim@vg"].size = { 67, 126 }
P["proneFire@vg"] = P["proneAim@vg"]
P["pinned@vg"] = clone(P["pinned@volks"])
P["pinned@vg"].right.hand = { 13.4, 50 }
P["pinned@vg"].left.hand = { -23.3, 47 }
P["pinned@vg"].left.grip = { map = "knob", under = true }
P["pinCover@vg"] = clone(P["pinCover@axis"])
P["pinCover@vg"].helmet = { -4.4, 19 }
P["pinCover@vg"].right.hand = { 27.5, 11 }
P["dead@vg"] = { dead = true, size = { 94, 118 } }
-- As with Luftwaffe, turn the compact guard to face forward in game.
P["parry@vg"] = clone(P["parry@luft"])
P["parry@vg"].size = { 58, 59 }
P["fragThrow2@vg"] = clone(P.fragThrow2)
P["fragThrow2@vg"].scale = 0.94
P["fragThrow3@vg"] = clone(P.fragThrow3)
P["fragThrow3@vg"].size = { 70, 85 }
P["fragThrow3@vg"].left.elbow = { -21, 6 }
P["fragThrow3@vg"].left.hand = { -18, 30.5 }
P["fragThrow3@vg"].right.elbow = { 16.8, -16 }
P["fragThrow3@vg"].right.hand = { 27.5, -15 }
P["pistol@vg"] = clone(P["pistol@officer"])
P["pistol@vg"].size = { 58, 92 }
P["pistol@vg"].left.hand = { 14, -29.2 }
P["pistol@vg"].right.hand = { -24.5, 38.3 }
P["pistol@vg"].props[1][2] = -2
for _, name in ipairs({ "point", "rally1", "rally2", "rally3" }) do
    P[name .. "@vg"] = clone(P[name .. "@officer"])
end

-- (frie_proneFire is the proneAim sprite flipped top to bottom.) Keep the
-- hand at the base of the helmet visible on the shorter, wider aim canvas.
P["proneAim@frie"] = clone(P["proneAim@feld"])
P["proneAim@frie"].size = { 67, 123 }
P["proneAim@frie"].back = {
    { "seat", 0, 0, 0 }, { "waistBelt", 1.5, -40, -3 }, { "lowerBack", 0, -25, 0 },
}
P["proneAim@frie"].left.hand = { 9.4, 54 }
P["proneAim@frie"].right.hand = { 14.8, 45.3 }
P["proneAim@frie"].right.grip = { map = "knob", under = true }
P["proneAim@frie"].legs.left.footAngle = 70
P["proneFire@frie"] = { size = { 67, 123 }, flipY = P["proneAim@frie"] }
P["pinned@frie"] = clone(P["pinned@fj"])
P["pinned@frie"].back = clone(P["proneAim@frie"].back)
P["pinned@frie"].right.hand = { 10.8, 45.3 }
P["pinCover@frie"] = clone(P["pinCover@fj"])
P["parry@frie"] = clone(P["parry@feld"])
P["parry@frie"].left.hand = { -18.5, 23.5 }

for _, kit in ipairs({ "fj", "vg", "frie" }) do
    P["attack2@" .. kit] = clone(P["attack2@luft"])
    P["unjam2@" .. kit] = clone(P["unjam2@luft"])
    P["call@" .. kit] = clone(P["call@axis"])
    P["bazooka1@" .. kit] = clone(P["bazooka1@feld"])
    P["bazooka2@" .. kit] = clone(P["bazooka2@feld"])
    P["bazooka3@" .. kit] = clone(P["bazooka3@feld"])
    P["faustToss@" .. kit] = P["bazooka3@" .. kit]
end
P["bazooka3@vg"].size = { 82, 72 }
P["bazooka3@vg"].scale = 0.93

-- Infiltrator melee: draw the knife back, cut across the front, and return
-- to guard. The rifle stays slung on the cloak throughout the motion.
local function knifePose(base, rightArm)
    local pose = clone(base)
    rightArm.grip = { map = "knifeGrip" }
    pose.right = rightArm
    pose.props = { { "knife", -1.8, 0, 0, hand = "right" } }
    pose.slungWeapon = { 0, -21 }
    return pose
end
P["attack1@infiltrator"] = knifePose(P.attack1,
    { elbow = { 18.8, -19.2 }, hand = { 25.2, -10.8 }, handAngle = -137 })
P["attack2@infiltrator"] = knifePose(P.attack1,
    { elbow = { 33, 5 }, hand = { 22, 16 }, handAngle = -40 })
P["attack2@infiltrator"].helmet = { -5.7, -4.5, -16 }
P["attack2@infiltrator"].body.angle = -17
P["attack3@infiltrator"] = knifePose(P.attack3,
    { shoulder = { 6.5, 3.8 }, elbow = { -9.7, 27.8 }, hand = { -22.5, 12.5 }, handAngle = 50 })
P["attack4@infiltrator"] = knifePose(P.attack1,
    { elbow = { 17.8, -8.7 }, hand = { 12.7, 12.4 }, handAngle = -73 })

-- The French free leg swaps sides between proneAim and pinned. Both US
-- paratrooper and French sprites reuse the prone aim frame when firing.
P["idle@french"] = clone(P.idle)
P["idle@french"].helmet = { 3.9, 0.7, -3.5 }
P["proneAim@french"] = clone(P["pinned@allied"])
P["proneAim@french"].helmet = { 0, 42.6, -7 }
P["proneAim@french"].left.elbow = { -28, 29 }
P["proneAim@french"].left.foreFrom = { -26, 34 }
P["proneAim@french"].bandSide = "right"
-- The French aim frame borrows the US leg layout, but its free boot points
-- away from the straight leg and the planted leg reaches farther up-frame.
P["proneAim@french"].legs.right.toe = 1
P["proneAim@french"].legs.right.footAngle = 65
P["proneAim@french"].legs.left.foot[2] = P["proneAim@french"].legs.left.foot[2] - 4
P["proneAim@french"].back = { { "seat", 0, 0, 0 }, { "waistFold", 0, 0, 0 }, { "lowerBack", 0, -23, 0 } }
P["proneFire@french"] = P["proneAim@french"]
P["pinned@french"] = clone(P.pinned)
P["pinned@french"].helmet = { -0.6, 40.8, 5 }
P["pinned@french"].bandSide = "left"
P["pinned@french"].gearFlip = true
P["pinned@french"].back = { { "seat", 0, 0, 0 }, { "waistFold", 8, 0, -11 }, { "lowerBack", 0, -23, 0 } }
P["pinned@french"].legs.left.knee[1] = -23.2
P["pinned@french"].left.elbow = { -24, 30.5 }
P["pinned@french"].left.hand = { -11.6, 46.5 }
P["pinned@french"].left.grip = { map = "knob", under = true }
P["pinned@french"].left.oneShape = nil
P["pinned@french"].extra = nil
P["pinCover@french"] = clone(P.pinCover)
P["pinCover@french"].helmet = { -2.8, 10.6, -11.5 }
P["pinCover@french"].left.elbow = { -22, -11.8 }
P["pinCover@french"].left.hand = { -25.5, 5.2 }
P["pinCover@french"].right.hand = { 27.5, 11.3 }
P["proneAim@para"] = clone(P["proneAim@axis"])
P["proneAim@para"].size = { 67, 127 }
P["proneAim@para"].right.hand = { 14.5, 42.6 }
P["proneAim@para"].right.grip = { map = "knob", under = true }
P["proneAim@para"].back = { { "seat", 0, 0, 0 }, { "lowerBack", 0, -23, 0 } }
P["proneFire@para"] = P["proneAim@para"]
P["pinned@para"] = clone(P["pinned@allied"])
P["pinned@para"].left.elbow = { -25.5, 29 }
P["pinned@para"].left.foreFrom = { -23, 33 }
P["pinned@para"].back = P["proneAim@para"].back

for kit, bazookaWidth in pairs({ french = 66, para = 70 }) do
    P["dead@" .. kit] = { dead = true, size = { 94, 117 } }
    P["aim@" .. kit] = clone(P.aim)
    P["aim@" .. kit].helmet[1] = kit == "french" and 2.4 or 2.2
    P["aim@" .. kit].right.hand = { -5.6, 19.3 }
    P["fire@" .. kit] = P["aim@" .. kit]
    P["parry@" .. kit] = clone(P["parry@feld"])
    P["bazooka@" .. kit] = clone(P.bazooka)
    P["bazooka@" .. kit].size = { bazookaWidth, 94 }
    P["bazooka@" .. kit].helmet = { 3.8, 4.6, -3 }
    P["bazooka@" .. kit].props[1][2] = kit == "french" and -17.5 or -19.5
    P["bazookaFired@" .. kit] = clone(P.bazookaFired)
    P["bazookaFired@" .. kit].size = { 73, 90 }
    P["bazookaFired@" .. kit].right.elbow = { 23, 13.7 }
    P["bazookaFired@" .. kit].right.hand = { 26.7, 24.6 }
    P["bazookaFired@" .. kit].props[1][2] = -15.4
    local toss = clone(P.faustToss)
    toss.scale = nil
    toss.helmet[1] = kit == "french" and 9.0 or 5.9
    toss.left.hand = { kit == "french" and -37.3 or -40.2, -8.8 }
    toss.right.elbow = { 18, 16.5 }
    toss.right.hand = { kit == "french" and 0.8 or -2.6, 33.6 }
    local fired = clone(P.faustFired)
    fired.scale = nil
    fired.right.elbow = { 13, 15.5 }
    fired.props = { { "faust", -7.9, 22, 0, w = 5.9, len = 32 } }
    P["faustToss@" .. kit] = toss
    P["faustFired@" .. kit] = fired
    -- main.lua uses these same images for bazooka1..3.
    P["bazooka1@" .. kit] = fired
    P["bazooka2@" .. kit] = toss
    P["bazooka3@" .. kit] = toss
    P["call@" .. kit] = {
        helmet = { 13.3, -1.8, -8 }, body = { angle = -10 }, gearFlip = true,
        left = { elbow = { -12.7, -0.5 }, hand = { -6.9, 22 }, grip = { map = "fistDiag", gap = 0 }, handAngle = 33 },
        right = { elbow = { 30, -3.4 }, hand = { 38.4, 5 }, grip = { map = "knuckles" }, handAngle = -16 },
        props = { { "radio", -5.1, 17.6, -38, w = 19, h = 13 } },
    }
end
-- These versions hold the orders forward, with the free fist high and the
-- head tucked down by the paper. The map sits off the screen-right shoulder.
P["analyze@french"] = {
    helmet = { 7.4, 8.7, -8 }, body = { angle = -43 },
    left = { elbow = { -15.6, 21 }, hand = { 6.3, 31.5 }, grip = { map = "pinch" }, handAngle = 45 },
    right = { elbow = { 15.1, -22.5 }, hand = { 25.8, -18.6 }, grip = { map = "mitten" }, handAngle = -85 },
    props = { { "paper", 13, 26.4, 32, layer = "body" } },
}
P["analyze@para"] = clone(P["analyze@french"])
P["analyze@para"].helmet = { 8.4, 4.2, -3 }
P["analyze@para"].body.angle = -49
P["analyze@para"].left.hand = { 9.2, 29.2 }
P["analyze@para"].right.hand = { 24.9, -22 }
P["analyze@para"].props[1][2] = 15.2
P["analyze@para"].props[1][3] = 24.8
P["brief@french"] = {
    helmet = { -5.6, -0.9, -8 }, body = { angle = -40 },
    left = { elbow = { -27.5, 12 }, hand = { -10.6, 22.4 }, grip = { map = "pinch" }, handAngle = 34 },
    right = { elbow = { 4, -29 }, hand = { 16, -26 }, grip = { map = "mitten" }, handAngle = -83 },
    props = { { "map", 9.4, 11.2, 28, w = 49, h = 48, layer = "body" } },
}
P["brief@para"] = clone(P["brief@french"])
P["brief@para"].helmet = { 6, 4.6, -4 }
P["brief@para"].body.angle = -49
P["brief@para"].left.elbow = { -19, 16 }
P["brief@para"].left.hand = { 5.8, 27.5 }
P["brief@para"].right.hand = { 22.7, -23 }
P["brief@para"].props = { { "map", 18, 13, 21, w = 51, h = 47, layer = "body" } }
for name, size in pairs({ fragThrow1 = { 67, 67 }, fragThrow2 = { 77, 72 }, fragThrow3 = { 68, 84 } }) do
    P[name .. "@french"] = clone(P[name .. "@luft"])
    P[name .. "@french"].size = size
    P[name .. "@para"] = clone(P[name .. "@frie"])
end
P["pistol@french"] = { size = { 61, 98 }, flipY = clone(P["pistol@officer"]) }

-- The vehicle crew inherits German motions, with the cap, smaller rear
-- bag and a shorter prone crop. main.lua's move alias uses jagerMove.
P["proneAim@crew"] = clone(P["proneAim@axis"])
P["proneAim@crew"].size = { 67, 119 }
P["proneAim@crew"].helmet = { 2.2, 42 }
P["proneAim@crew"].left.hand = { 6.1, 52 }
P["proneAim@crew"].right.hand = { 13.8, 46.1 }
P["proneAim@crew"].right.grip = { map = "knob", under = true }
P["proneAim@crew"].back = { { "seat", 0, 0, 0 }, { "lowerBack", 0, -22.5, 0 } }
P["proneFire@crew"] = P["proneAim@crew"]
P["aim@crew"] = clone(P.aim)
P["aim@crew"].extra = { { "tentRoll", 20.9, -14.6, 68, rx = 9.6, ry = 2.8 } }
P["fire@crew"] = P["aim@crew"]
P["pinned@crew"] = clone(P.pinned)
P["pinned@crew"].back = P["proneAim@crew"].back
P["pinned@crew"].legs.left.knee[1] = -23
P["pinned@crew"].right.hand = { 14.2, 48.7 }
P["pinned@crew"].extra = nil
P["parry@crew"] = clone(P["parry@feld"])
P["fragThrow2@crew"] = clone(P.fragThrow2)
P["fragThrow2@crew"].size = { 67, 67 }
P["fragThrow3@crew"] = clone(P.fragThrow3)
P["fragThrow3@crew"].size = { 66, 75 }
P["fragThrow3@crew"].left.hand = { -19, 27.1 }
P["fragThrow3@crew"].right.hand = { 25.2, -18.6 }
P["faustToss@crew"] = clone(P["bazooka3@axis"])
P["jagerMove@crew"] = clone(P["jagerMove@jager"])
P["pistol@crew"] = { size = { 60, 93 }, scale = 0.93, flipY = clone(P["pistol@officer"]) }
P["pistol@crew"].flipY.right.hand = { -24.9, 41 }
P["point@crew"] = { size = { 63, 96 }, flipY = clone(P["point@officer"]) }
for name, size in pairs({ rally1 = { 61, 65 }, rally2 = { 65, 75 }, rally3 = { 68, 74 } }) do
    P[name .. "@crew"] = clone(P[name .. "@officer"])
    P[name .. "@crew"].size = size
end
for _, kit in ipairs({ "french", "para", "crew" }) do
    P["attack2@" .. kit] = clone(P["attack2@luft"])
    P["unjam2@" .. kit] = clone(P["unjam2@luft"])
end
P["attack2@french"].right.hand = { -8.5, 27.1 }
P["unjam2@crew"].right.hand = { 0.5, -8.2 }
for kit, offset in pairs({ french = { 3.9, 1.2 }, para = { 4, 0.2 }, crew = { -2.4, 2.1 } }) do
    for _, part in ipairs(P["unjam2@" .. kit].extra) do
        part[2], part[3] = part[2] + offset[1], part[3] + offset[2]
    end
end
-- Match the wrist centres frame by frame. The hand stays at the receiver
-- while the right sleeve folds at the elbow and the left hand changes grip.
local reloadWrists = {
    crew = {
        { 24.9, 2.5 }, { 24.9, 2.1 }, { 24.4, 2.2 }, { 24.8, 3 },
        { 26.3, 5.7 }, { 27.1, 2.5 }, { 26.2, 2.8 }, { 18, 1.1 },
        { 24.5, -13.5 }, { 16, 1.1 },
    },
    french = {
        { 26.5, 3.2 }, { 25.6, 1.2 }, { 25.3, 2.1 }, { 25.4, 2.1 },
        { 26.5, 3.4 }, { 26.6, 2 }, { 26.5, 2.1 }, { 17.1, 0.9 },
        { 23.3, -13.7 }, { 18.1, -1.1 },
    },
    para = {
        { 23.7, 2.5 }, { 25.8, 1.5 }, { 22.7, 2.5 }, { 23.7, 3.1 },
        { 27, 1.7 }, { 26.9, 3.8 }, { 26, 3.4 }, { 18.4, 0 },
        { 24.4, -11.5 }, { 17.4, -1 },
    },
}
local reloadLeftHands = {
    crew = {
        { -15.8, 22.5 }, { 19.4, 23.1 }, { -30.4, 35.1 }, { 1.2, 7.7 }, { 12.3, 19.4 },
        { -5.7, 31.5 }, { 13.8, 20.55 }, { 10.1, 22.7 }, { 10.4, 22.7 }, { 8.1, 22.7 },
    },
    french = {
        { -14.1, 23.5 }, { 19.6, 22.2 }, { -29.2, 34.8 }, { 1.2, 7.7 }, { 12.6, 17.8 },
        { -5.5, 30.4 }, { 14, 19.35 }, { 9.7, 22.6 }, { 9, 22.7 }, { 10.7, 20.7 },
    },
    para = {
        { -16.8, 22.5 }, { 20, 22.4 }, { -31.6, 34.9 }, { 1.2, 7.7 }, { 12.7, 15.8 },
        { -5.6, 32.6 }, { 13.5, 21.6 }, { 11.1, 21.7 }, { 10.4, 24.7 }, { 10.1, 20.9 },
    },
}
local receiverEarly, receiverHigh = { 16.7, -17.3 }, { 22, -19.8 }
local receiverFolded = { 23, -20.7 }
local reloadRightElbows = { receiverEarly, receiverEarly, receiverEarly, receiverEarly, receiverHigh,
    receiverHigh, receiverHigh, receiverFolded, { 13.8, -28.4 }, receiverFolded }
local reloadLeftGrips = { "reloadGrab", "hook", "hook", false, "hook",
    "reloadMagazine", "reloadMagazine", "reloadGrab", "reloadGrab", "reloadGrab" }
for kit, wrists in pairs(reloadWrists) do
    for frame, wrist in ipairs(wrists) do
        local name = "reload" .. frame
        local pose = clone(P[name])
        pose.right = {
            elbow = clone(reloadRightElbows[frame]), hand = wrist, radii = { 5.7, 4.7, 3.1 },
            grip = { map = "reloadReceiver" }, handAngle = frame == 9 and 12 or -6,
            foreTop = frame <= 7, upperTone = frame <= 7 and "uniformShade" or nil,
        }
        if frame <= 4 then
            pose.right.mid = { (wrist[1] + receiverEarly[1]) * 0.5 + 1.1, -10 }
        elseif frame <= 7 then
            pose.right.mid = { wrist[1] - 0.8, -11 }
        end
        pose.left.hand = reloadLeftHands[kit][frame]
        -- Frame four exposes only the sleeve beside the receiver.
        local grip = reloadLeftGrips[frame]
        pose.left.grip = grip and { map = grip } or { hidden = true }
        if frame == 1 then
            pose.left.handAngle = 0
        elseif frame == 2 or frame == 5 then
            pose.left.elbow = frame == 2 and { -8.5, 14.6 } or { -20.8, 9.7 }
            pose.left.foreFrom = frame == 2 and { -14.4, 12.2 } or { -14.8, 9.9 }
            if frame == 5 then pose.left.shoulder = { -19.5, -2.8 } end
            pose.left.foreR = 3.8
            pose.left.radii = { 5.7, 4.4, 3.1 }
            pose.left.crease = "fold"
        elseif frame == 6 or frame == 7 then
            pose.left.elbow = frame == 6 and { -12.8, 15.1 } or { -13.4, 13.8 }
            pose.left.radii = { 5.8, 4.7, 3.45 }
            pose.left.handAngle = frame == 6 and 3 or 4
            pose.extra = nil
        elseif frame >= 8 then
            -- The upper sleeves fold over the forearms as the rifle comes back up.
            pose.front = nil
            pose.left.elbow = { -14.1, 14.6 }
            pose.left.radii = { 5.7, 4.8, 3.4 }
            pose.left.upperTop = true
            pose.right.upperTop = true
            if frame ~= 9 then pose.right.mid = { wrist[1] + 4.4, -9.7 } end
        end
        P[name .. "@" .. kit] = pose
    end
end

-- order shown in the viewer
P.ORDER = { "idle", "aim", "fire", "jagerMove",
    "sidearmDraw", "sidearmRaise", "sidearmAim", "sidearmFire",
    "reload1", "reload2", "reload3", "reload4", "reload5", "reload6", "reload7", "reload8", "reload9", "reload10",
    "unjam1", "unjam2", "attack1", "attack2", "attack3", "attack4", "parry",
    "analyze", "brief", "call", "crew", "observe", "faustToss", "faustFired",
    "fragThrow1", "fragThrow2", "fragThrow3",
    "flare1", "flare2", "flare3", "flare4", "flare5", "flare6", "flare7",
    "mortar1", "mortar2", "mortar3", "mortar4", "bazooka", "bazookaFired",
    "bazooka1", "bazooka2", "bazooka3", "bazookaDitch", -- (German only)
    "pistol", "point", "rally1", "rally2", "rally3", -- (officer only)
    "handtohand1", "handtohand2", "handtohand3", "handtohand4", "faust1", "faust2", "faust3",
    "proneAim", "proneFire", "pinned", "pinCover", "dead" }

local ARM_KEYS = { "shoulder", "elbow", "foreFrom", "mid", "hand" }

-- The game rotates a downward-facing sprite to the soldier's heading.
-- Turn these source poses by 180 degrees in sprite space so the editor sees
-- the actual joint positions. Hand-local props turn with the hand.
local function faceDown(pose)
    local function halfTurn(angle)
        return (angle or 0) % 360 - 180
    end
    local function turnPoint(point)
        point[1], point[2] = -point[1], -point[2]
    end

    turnPoint(pose.helmet)
    if pose.helmet[3] then pose.helmet[3] = halfTurn(pose.helmet[3]) end
    pose.body.angle = halfTurn(pose.body.angle)
    for _, side in ipairs({ "left", "right" }) do
        local arm = pose[side]
        for _, key in ipairs(ARM_KEYS) do
            if arm[key] then turnPoint(arm[key]) end
        end
        arm.handAngle = halfTurn(arm.handAngle)
        if arm.sleeveShape then
            for i, value in ipairs(arm.sleeveShape) do arm.sleeveShape[i] = -value end
        end
    end
    for _, prop in ipairs(pose.props or {}) do
        if not prop.hand then
            prop[2], prop[3] = -prop[2], -prop[3]
            prop[4] = halfTurn(prop[4])
        end
    end
    if pose.heldWeapon then pose.heldWeapon.angle = halfTurn(pose.heldWeapon.angle) end
end

-- These kits share the original upward stance but the pistol sits at
-- different distances from the centre line. Keep the slide on the palm.
P["pistol@officer"].left.hand = { 11.1, -31.5 }
P["pistol@fj"].left.hand = { 11.1, -31.5 }
P["pistol@crew"].flipY.left.hand = { 12.8, -31.5 }
P["pistol@french"].flipY.left.hand = { 12.1, -31.5 }

for _, name in ipairs({ "sidearmDraw", "sidearmRaise", "sidearmAim", "sidearmFire" }) do
    faceDown(P[name .. "@sarge"])
end
for _, name in ipairs({ "pistol", "point", "rally1", "rally2", "rally3",
    "handtohand1", "handtohand2", "handtohand3", "handtohand4" }) do
    faceDown(P[name .. "@officer"])
end

-- Joint positions set by hand in the viewer's pose editor (script_poseEdits.lua,
-- loaded before this file) go over the poses above.
local function edited(key, j)
    local pose = P[key]
    if pose then
        -- whatever is no joint (hands, layers, things he holds)
        if j.more then
            local whole = soldierRig.merge(pose, j.more)
            for k in pairs(pose) do pose[k] = nil end
            for k, v in pairs(whole) do pose[k] = v end
        end
        if j.helmet then pose.helmet = { j.helmet[1], j.helmet[2], j.helmet[3] } end
        if j.body then
            pose.body = pose.body or {}
            pose.body.angle = j.body.angle
        end
        for _, side in ipairs({ "left", "right" }) do
            if j[side] and pose[side] then
                for _, k in ipairs(ARM_KEYS) do pose[side][k] = j[side][k] end
                pose[side].handAngle = j[side].handAngle
            end
            -- legs (prone states)
            local jl = j.legs and j.legs[side]
            if jl and pose.legs and pose.legs[side] then
                for _, k in ipairs({ "hip", "knee", "foot" }) do pose.legs[side][k] = jl[k] end
                pose.legs[side].footAngle = jl.footAngle
                pose.legs[side].toe = jl.toe
            end
        end
    end
end

for key, j in pairs(soldierPoseEdits or {}) do edited(key, j) end

-- Kit tweaks made after the pose-editor edits, so they build on them.
-- (sarge reload8, 8x crop: his front fist sits ~4 px further out along the
-- arm than the US one, with a bare stretch of forearm before it)
P["reload8@sarge"] = clone(P.reload8)
do
    local l = P["reload8@sarge"].left
    l.hand = { l.hand[1] + 4, l.hand[2] + 1 }
end
for key, j in pairs(soldierPoseEdits or {}) do if key == "reload8@sarge" then edited(key, j) end end

for key, pose in pairs(P) do -- firing is aiming a little further back: poses of their own, so that they can stand apart
    local kind, kit = key:match("^(%l-)[Ff]ire(@?.*)$")
    if kind and type(pose) == "table" and (kind == "" and P["aim" .. kit] == pose or kind == "prone" and P["proneAim" .. kit] == pose) then
        P[key] = clone(pose)
        P[key].follows = kind == "" and "aim" or "proneAim" -- a soldier's own aim still goes for both (script_sets.lua)
    end
end
-- The hands the game draws for one pose or a few, by the pieces a joined man may have for them. Without that piece it is the hand his grip says.
local MORTAR, FLARE = "handCup", { left = "handFlare" }
local HANDS = {
    unjam1 = { right = "handSplay" }, unjam2 = { right = "handSplay" }, attack1 = { right = "handSplay" }, attack2 = { right = "handSplay" }, attack3 = { right = "handSplay" }, attack4 = { right = "handSplay" },
    reload8 = { right = "handSplay" }, reload9 = { right = "handSplay" }, reload10 = { right = "handSplay" },
    reload4 = { left = "handFinger" }, reload5 = { right = "handOpen" }, reload6 = { right = "handOpen" }, reload7 = { left = "handSlim", right = "handOpen" },
    faustToss = { left = "handStar", right = "handStar" }, fragThrow3 = { left = "handStar" }, fragThrow2 = { left = "handFrag" }, faustFired = { right = "handTube" },
    bazooka = { right = "handTrigger" }, bazookaFired = { right = "handRing" }, brief = { left = "handEdge" }, call = { left = "handCall" },
    flare2 = FLARE, flare6 = FLARE, flare4 = { left = "handTwo" }, pinCover = { left = "handFar", right = "handFlat" }, pinned = { left = "handRest" }, proneAim = { right = "handWrap" }, proneFire = { right = "handWrap" },
    mortar1 = { left = "handShell", right = MORTAR }, mortar2 = { left = "handLow", right = MORTAR }, mortar3 = { left = "handDrop", right = MORTAR }, mortar4 = { left = "handRing", right = MORTAR },
}
for key, pose in pairs(P) do
    local name = type(pose) == "table" and key:match("^[^@]+")
    for side, hand in pairs(name and not pose.flipY and HANDS[name] or {}) do
        local arm, like = pose[side], P[name] and P[name][side]
        if arm and arm.grip and like and like.grip and arm.grip.map == like.grip.map and not arm.grip.hand then
            pose[side] = clone(arm)
            pose[side].grip.hand = hand
        end
    end
end

-- How a joined man stands (script_rig.lua: R.joinedPose). The poses above were traced for the simple parts, by eye and from small
-- frames; these are the same poses with the joints that lay a joined man on the game's own pictures, found by measuring: allied_*.png,
-- and axis_*.png where the Germans do something else. An elbow that hangs lies close to his body, with the forearm as the longer half.
-- wrist: how far the hand is bent against the forearm. Made with match.py of the modular-soldiers-art skill.
local STANDS = {
    idle = { helmet = { 3.85, 0.5, 8.35 }, body = { angle = -0.15, x = -0.35, y = -0.3 }, left = { hand = { -9.95, 8.15 }, elbow = { -21.5, -4.65 }, wrist = -7.9, wide = { 1.09, 1.18, 1.18 }, cuff = 4.3 }, right = { hand = { 12.3, 21.2 }, elbow = { 20.85, -0.45 }, wrist = -1.45, wide = { 1.09, 1.15, 1.08 }, cuff = 11.1 } },
    aim = { helmet = { -0.65, 0.2, 19.25 }, body = { angle = 43.45, x = -1.3, y = -0.75 }, left = { hand = { -11.1, -2.8 }, elbow = { -17.45, -17.95 }, wrist = -13.6, wide = { 1.08, 1.22, 1.19 }, cuff = 3.85 }, right = { hand = { -8.05, 18.2 }, elbow = { 8.3, 10.35 }, wrist = 13.65, wide = { 0.93, 1.11, 0.8 }, cuff = 4.35 } },
    fire = { helmet = { -0.7, -1.55, 17.65 }, body = { angle = 43.4, x = -1.35, y = -1 }, left = { hand = { -11.05, -4.85 }, elbow = { -17.2, -19.95 }, wrist = -13.75, wide = { 0.97, 1.26, 1.24 }, cuff = 3.5 }, right = { hand = { -8.05, 16.2 }, elbow = { 8.05, 8.6 }, wrist = 13.3, wide = { 0.93, 1.08, 0.8 }, cuff = 4.4 } },
    reload1 = { helmet = { -7.4, -0.75, -1 }, body = { angle = -43.7, x = 0.7, y = 0.6 }, left = { hand = { -14.45, 22.2 }, elbow = { -21.05, 12.5 }, wrist = -4.3, wide = { 0.95, 0.83, 1.25 }, cuff = 7 }, right = { hand = { 24.2, 2.3 }, elbow = { 14.75, -14.3 }, wrist = 6.15, wide = { 1.08, 0.77, 0.8 }, cuff = 6.75 } },
    reload2 = { helmet = { -7.35, -0.7, -18.75 }, body = { angle = -43.15, x = 0.65, y = 0.4 }, left = { hand = { 21.1, 22.85 }, elbow = { -3.3, 13.3 }, wrist = -0.5, wide = { 0.6, 0.8, 1 }, cuff = 6.7 }, right = { hand = { 24.25, 2.4 }, elbow = { 14.6, -14.4 }, wrist = 6.6, wide = { 1.1, 0.79, 0.81 }, cuff = 7 } },
    reload3 = { helmet = { -7.8, -0.5, 2.8 }, body = { angle = -43, x = 0.45, y = 0.45 }, left = { hand = { -33.85, 35.45 }, elbow = { -28.55, 15.05 }, wrist = 1.05, wide = { 0.82, 0.88, 1 }, cuff = 7 }, right = { hand = { 24.2, 2.55 }, elbow = { 14.3, -14.45 }, wrist = 7.25, wide = { 1.04, 0.8, 0.87 }, cuff = 7.15 } },
    reload4 = { helmet = { -7.25, -0.3, -17.45 }, body = { angle = -43.9, x = 0.6, y = 0 }, left = { hand = { 1.45, 9.35 }, elbow = { -12.85, 8 }, wrist = 13.2, wide = { 0.86, 0.89, 0.98 }, cuff = 7.15 }, right = { hand = { 24.35, 2.55 }, elbow = { 14.6, -14.6 }, wrist = 5.75, wide = { 1, 0.8, 0.8 }, cuff = 6.75 } },
    reload5 = { helmet = { -1.35, -2.6, -9.4 }, body = { angle = -43.35, x = 0.65, y = 0.65 }, left = { hand = { 15.1, 20.95 }, elbow = { -5.5, 13.85 }, wrist = 0.15, wide = { 1.09, 0.9, 0.99 }, cuff = 6.65 }, right = { hand = { 26.05, 2.1 }, elbow = { 20.95, -18.55 }, wrist = 11.2, wide = { 0.97, 0.79, 0.84 }, cuff = 6.9 } },
    reload6 = { helmet = { -1.45, -2.35, 8.8 }, body = { angle = -43.6, x = 0.7, y = 0.25 }, left = { hand = { -6.7, 34.3 }, elbow = { -13.85, 16.6 }, wrist = 8.9, wide = { 1.01, 0.82, 1.04 }, cuff = 5.3 }, right = { hand = { 25.45, 2.4 }, elbow = { 21.7, -17.8 }, wrist = 7.85, wide = { 0.92, 0.83, 0.99 }, cuff = 9.9 } },
    reload7 = { helmet = { -1.4, -2.45, -10.15 }, body = { angle = -43.6, x = 0.6, y = 0.3 }, left = { hand = { 13.8, 22.2 }, elbow = { -5.05, 14.3 }, wrist = 10.35, wide = { 1.12, 0.93, 0.97 }, cuff = 6.8 }, right = { hand = { 25.85, 2.4 }, elbow = { 21.55, -17.95 }, wrist = 9.2, wide = { 0.95, 0.83, 0.87 }, cuff = 8.15 } },
    reload8 = { helmet = { 0.55, -1.1, -10 }, body = { angle = -43.7, x = 0.65, y = 0.4 }, left = { hand = { 11.7, 22.8 }, elbow = { -10.85, 11.2 }, wrist = 0.45, wide = { 1.04, 1.13, 1.25 }, cuff = 11.25 }, right = { hand = { 18.75, 0.15 }, elbow = { 17.5, -20.25 }, wrist = 11, wide = { 1.17, 1.09, 0.96 }, cuff = 10.3 } },
    reload9 = { helmet = { -0.5, -0.05, -13.15 }, body = { angle = -44.2, x = 0.8, y = -0.15 }, left = { hand = { 10.7, 23.8 }, elbow = { -12.2, 12.2 }, wrist = 2.05, wide = { 1.05, 1.05, 1.25 }, cuff = 11.3 }, right = { hand = { 22.9, -14.05 }, elbow = { 9.5, -28.65 }, wrist = 10.75, wide = { 0.94, 1.25, 1.01 }, cuff = 10.1 } },
    reload10 = { helmet = { 0.5, -1.05, -12.55 }, body = { angle = -43.65, x = 0.75, y = 0.4 }, left = { hand = { 11.8, 22.8 }, elbow = { -11.6, 11.25 }, wrist = 2.55, wide = { 1.03, 1.05, 1.25 }, cuff = 11.25 }, right = { hand = { 18.7, 0.05 }, elbow = { 17.55, -20 }, wrist = 10.7, wide = { 1.15, 1.16, 0.98 }, cuff = 10.35 } },
    unjam1 = { helmet = { -11.45, -16.25, -11.3 }, body = { angle = -43.4, x = 0.75, y = 0.3 }, left = { hand = { -18.2, 6.1 }, elbow = { -24.85, -3.5 }, wrist = -4.05, wide = { 1, 0.83, 1.25 }, cuff = 7.1 }, right = { hand = { -2.7, -5.1 }, elbow = { 3.6, -25.05 }, wrist = 4.8, wide = { 1.25, 1.25, 1.19 }, cuff = 6.4 } },
    unjam2 = { helmet = { -12.25, -15.35, -1.2 }, body = { angle = -43.75, x = 0.65, y = 0.25 }, left = { hand = { -19.35, 7.6 }, elbow = { -26.05, -2.15 }, wrist = -3.35, wide = { 1.01, 0.81, 1.25 }, cuff = 7.3 }, right = { hand = { 7.05, -9.05 }, elbow = { 13.05, -30.7 }, wrist = 9.75, wide = { 1.18, 1.14, 1.04 }, cuff = 10.9 } },
    attack1 = { helmet = { -7.35, -0.75, 2.25 }, body = { angle = -43.9, x = 0.65, y = 0.45 }, left = { hand = { -14.45, 22.2 }, elbow = { -21.1, 12.4 }, wrist = -4.25, wide = { 1, 0.82, 1.25 }, cuff = 6.8 }, right = { hand = { 23.55, 4.65 }, elbow = { 14.4, -14.65 }, wrist = -1.35, wide = { 0.96, 0.79, 0.86 }, cuff = 6.65 } },
    attack2 = { helmet = { -14.95, -4.75, 7.3 }, body = { angle = 18.85, x = -0.35, y = 0.7 }, left = { hand = { -36.05, -6.95 }, elbow = { -27.4, -20.5 }, wrist = -7.6, wide = { 0.98, 0.8, 1.25 }, cuff = 6.45 }, right = { hand = { -5.95, 24.55 }, elbow = { 7.15, 7.75 }, wrist = -2.4, wide = { 1, 0.8, 0.83 }, cuff = 6.35 } },
    attack3 = { helmet = { -14.95, -4.75, 7.3 }, body = { angle = 18.85, x = -0.35, y = 0.7 }, left = { hand = { -36.05, -6.95 }, elbow = { -27.4, -20.5 }, wrist = -7.6, wide = { 0.98, 0.8, 1.25 }, cuff = 6.45 }, right = { hand = { -5.95, 24.55 }, elbow = { 7.15, 7.75 }, wrist = -2.4, wide = { 1, 0.8, 0.83 }, cuff = 6.35 } },
    attack4 = { helmet = { -7.35, -0.75, 2.25 }, body = { angle = -43.9, x = 0.65, y = 0.45 }, left = { hand = { -14.45, 22.2 }, elbow = { -21.1, 12.4 }, wrist = -4.25, wide = { 1, 0.82, 1.25 }, cuff = 6.8 }, right = { hand = { 23.55, 4.65 }, elbow = { 14.4, -14.65 }, wrist = -1.35, wide = { 0.96, 0.79, 0.86 }, cuff = 6.65 } },
    parry = { helmet = { -1.5, 1.35, -13.2 }, body = { angle = 3, x = 0.35, y = 0.2 }, left = { hand = { -16.95, 20.9 }, elbow = { -16.05, 6 }, wrist = 1.2, wide = { 0.8, 0.92, 1.18 }, cuff = 8.3 }, right = { hand = { 15.95, 20.9 }, elbow = { 14.85, 3.8 }, wrist = -1.5, wide = { 0.83, 1.1, 1.13 }, cuff = 8.1 } },
    analyze = { helmet = { -4.05, -13.2, -36.25 }, body = { angle = -16, x = -0.75, y = 0.35 }, left = { hand = { -14.2, 0.3 }, elbow = { -21.55, -8.75 }, wrist = -6.05, wide = { 1.38, 0.99, 1.2 }, cuff = 6.6 }, right = { hand = { 25.8, -18.6 }, elbow = { 15.05, -22.75 }, wrist = 1.9, wide = { 1.05, 0.99, 1.14 }, cuff = 5.7 } },
    brief = { helmet = { -3.05, -14.7, -13.85 }, body = { angle = -16.25, x = -0.5, y = 0.6 }, left = { hand = { -20.4, 10.35 }, elbow = { -25.1, -2.65 }, wrist = -20.15, wide = { 1.24, 1.19, 1.14 }, cuff = 6.45 }, right = { hand = { 26.8, -19.85 }, elbow = { 16.2, -23.95 }, wrist = 1.85, wide = { 1.04, 0.91, 1.03 }, cuff = 5.4 } },
    call = { helmet = { 7.6, 1.4, 37.55 }, body = { angle = -10.4, x = 0.25, y = -0.65 }, left = { hand = { -2.6, 6.75 }, elbow = { -11.3, 0.2 }, wrist = 25.55, wide = { 1.45, 1.24, 1.25 }, cuff = 6.7 }, right = { hand = { 34.4, 4.4 }, elbow = { 27.7, -4.9 }, wrist = 1.25, wide = { 0.87, 1.19, 1.02 }, cuff = 5.35 } },
    crew = { helmet = { -0.55, 9.45, 4.05 }, body = { angle = 0, x = 0, y = -0.75 } },
    observe = { helmet = { 9, -2.5, 16.7 }, body = { angle = -0.05, x = -0.3, y = -1.05 }, left = { hand = { -2, 11.4 }, elbow = { -7.4, -4.35 }, wrist = 5.35, wide = { 0.89, 1.01, 1.03 }, cuff = 3.6 }, right = { hand = { 33.8, 4.8 }, elbow = { 29.3, -5.9 }, wrist = 0.45, wide = { 1.02, 0.87, 1.14 }, cuff = 5.75 } },
    faustToss = { helmet = { 6.85, 1.1, -4.95 }, body = { angle = 42.9, x = -1.35, y = -0.45 }, left = { hand = { -33.75, -8.55 }, elbow = { -17.15, -13.45 }, wrist = 5.3, wide = { 1.02, 0.69, 0.99 }, cuff = 3.95 }, right = { hand = { -1.8, 23.35 }, elbow = { 11.8, 15.15 }, wrist = -5.3, wide = { 0.8, 0.79, 1.05 }, cuff = 4.4 } },
    faustFired = { helmet = { 1.25, 2.05, 11.7 }, body = { angle = 43.2, x = -1.85, y = -0.5 }, left = { hand = { -9.35, -1 }, elbow = { -16, -16.3 }, wrist = -11.7, wide = { 1.13, 1.25, 1.24 }, cuff = 6.8 }, right = { hand = { -2.8, 16.95 }, elbow = { 10, 13.55 }, wrist = -7, wide = { 0.88, 0.94, 1.25 }, cuff = 3.15 } },
    fragThrow1 = { helmet = { -1.2, -0.3, -1.25 }, body = { angle = 43.35, x = -1.45, y = -1.35 }, left = { hand = { -11.7, -3.75 }, elbow = { -18.5, -19.65 }, wrist = -13.65, wide = { 1.11, 1.21, 1.11 }, cuff = 7.4 }, right = { hand = { 17.75, 21.8 }, elbow = { 16, 10.5 }, wrist = 0.45, wide = { 1.2, 0.94, 1.04 }, cuff = 6 } },
    fragThrow2 = { helmet = { 6.25, 2.95, -18.65 }, body = { angle = 43.55, x = -1.2, y = -1.75 }, left = { hand = { -24.15, -26.1 }, elbow = { -6.3, -26.3 }, wrist = -9.15, wide = { 0.8, 0.79, 0.94 }, cuff = 6.5 }, right = { hand = { 25.3, 24.65 }, elbow = { 23.5, 13.45 }, wrist = 0.8, wide = { 1.19, 0.97, 1.19 }, cuff = 5.8 } },
    fragThrow3 = { helmet = { -6.95, -8.8, 8.4 }, body = { angle = -23.35, x = 1.2, y = 0.6 }, left = { hand = { -20.3, 26.75 }, elbow = { -23.65, 8.15 }, wrist = 3.05, wide = { 1.1, 0.77, 0.91 }, cuff = 4.9 }, right = { hand = { 23.3, -17.55 }, elbow = { 12.3, -20.45 }, wrist = 1.9, wide = { 1.02, 1.01, 1.05 }, cuff = 5.5 } },
    flare1 = { helmet = { -0.8, -1.8, -1.8 }, body = { angle = 43.3, x = -1.35, y = -1.25 }, left = { hand = { -11, -5.25 }, elbow = { -17.8, -20.9 }, wrist = -15.35, wide = { 1.13, 1.25, 1.05 }, cuff = 6.8 }, right = { hand = { 18.15, 20.45 }, elbow = { 16.15, 9.2 }, wrist = -0.6, wide = { 1.13, 0.91, 0.99 }, cuff = 5.75 } },
    flare2 = { helmet = { 10.2, -11.55, -15.8 }, body = { angle = 44, x = -1.4, y = -1.75 }, left = { hand = { -28.45, -15.2 }, elbow = { -15.7, -35.15 }, wrist = -8.65, wide = { 1.15, 0.77, 1.24 }, cuff = 10.2 }, right = { hand = { 29.15, 10.25 }, elbow = { 27.2, -0.9 }, wrist = 1.1, wide = { 1.05, 0.94, 1.11 }, cuff = 5.75 } },
    flare3 = { helmet = { -4.2, -9.4, 44.65 }, body = { angle = -25.2, x = 0.9, y = -1.8 }, left = { hand = { -23.2, 26.65 }, elbow = { -24.1, 2.1 }, wrist = -0.25, wide = { 1.25, 0.74, 0.99 }, cuff = 5.25 }, right = { hand = { 25.8, -22.05 }, elbow = { 14.5, -24.3 }, wrist = 0.35, wide = { 0.95, 0.96, 1.08 }, cuff = 5.65 } },
    flare4 = { helmet = { -7.2, -9.05, 41.65 }, body = { angle = -25.3, x = 0.9, y = -2.05 }, left = { hand = { -27.4, 15.95 }, elbow = { -26.5, 0.45 }, wrist = -3.9, wide = { 1.25, 0.78, 0.93 }, cuff = 8.5 }, right = { hand = { 22.8, -21.7 }, elbow = { 11.75, -24.5 }, wrist = -1.85, wide = { 1.23, 0.89, 1.19 }, cuff = 6.05 } },
    flare5 = { helmet = { -4.2, -9.4, 42.4 }, body = { angle = -25.3, x = 0.9, y = -1.85 }, left = { hand = { -23.2, 26.65 }, elbow = { -24.1, 2.2 }, wrist = -0.45, wide = { 1.26, 0.73, 1.01 }, cuff = 5 }, right = { hand = { 25.8, -22.05 }, elbow = { 14.65, -24.3 }, wrist = -0.25, wide = { 0.97, 0.96, 1.06 }, cuff = 5.7 } },
    flare6 = { helmet = { 10.2, -11.55, -17.35 }, body = { angle = 43.8, x = -1.4, y = -1.75 }, left = { hand = { -28.2, -15.5 }, elbow = { -15.25, -35.05 }, wrist = -10.1, wide = { 1.14, 0.78, 1.25 }, cuff = 10.25 }, right = { hand = { 29.15, 10.3 }, elbow = { 27.65, -0.9 }, wrist = -0.95, wide = { 1.23, 0.89, 1.08 }, cuff = 5.8 } },
    flare7 = { helmet = { -0.7, -1.8, -1.25 }, body = { angle = 43.3, x = -1.45, y = -1.25 }, left = { hand = { -11.05, -5.3 }, elbow = { -17.4, -20.75 }, wrist = -14.8, wide = { 1.13, 1.25, 1.19 }, cuff = 4.65 }, right = { hand = { 18.3, 20.3 }, elbow = { 16.25, 9.1 }, wrist = 3.2, wide = { 0.87, 1.02, 0.97 }, cuff = 5.5 } },
    mortar1 = { helmet = { 1.3, 3.8, 31.1 }, body = { angle = 86.8, x = 1.55, y = -2.8 }, left = { hand = { -13.75, -21.05 }, elbow = { 0.75, -18.45 }, wrist = -3.6, wide = { 1.03, 0.87, 0.8 }, cuff = 4.05 }, right = { hand = { -21.4, 19.05 }, elbow = { -0.6, 21.1 }, wrist = 4.15, wide = { 0.93, 0.82, 0.8 }, cuff = 10.55 } },
    mortar2 = { helmet = { 2.05, 3.7, 32.55 }, body = { angle = 87.8, x = 1.65, y = -2.9 }, left = { hand = { -21.8, -6.5 }, elbow = { -3.85, -11.85 }, wrist = 0.35, wide = { 0.8, 0.82, 1.01 }, cuff = 7.35 }, right = { hand = { -20.35, 19.3 }, elbow = { -0.8, 21.1 }, wrist = 3.95, wide = { 1.03, 0.79, 0.7 }, cuff = 7.4 } },
    mortar3 = { helmet = { 1.8, 3.8, 32.65 }, body = { angle = 87.3, x = 1.65, y = -2.9 }, left = { hand = { -21.15, 7.3 }, elbow = { -1.75, -10.7 }, wrist = -22.8, wide = { 0.84, 0.94, 0.79 }, cuff = 6.4 }, right = { hand = { -20.8, 18.95 }, elbow = { -0.7, 21.15 }, wrist = 3.75, wide = { 0.97, 0.83, 0.81 }, cuff = 11 } },
    mortar4 = { helmet = { 1.8, 3.7, 34.1 }, body = { angle = 86.5, x = 1.65, y = -2.65 }, left = { hand = { -20.4, -26.45 }, elbow = { -4.4, -23.9 }, wrist = -5.6, wide = { 0.95, 0.79, 0.99 }, cuff = 7.65 }, right = { hand = { -20.9, 19.1 }, elbow = { 1, 20.8 }, wrist = 5.6, wide = { 0.81, 0.87, 0.8 }, cuff = 10.95 } },
    bazooka = { helmet = { 0.05, 6.8, 15.55 }, body = { angle = 43.1, x = -1.25, y = -1 }, left = { hand = { -13.2, 9.6 }, elbow = { -16.4, -12.45 }, wrist = 12, wide = { 1.15, 1.26, 1.24 }, cuff = 6.45 }, right = { hand = { -8.25, 29.25 }, elbow = { 9.45, 18.05 }, wrist = -18.55, wide = { 0.83, 0.86, 1.06 }, cuff = 9.3 } },
    bazookaFired = { helmet = { 8.2, -1.3, -7.35 }, body = { angle = 44.5, x = -1.55, y = -1.4 }, left = { hand = { -6.05, -0.75 }, elbow = { -8.05, -20.5 }, wrist = 11, wide = { 0.8, 1.25, 1.18 }, cuff = 5.35 }, right = { hand = { 30.3, 24.85 }, elbow = { 25.65, 9.95 }, wrist = 4.9, wide = { 1.25, 0.79, 0.93 }, cuff = 7.5 } },
    pinCover = { helmet = { -5.15, 10.45, 15.7 }, body = { angle = -0.1, x = 0.3, y = -1.5 }, left = { hand = { -29.9, 2.55 }, elbow = { -25.3, -12.55 }, wrist = 22.2, wide = { 0.81, 0.86, 0.99 }, cuff = 7.6 }, right = { hand = { 25.3, 8.9 }, elbow = { 17.55, 0.85 }, wrist = 6.4, wide = { 0.79, 0.84, 1.25 }, cuff = 5.7 } },
    ["pinned@allied"] = { helmet = { -2.45, 43.95, 18.85 }, body = { angle = 0.35, x = 3.4, y = -0.4 }, left = { hand = { -14.8, 47.5 }, elbow = { -25.25, 33.35 }, wrist = -5.3, wide = { 0.84, 1.2, 0.91 }, cuff = 5.75 }, right = { hand = { -25.3, 33.4 }, elbow = { 4.4, 37.8 }, wrist = 1.85, wide = { 1.21, 1.09, 0.86 }, cuff = 6.65 }, legs = { left = { hip = { -5.2, -3.15 }, knee = { -11.4, -20.3 }, foot = { -16.9, -43.55 }, wide = { 1.35, 1.01, 1.25 } }, right = { hip = { 10.45, -2.35 }, knee = { 22.75, -18.6 }, foot = { 10.55, -37.7 }, footAngle = 73.2, wide = { 0.7, 1.09, 0.83 } } } },
    proneAim = { helmet = { 2.2, 38.2, 2.15 }, body = { angle = -0.45, x = 0.15, y = -0.65 }, left = { hand = { 6.55, 55.2 }, elbow = { -19.45, 41.6 }, wrist = -11.5, wide = { 0.6, 0.95, 1.11 }, cuff = 6.2 }, right = { hand = { 7.45, 43.85 }, elbow = { 25, 27.45 }, wrist = 5.5, wide = { 0.86, 1.24, 0.9 }, cuff = 5.9 }, legs = { left = { hip = { -9.3, -7 }, knee = { -22.45, -24.1 }, foot = { -10.7, -43.1 }, footAngle = 70.2, wide = { 0.69, 1.11, 0.8 } }, right = { hip = { 5.45, -9.05 }, knee = { 11.8, -26.55 }, foot = { 16.95, -49.1 }, wide = { 1.3, 1.03, 1.17 } } } },
    proneFire = { helmet = { 1.9, 37.35, 7.2 }, body = { angle = -0.45, x = 0.4, y = -0.8 }, left = { hand = { 6.55, 54.2 }, elbow = { -19.15, 40.5 }, wrist = -11.9, wide = { 0.6, 1, 1.12 }, cuff = 6.25 }, right = { hand = { 7.45, 42.95 }, elbow = { 25.05, 26.5 }, wrist = 4.55, wide = { 0.8, 1.19, 1.04 }, cuff = 5.85 }, legs = { left = { hip = { -9.05, -7.8 }, knee = { -22.55, -25.05 }, foot = { -10.6, -44.05 }, footAngle = 71.4, wide = { 0.69, 1.1, 0.83 } }, right = { hip = { 5.45, -10.1 }, knee = { 11.8, -27.65 }, foot = { 16.95, -50.1 }, wide = { 1.3, 1.03, 1.16 } } } },
    ["bazooka1@axis"] = { helmet = { 2.6, -7.6, -8.7 }, body = { angle = -45 }, left = { hand = { 9.6, 16 }, elbow = { -5.1, -1.5 }, wrist = 25 }, right = { hand = { 12.9, -8.9 }, elbow = { 20.8, -25.8 }, wrist = 7.5 } },
    ["bazooka2@axis"] = { helmet = { 2.6, -7.6, -8.7 }, body = { angle = -47 }, left = { hand = { 8, 12.5 }, elbow = { -8.3, 3.7 }, wrist = 14 }, right = { hand = { 12.9, -8.9 }, elbow = { 20.8, -25.8 }, wrist = 7.5 } },
    ["bazooka3@axis"] = { helmet = { -10.4, -7.6, -0.5 }, body = { angle = -47 }, left = { hand = { -5.2, 27.6 }, elbow = { -20.7, 6.5 }, wrist = 4.1 }, right = { hand = { 31.6, -16.1 }, elbow = { 5.9, -20.8 }, wrist = -8.5 } },
    ["call@axis"] = { helmet = { 10.8, 1, -20 }, body = { angle = -15.6 }, left = { hand = { -2.5, 20.7 }, elbow = { -1.9, 8.1 }, wrist = 25 }, right = { hand = { 38, 5.2 }, elbow = { 25.3, -15.4 }, wrist = -13.4 } },
    ["pinCover@axis"] = { helmet = { -2, 19, -6 }, body = { angle = -2 }, left = { hand = { -4, 24.4 }, elbow = { -25.2, 20.1 }, wrist = 3.5 }, right = { hand = { 22.8, 12.1 }, elbow = { 11.4, 7.3 }, wrist = -6.3 } },
    pinned = { helmet = { 5.3, 42.8, 6 }, body = { angle = 0 }, left = { hand = { -10.9, 46.5 }, elbow = { -19.7, 38.4 }, wrist = 6.3 }, right = { hand = { 13.7, 48 }, elbow = { 26.1, 32.6 }, wrist = -0.7 }, legs = { left = { hip = { -6, -1.5 }, knee = { -24.5, -19 }, foot = { -7, -36 }, footAngle = 85 }, right = { hip = { 7.9, -10 }, knee = { 14.8, -36.3 }, foot = { 17, -52 } } } },
    ["proneAim@axis"] = { helmet = { 5.3, 36.8, 6 }, body = { angle = 0 }, left = { hand = { 7, 55.2 }, elbow = { -15, 44.8 }, wrist = -9.8 }, right = { hand = { 8.9, 41.4 }, elbow = { 25.8, 25.8 }, wrist = -9.8 }, legs = { left = { hip = { -10, -11 }, knee = { -24.5, -26.5 }, foot = { -5, -43 }, footAngle = 100 }, right = { hip = { 5.8, -9.5 }, knee = { 12.6, -34 }, foot = { 17.3, -58 } } } },
    ["proneFire@axis"] = { helmet = { 5.4, 35.8, 6 }, body = { angle = 0 }, left = { hand = { 6.7, 54.3 }, elbow = { -15.1, 43.6 }, wrist = -8.4 }, right = { hand = { 8.3, 41.2 }, elbow = { 25.7, 24.8 }, wrist = -7.1 }, legs = { left = { hip = { -6.2, -7.9 }, knee = { -24.5, -27.5 }, foot = { -5, -44 }, footAngle = 100 }, right = { hip = { 6.3, -13.2 }, knee = { 13.5, -37.5 }, foot = { 17, -59 } } } },
}
do
    -- Two names can be one pose (fire is aim), so the first one counts. A kit's own version of a pose takes the one whose hands are in the
    -- same places; its legs stay its own.
    local function near(a, b)
        for _, side in ipairs({ "left", "right" }) do
            local p, q = a[side] and a[side].hand, b[side] and b[side].hand
            if (p ~= nil) ~= (q ~= nil) or p and (p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2 > 12 then return false end
        end
        return true
    end
    local names = {}
    for name in pairs(STANDS) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        if P[name] and not P[name].stands then P[name].stands = STANDS[name] end
    end
    for key, pose in pairs(P) do
        local name = type(pose) == "table" and not pose.stands and key:match("^(.-)@")
        for _, of in ipairs(name and { name, name .. "@allied", name .. "@axis" } or {}) do
            if P[of] and STANDS[of] and near(pose, P[of]) then
                pose.stands = {}
                for k, v in pairs(STANDS[of]) do if k ~= "legs" then pose.stands[k] = v end end
                break
            end
        end
    end
end

-- Every unit's fallen man lies in the same pose. A frame that is higher, for a cap, has him lower by half of that.
for key, pose in pairs(P) do
    if type(pose) == "table" and key:match("^dead@") then
        local d = pose.size and (pose.size[2] - P.dead.size[2]) / 2 or 0
        local own = clone(P.dead)
        for _, points in ipairs({ { own.helmet }, { own.left.hand, own.left.elbow }, { own.right.hand, own.right.elbow } }) do for _, p in ipairs(points) do p[2] = p[2] + d end end
        for _, side in ipairs({ "left", "right" }) do
            own[side].settled[2], own[side].settled[4] = own[side].settled[2] + d, own[side].settled[4] + d
            for _, joint in ipairs({ "hip", "knee", "foot" }) do own.legs[side][joint][2] = own.legs[side][joint][2] + d end
        end
        for name, value in pairs(own) do if pose[name] == nil then pose[name] = value end end
    end
end

-- Where these lie for a joined man, whose hand is drawn whole and closes round what it holds (script_rig.lua: R.joinedPose).
for _, pose in pairs(P) do
    for _, p in ipairs(type(pose) == "table" and pose.props or {}) do
        if p[1] == "shell" then p.joined = { 3, 5.5, 0, hand = "left", layer = "over" } -- between thumb and fingers
        elseif p[1] == "mortar" then
            p.joined = { layer = "mid" }
            pose.order = pose.order or { rightHand = 15.5 } -- it lies on the hand that steadies it, whose fingers and thumb come up round its cup
        elseif p[1] == "paper" and p[4] == -15 then p.joined = { p[2] - 1.5, p[3] - 0.6, -5.5 }
        elseif p[1] == "handset" then p.joined = { 1.7, 11.5, 75, hand = "left", layer = "mid" }
        elseif p[1] == "knife" then p.joined = { -3, 5, -72, hand = p.hand, layer = "mid" } -- the blade out past his thumb
        elseif p[1] == "radio" then p.joined = { p[2] + 3, p[3] + 1.5, p[4], layer = "mid" }
        elseif p[1] == "bazooka" and pose == P.bazookaFired then p.joined = { -10.7, -0.8, 27.5 }
        elseif p.hand then p.joined = { -p[2], -p[3], 180, hand = p.hand, layer = p.layer } end
    end
end

return soldierPoses
