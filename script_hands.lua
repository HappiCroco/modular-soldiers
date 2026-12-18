-- =========================================================
-- MODULAR SOLDIERS: HANDS
-- Hands are small (about 15x13 sprite px = 7x6 on screen). The game builds them
-- the same simple way every time (measured on its sprites, reference only):
--   fist: a soft dark mass with a few short skin strokes for the fingers
--         (light in the middle, fading into the dark at the ends)
--   open hand: a flat skin shape with a thick dark outline, fingers as stubs
-- They are drawn as shapes, not pixels, so they turn smoothly and their edges
-- blend like the rest of the soldier (the bake canvas is multisampled).
--
-- Each hand is measured in the pose it is used in, in sprite px from the hand
-- point (pose.hand), so poses need no handAngle (it still turns the hand if set):
--   blobs   = { {x, y, rx, ry, deg} }          dark filler between the fingers (fists),
--             drawn at BLOB_SCALE: the fist's silhouette comes from the finger
--             outlines, so it is bumpy like the fingers and not a dark disc
--   fingers = { {x1, y1, x2, y2, width, dim} } skin strokes, each with its own outline
--   gap     = how far from the hand point the sleeve stops (sprite px): only the
--             idle fists have a sliver of ground before the hand; in aim, fire and
--             reload the sleeve runs into the hand (no gap)
--   core    = light core width / stroke width (default 0.38; fatter fingers look brighter)
--   skin    = { {"poly", {x1,y1, x2,y2, ...}}, {"digit", x1, y1, x2, y2, width} }
--             skin shapes with their own outline (open hands)
-- =========================================================
soldierHands = soldierHands or {}
local lg = love.graphics
local BLOB_SCALE = 0.72

soldierHands.shapes = {
    -- idle right: three fingers slanting down-left, the thumb lying across the top
    fistDiag = {
        gap = 7,
        blobs = { { -0.5, 0.6, 8.6, 6.2, -8 }, { 2.5, -3.8, 3.4, 3.2 } },
        fingers = {
            { -5.2, -2, -6.3, 1.6, 1.8 },
            { -1.3, -1.2, -3.4, 4.8, 2.15 },
            { 3, 0.8, 1.5, 4.4, 1.85 },
            { 1.8, -3.6, 5.8, -1.6, 2.05 },
        },
    },
    -- idle left: a C seen from the side (10x crops of allied/axis/officer idle):
    -- the thumb's knuckle on top, a cut open to the right through the middle,
    -- the finger bar along the bottom; the closed back of the C on the left runs
    -- up into the sleeve (no gap)
    fistSide = {
        blobs = { { -0.4, 0.8, 7.6, 4.8 }, { -1.6, -3.4, 5.6, 3.4 } },
        fingers = { { -2.2, 2.2, 3.6, 2.2, 2.2 }, { -0.3, -3.6, 0.3, -3.6, 1.6 } },
        cuts = { { 1, -1.1, 5.2, -1.1, 0.75 } },
    },
    -- aim, front hand on the rifle: three fingers stacked across, thumb down the right side
    -- (no gap: in aim/fire the sleeve runs right into this fist)
    fistStack = {
        blobs = { { 0, 0.5, 7.6, 7.8 } },
        fingers = {
            { -3.6, -4.5, -0.2, -4.1, 2 },
            { -5, -0.6, 0.5, 0, 2.25 },
            { -3.8, 3.9, -1, 4.2, 1.9 },
            { 3.8, 1.5, 3.3, 5.6, 2 },
        },
    },
    -- aim, back hand on the stock beside the helmet: mostly in shadow
    grip = {
        blobs = { { 2, 0, 6, 5.5, 30 } },
        fingers = { { -1.6, -1.8, -1.4, 0.8, 1.55, true }, { -1.2, 1, 3.6, 3, 1.75 }, { 2, -3.3, 4.1, -3.3, 1.5, true } },
    },
    -- reload3 left: curled fingers reaching for a clip, an arch opening downwards
    hook = {
        skin = {
            { "digit", -2.6, 0.2, -0.4, -1, 2.8 },
            { "digit", -0.4, -1, 2.4, -0.4, 2.8 },
            { "digit", -3, 0.4, -5.3, 6.4, 2.45 },
            { "digit", 2.6, 0, 3.4, 4.1, 2.1 }, { "digit", -5.4, 0.6, -6.4, 2.4, 1.05 },
        },
    },
    -- jagerMove: the open hand hangs from the cuff, with a long finger and a
    -- short thumb turned toward the body. The other hand shows its knuckles.
    jagerRunOpen = {
        skin = {
            { "poly", { -2.6, -0.7, 1.8, -0.7, 4.6, 1.2, 5.2, 2.5, 4, 3, 1.6, 3, 1.2, 4.2,
                1.45, 9, 2.05, 11.4, 1, 12.1, -0.7, 11.7, -1.2, 8.9, -1.1, 4.1, -2.4, 2 } },
        },
        fingers = { { -3.3, 5.8, -3.3, 7.8, 1.2, true } },
    },
    jagerRunFist = {
        skin = {
            { "poly", { 2.8, -1.8, 6, 0.8, 6.6, 3.6, 6, 5.5, 4.9, 6.6, 4.1, 8.6, 2.9, 9.5,
                0.7, 8.1, 0.2, 6.8, -1.9, 6, -2.9, 6.5, -4.2, 4.9, -3.9, 3.2, -1.9, 1.2, 0.7, -0.7 } },
        },
    },
    -- Closed hands seen from the back (arm out to the side). Measured on 10x crops:
    -- not blocks but soft shapes, narrow at the wrist (-y, toward the arm), with
    -- dark notches between the fingers. Outlines are smoothed (smooth = true).
    -- mitten: fist hanging by the side, three knuckle lobes along the bottom
    -- (analyze/brief right hand, flares, grenade throws)
    mitten = {
        skin = {
            { "poly", { -2, -6.2, 2, -6.2, 4, -4.2, 5.2, -0.5, 5.6, 3.4, 4, 5.4, -4, 5.4, -5.6, 3.4, -5.2, -0.5, -4, -4.2 },
                smooth = true },
        },
        notches = { { -2, 5.8, -1.7, 4.5 }, { 2.1, 5.8, 1.9, 4.8 } },
    },
    -- Hammer grip: the wrist enters from +x and the handle runs along y.
    -- The thumb wraps from the far edge of the fist over the handle at +y.
    knifeGrip = {
        skin = {
            { "poly", { 6.5, -2.8, 6.5, 1.8, 4.6, 3.3, 2.5, 4.1, 0.5, 4.4,
                -1.1, 4.2, -2.3, 5.7, -3.9, 6.7, -5.4, 6.1, -5.9, 4.5, -5.8, -0.3,
                -5.3, -2.8, -4, -4.5, -1.9, -5.2, 0.9, -4.8, 3.5, -3.4 },
                smooth = true },
        },
        creases = { { -3.9, 0.6, -1.4, 0.2 }, { -3.8, -2.1, -1.3, -2.4 },
            { -4.3, 4.4, -1.9, 3.2 }, { -1.9, 3.2, 0, 3.1 } },
    },
    -- knuckles: fist on the rifle, lobes out to both sides and the thumb down
    -- (observe, call: right hand)
    knuckles = {
        skin = {
            { "poly", { -3, -5.5, 3, -5.5, 5.6, -3, 6.2, 0, 4.2, 2.6, 2, 3, 1.6, 6.2, -1.6, 6.2, -2, 3, -4.4, 2.6, -6.2, 0, -5.6, -3 },
                smooth = true },
        },
    },
    -- bag: hand hanging open-ish, round at the bottom, thumb bulge on the right
    -- (parry; the other hand is the same shape flipped)
    bag = {
        skin = {
            { "poly", { -1.9, -5, 1.5, -5, 1.7, -3.2, 4.1, -2.8, 5.1, 0.4, 3, 1.5, 2.4, 4.4, -5.4, 4.5, -4.7, 0, -3.8, -2.2, -2, -3 }, smooth = true },
        },
        notches = { { 3.5, 1.6, 3, 1.4 } },
    },
    -- pinch: thumb and fingers as two outlined bars, holding the edge of a
    -- paper or map (analyze/brief left hand)
    pinch = {
        skin = {
            { "digit", -4, -3, -1, 0.8, 3.4 },
            { "digit", -1, 0.8, 5.3, 1.6, 2.8 },
        },
    },
    -- point: a fist with the index finger out along -y (officer pointing and
    -- rallying, arm raised; angle 0 = finger up)
    point = {
        skin = {
            { "poly", { -3.1, -2.6, -1.2, -4.1, 2.5, -3, 3.2, 1.8, 2.5, 4.2, -2.2, 4.2, -3.3, 1.5 }, smooth = true },
            { "poly", { 0.1, -1, 3, -1, 3.1, -6.6, 2.4, -10.5, 0.7, -12.1, -0.8, -10.8, -1.2, -7.5, 0.3, -5.6, 1, -4.1 } },
        },
        notches = { { -1.4, -5.1, 0.4, -1.1 }, { 0.4, -1.1, 0.5, 0.4 } },
    },
    -- fistFront: fist seen from the front, fingers curled down in a row
    -- (attack2/3 left hand)
    fistFront = {
        blobs = { { 0, 0.5, 7, 6 } },
        fingers = {
            { -4, -2, -4.5, 2, 2 }, { -5, -5.3, -1.6, -4.8, 2.1 },
            { 0.1, -1.3, -0.8, 4, 2.3 },
            { 4, -0.4, 3.5, 2.5, 1.8 },
        },
    },
    -- reload3 right: open hand, thumb up-left, fingers spread down-right
    palmUp = {
        skin = {
            { "poly", { -4.6, -8.5, -1.4, -8.6, -0.6, -4.3, 3.7, -4.7, 4.3, -1.8, 5.8, 1.4, 3, 3.5, -5.2, 4, -5.4, -1.7, -2.8, -2.6 } },
            { "digit", -5.2, -7.2, -2.1, -5.6, 2.5 },
            { "digit", -4.1, 2, -4.3, 3.4, 1.8 },
            { "digit", 1.6, 3, 2.4, 5.4, 1.8 },
            { "digit", 4.2, 0, 7.2, 3.8, 2.1 },
        },
    },
    -- reload8 right: open hand, wrist up, thumb down the left, short fingers below
    palm = {
        skin = {
            { "poly", { -4.6, -3.8, 4.4, -3.8, 5.2, 2.4, -4.8, 2.4 } },
            { "poly", { -1.8, -8.5, 2.5, -8.2, 1.3, -5.2, 0.9, -2.3, -1.8, -2.2 } },
            { "digit", -5.4, 2.4, -6.1, 6, 1.8 },
            { "digit", -1.4, 2.6, -1.4, 5.6, 1.6 },
        },
    },
    -- Right hand steadying the receiver during the French, airborne and
    -- vehicle crew reloads. The thumb rises beside the top of the palm.
    reloadReceiver = {
        skin = {
            { "poly", { -4.2, -5.9, -2, -6.8, -0.5, -5.5, -0.9, -3.5, 0.4, -2.9,
                4.1, -3.2, 4.6, -1.7, 3.6, -0.4, 6, 2.5, 6.6, 4.1, 5.6, 5.6,
                3.9, 5.4, 1.9, 3.9, 1.6, 6.4, 0, 6.4, -0.7, 4.6,
                -3.9, 4.8, -5.4, 3.2, -5, 0.5, -3.6, -1.9, -3.4, -3.5 } },
        },
    },
    -- The reaching hand, seen edge-on as it brings the magazine up.
    reloadMagazine = {
        skin = {
            { "poly", { -2.1, -2.6, 0.6, -4, 3.2, -4.7, 4.8, -3.5, 5.2, -0.5, 4.3, 0.1,
                2.4, -1.5, 0.6, 0.4, 0.4, 4.6, 0.1, 9.8, -1.4, 11,
                -2.3, 9.6, -2.6, 6.8, -2.2, 2.5, -2.6, -0.4 } },
            { "digit", -4.65, 4.9, -4.8, 9, 0.85 },
        },
    },
    -- Fingers cross the rifle in three broad diagonal strokes, with the
    -- separate thumb closer to the sleeve.
    reloadGrab = {
        blobs = { { 0, 0.5, 8.7, 7.6 } },
        core = 0.46,
        fingers = {
            { -4.8, -2.4, -7, 0.9, 3.6 },
            { -3.2, 3.3, 2.7, 6, 3.8 },
            { 0.1, -0.8, 5.2, 2, 2.85 },
            { 2.5, -5.1, 6.6, -2.9, 3.65 },
        },
    },
    -- Prone hands (9x crops of allied/axis proneAim and pinned):
    -- ball: proneAim front hand at the stock, below the head: a round flat skin
    -- fist, the thumb a short upright strip on its left with a dark line between
    ball = {
        skin = {
            { "poly", { -4.2, -5.2, 1.4, -4.8, 4.2, -2.9, 4.1, 4.3, 2.1, 4.5, -3.8, 4.3, -4.4, 2.2 }, smooth = true },
            { "digit", -7, -1.7, -7.5, 1.7, 1.45 },
        },
    },
    -- knob: pinned, a hand clamped on the helmet, only its round back showing
    -- beside the head (US: left; Germans: right); drawn under the helmet
    knob = {
        skin = {
            { "poly", { -3, -4, 3.4, -3.8, 4.6, -1, 4.2, 3.2, 1.5, 4, -3.4, 3.8, -4.6, 0.6, -4.4, -2.4 }, smooth = true },
        },
    },
    -- wrap: proneAim back hand on the grip under the head: drawn under the
    -- helmet, only finger tips show, two above the head's right edge and one
    -- curled along its lower right
    wrap = {
        skin = {
            { "digit", -3.2, -8, -1, -8.4, 1.7 },
            { "digit", -1.2, -4.8, 0.6, -4.2, 2 },
            { "digit", 1.2, 3.6, -0.4, 7.4, 2.3 },
            { "digit", -0.4, 7.4, -3.6, 9.8, 2.3 },
        },
    },
    -- fistEnd: a closed fist at the end of a bare forearm (sarge proneAim,
    -- 7x crop): a rounded block a little wider than the wrist with one short
    -- crease at the top; the pose sets grip.merge so no edge cuts it off the
    -- forearm
    fistEnd = {
        skin = {
            { "poly", { -4.6, -3.6, 2.6, -4.4, 5.2, -1.6, 5.2, 2.6, 2.6, 4.6, -3.2, 4.4, -5.2, 1 }, smooth = true },
        },
        notches = { { -0.6, -4.8, 0.4, -2.4 } },
    },
    -- Pistol grip from above. The wrist enters from -y, the thumb tucks
    -- along the left of the frame, and the index finger reaches the guard.
    pistolGrip = {
        skin = {
            { "poly", { -3.1, -5.5, 2.7, -5.6, 4.3, -3.2, 4.8, 0.1, 4.2, 2.7,
                2.8, 3.9, 0.8, 3.6, -1.4, 3.8, -3.1, 4.2, -4.5, 2.7, -4.6, -0.8 },
                smooth = true },
            { "digit", 3.0, 1.6, 3.85, 4.15, 2.25 },
        },
        creases = { { -4, 0.1, -2.8, 1.45 }, { 2, -0.75, 3.85, -0.95 },
            { 1.6, -2.9, 3.35, -3.15 } },
    },
    -- The officer's free hand in officer_pistol is seen edge-on.
    pistolFree = {
        skin = {
            { "poly", { -0.8, -5.2, 1, -3.5, 0.7, -1.6, 2.5, 1.5, 2.7, 4,
                1.5, 5.5, -0.8, 3.9, -2.4, 1.1, -2.7, -1.8, -1.8, -2.6 } },
        },
    },
    -- (officer_pistol, 6x crop): the pistol runs past the knuckles and
    -- the thumb curves around the outside, leaving its upper edge visible.
    officerPistolGrip = {
        skin = {
            { "poly", { -3.1, 4.1, -3.7, 1.7, -5.6, 1.1, -5.8, -0.5, -3.7, -0.2,
                -2.3, 0.9, 0, 0.9, 0.1, -5.4, 1.8, -4.5, 3.4, -2.7,
                4.1, -0.7, 3.6, 1.8, 2.7, 3.4, 1, 4.1 } },
        },
    },
    -- Sarge's bare wrist joins a compact grip measured against the
    -- original officer_pistol hand. The slide covers the curled fingers.
    sidearmGrip = {
        skin = {
            { "poly", { -5.9, -1.7, -4.4, -1.4, -3.1, -0.2, -0.4, -0.3,
                0.4, -6.4, 1.9, -5.7, 3.9, -3.4, 4.3, -1.2,
                3, 0.7, -1.8, 1.3, -4.9, 0.9 } },
        },
    },
    -- fistBino: the observe hand round the binoculars (11x crops of
    -- allied/sarge observe): three short finger bars across a dark fist, the
    -- top one shortest, and no thumb showing (the old fistStack's thumb read
    -- as a fourth finger beside the glasses)
    fistBino = {
        blobs = { { 0, 0.5, 7.6, 7.8 } },
        fingers = {
            { -2.6, -4.4, 0.8, -4.2, 2.1 },
            { -4.4, -0.4, 1.8, 0, 2.3 },
            { -3.6, 4, 0.8, 4, 2 },
        },
    },
    -- spread: an open hand flung out in a melee swing, with only two fingers
    -- open (the index and middle finger; the curled ring and little finger
    -- make a knuckle lobe). Drawn as in attack1: wrist up, the two fingers
    -- down; attack3 is the same hand turned (no mirror). No thumb shows.
    -- Traced off the luminance dump of allied_attack1, one point per pixel row edge,
    -- in sprite px from the hand point (74, 55): a 3 px wrist coming down
    -- from the sleeve, the hand widening below it with a slanted top edge
    -- out to a point on the right (widest 12 px), then narrowing to a
    -- smaller bottom (5 px), and two fingers off the bottom: a longer one on
    -- the left, a shorter one on the right. attack3 is the same shape turned
    -- 74 degrees.
    spread = {
        skin = {
            -- (vertices on each pixel row's skin edges: pixel x covers
            -- [x - 74, x - 73) here; checked with tools/maskdiff ... skin)
            { "poly", { -5, -7, -2, -7, -2, -5, 3, -3.6, 4, -2.5, 5, -1.5, 7, -0.5, 6, 0.5, 5, 1.5, 3, 2.5,
                2, 3.5, 2, 4.6, -3, 4.6, -3, 3.5, -4, 2.5, -5, 1.5, -6, 0.5, -4, -0.5, -3, -1.5, -4, -2.5,
                -4, -4.5, -5, -5.5 } },
            { "digit", -2, 5, -1.6, 9, 1.6 },
            { "digit", 2, 5, 2, 6.8, 1.6 },
        },
    },
    -- spread3: the attack3 open hand, traced on its own off the luminance
    -- dump of allied_attack3 (not the attack1 hand turned), in sprite px
    -- from the hand point (42, 75): the wrist slanting in from the
    -- top-right, a short point up at the top-left, the body widening to the
    -- lower left, one finger out to the left and one down-left
    spread3 = {
        skin = {
            -- (pixel edges as in spread: pixel x covers [x - 42, x - 41))
            { "poly", { 4, -7, 6, -7, 7, -5.5, 8, -4.5, 5, -3.5, 5, -2.5, 4, -1.5, 5, -0.5, 6, 0.5, 6, 2.5,
                5, 3.5, 5, 5.5, 3, 6, 1, 4.5, -3, 3.5, -3, 2.6, -6, 1.6, -5, 0.5, -4, -0.5, -3, -1.5,
                -2, -2.5, -2, -5, -1, -5, 0, -3.6, 2, -3.6, 3, -4.5, 3, -5.5, 4, -6.5 } },
            { "digit", -4, 2.6, -6.8, 3.4, 1.8 },
            { "digit", -2.5, 4.4, -3.4, 5.5, 1.6 },
        },
    },
    -- clamp: the German pinCover hand pressed on top of the helmet, traced
    -- off the luminance dump of axis_pinCover (pixel x covers [x - 45,
    -- x - 44), y likewise from 75): a narrow wrist coming down from above, a
    -- squarish palm, the thumb out to the right, one finger straight down on
    -- the left and one down-right
    clamp = {
        skin = {
            { "poly", { 0, -5, 4, -5, 2, -3.5, 1.5, -2.5, 3, -1.5, 2.5, 0, 3, 2, -3, 2, -4, 1, -5, 0, -5, -1.5,
                -3, -2.5, 0, -3.5 } },
            { "digit", 2.5, -0.5, 6, -0.5, 1.6 },
            { "digit", -2.5, 2, -2.5, 4.5, 1.4 },
            { "digit", 2.5, 2, 6.5, 3.8, 1.6 },
        },
    },
    -- Short outer fingers and a diagonal thumb on the first reload,
    -- melee wind-up and jam clearing. The return grip uses reloadGrab.
    fistWide = {
        blobs = { { 0.4, 0.7, 7.6, 7.6 } },
        core = 0.46,
        fingers = {
            { -4.7, -3.4, -6.8, 0, 2.2 },
            { -0.6, -1.8, 3.6, 1.3, 2.45 },
            { -2.9, 2.6, -0.7, 4.5, 2.7 },
            { 2.5, -5.2, 5.1, -3.1, 2.3 },
        },
    },
}

-- hands use the kit's handOutline when it has one (the Wehrmacht's edges are
-- black but its hands keep the dark grey)
-- kit.greyHands: hand shapes whose dark mass is grey (#333) in a kit whose
-- other hands are black (sarge palettes: the fists on the rifle in idle /
-- aim / unjam / observe are #333333, the bare fists of reload8 and the
-- melee frames are black)
local curName
local function edgeKey(kit)
    if curName == "reloadGrab" and kit.colors.handEdge then return "handEdge" end
    if kit.greyHands and kit.greyHands[curName] then return "greyHand" end
    return kit.colors.handOutline and "handOutline" or "outline"
end

local function mix(kit, a, b, t)
    if b == "outline" then b = edgeKey(kit) end
    local ar, ag, ab = soldierRig.hex(kit.colors[a])
    local br, bg, bb = soldierRig.hex(kit.colors[b])
    return ar + (br - ar) * t, ag + (bg - ag) * t, ab + (bb - ab) * t
end

-- a stroke with round ends, radius r
local function capsule(x1, y1, x2, y2, r)
    lg.circle("fill", x1, y1, r)
    lg.circle("fill", x2, y2, r)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1e-6 then return end
    local nx, ny = -dy / len * r, dx / len * r
    lg.polygon("fill", x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny)
end

-- Chaikin corner cutting: rounds a polygon's corners (each pass doubles the points)
local function smoothPoly(pts, passes)
    for _ = 1, passes or 2 do
        local out, n = {}, #pts
        for i = 1, n, 2 do
            local j = i + 2 > n and 1 or i + 2
            local x1, y1, x2, y2 = pts[i], pts[i + 1], pts[j], pts[j + 1]
            out[#out + 1] = x1 * 0.75 + x2 * 0.25; out[#out + 1] = y1 * 0.75 + y2 * 0.25
            out[#out + 1] = x1 * 0.25 + x2 * 0.75; out[#out + 1] = y1 * 0.25 + y2 * 0.75
        end
        pts = out
    end
    return pts
end

local function fillPoly(pts)
    local ok, tris = pcall(love.math.triangulate, pts)
    if not ok then lg.polygon("fill", pts) return end
    for _, t in ipairs(tris) do lg.polygon("fill", t) end
end

-- the polygon grown by r all round: its fill plus a capsule along every edge
local function grownPoly(pts, r)
    fillPoly(pts)
    local n = #pts
    for i = 1, n, 2 do
        local j = i + 2 > n and 1 or i + 2
        capsule(pts[i], pts[i + 1], pts[j], pts[j + 1], r)
    end
end

-- How far from the hand point the sleeve should stop, or nil (the sleeve runs into the hand).
function soldierHands.gap(name)
    local h = soldierHands.shapes[name]
    return h and h.gap
end

-- the polygon of a skin element (smoothed once and cached when smooth = true)
local function polyPoints(s)
    if not s.smooth then return s[2] end
    if not s._pts then s._pts = smoothPoly(s[2], 2) end
    return s._pts
end

-- the polygon scaled by k around its centre
local function shrink(pts, k)
    local cx, cy, n = 0, 0, #pts / 2
    for i = 1, #pts, 2 do cx, cy = cx + pts[i], cy + pts[i + 1] end
    cx, cy = cx / n, cy / n
    local out = {}
    for i = 1, #pts, 2 do
        out[i] = cx + (pts[i] - cx) * k
        out[i + 1] = cy + (pts[i + 1] - cy) * k
    end
    return out
end

-- Draw hand `name` with the hand point at (x, y), turned by `deg`
-- (flip = mirrored left to right, for the other hand).
-- (bare = true: this hand isn't on the rifle, so a kit's greyHands don't apply)
function soldierHands.draw(kit, name, x, y, deg, flip, bare)
    local h = soldierHands.shapes[name]
    if not h then return false end
    curName = not bare and name or nil
    local ow = (kit.hand and kit.hand.ow) or 2
    lg.push()
    lg.translate(x, y)
    lg.rotate(math.rad(deg or 0))
    if flip then lg.scale(-1, 1) end
    -- dark: fist masses, and the outline of open-hand shapes
    lg.setColor(soldierRig.hex(kit.colors[edgeKey(kit)]))
    for _, b in ipairs(h.blobs or {}) do
        lg.push()
        lg.translate(b[1], b[2])
        lg.rotate(math.rad(b[5] or 0))
        lg.ellipse("fill", 0, 0, b[3] * BLOB_SCALE, b[4] * BLOB_SCALE)
        lg.pop()
    end
    for _, f in ipairs(h.fingers or {}) do capsule(f[1], f[2], f[3], f[4], f[5] / 2 + ow) end
    -- open hands / skin shapes: the kit's handEdge if it has one (Germans: black)
    if kit.colors.handEdge then lg.setColor(soldierRig.hex(kit.colors.handEdge)) end
    for _, s in ipairs(h.skin or {}) do
        if s[1] == "poly" then grownPoly(polyPoints(s), ow) else capsule(s[2], s[3], s[4], s[5], s[6] / 2 + ow) end
    end
    -- skin: flat like the game's; smooth shapes get a soft darker rim (the
    -- game's skin warms toward the outline)
    for _, s in ipairs(h.skin or {}) do
        if s[1] == "poly" and s.smooth then
            local pts = polyPoints(s)
            lg.setColor(mix(kit, "skin", "skinShade", 0.45))
            fillPoly(pts)
            lg.setColor(soldierRig.hex(kit.colors.skin))
            fillPoly(shrink(pts, 0.82))
        end
    end
    lg.setColor(soldierRig.hex(kit.colors.skin))
    for _, s in ipairs(h.skin or {}) do
        if s[1] == "poly" then
            if not s.smooth then fillPoly(s[2]) end
        else
            capsule(s[2], s[3], s[4], s[5], s[6] / 2)
        end
    end
    -- notches: dark cuts between the fingers, from the edge inward
    if h.notches then
        lg.setColor(soldierRig.hex(kit.colors[edgeKey(kit)]))
        for _, c in ipairs(h.notches) do capsule(c[1], c[2], c[3], c[4], 0.6) end
    end
    -- creases: thin dark lines across the skin (finger joints)
    if h.creases then
        lg.setColor(mix(kit, "skin", "outline", 0.55))
        lg.setLineWidth(0.9)
        for _, c in ipairs(h.creases) do lg.line(c[1], c[2], c[3], c[4]) end
        lg.setLineWidth(1)
    end
    -- fingers inside a fist: a shaded stroke with a light core, ends fading into the dark
    for _, f in ipairs(h.fingers or {}) do
        local x1, y1, x2, y2, w = f[1], f[2], f[3], f[4], f[5]
        local dim = f[6] and 0.35 or 0
        lg.setColor(mix(kit, "skin", "outline", 0.22 + dim))
        capsule(x1, y1, x2, y2, w / 2)
        local cx, cy, k = (x1 + x2) / 2, (y1 + y2) / 2, 0.8
        lg.setColor(mix(kit, "skin", "outline", dim))
        capsule(cx + (x1 - cx) * k, cy + (y1 - cy) * k, cx + (x2 - cx) * k, cy + (y2 - cy) * k, w * (h.core or 0.38))
    end
    -- cuts: see-through openings in the hand (the C of the idle fist), erased
    -- back to transparent { x1, y1, x2, y2, r }
    if h.cuts then
        lg.setBlendMode("replace")
        lg.setColor(0, 0, 0, 0)
        for _, c in ipairs(h.cuts) do capsule(c[1], c[2], c[3], c[4], c[5]) end
        lg.setBlendMode("alpha")
    end
    lg.pop()
    return true
end

return soldierHands
