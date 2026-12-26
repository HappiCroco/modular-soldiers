# Draw a unit: live soldiers

A soldier can be a drawing instead of a painted sheet. His folder then holds `parts.svg` beside `parts.lua`, and the mod
draws him from it anew for every pose, at the size and angle he is seen at. Nothing gets soft when it turns, and a limb is
one piece of cloth: one outline runs from the shoulder round the bent elbow to the cuff, and folds, seams and stripes go
round the corner with it. Everything here needs 0.10.0.

The quickest start is QM Engine: turn on **Soldier editor** under Mod > Plugins, pick **New soldier** and leave "Drawn from"
at "A drawing". He begins as the plain man of [`templates/live/`](../templates/live/), and you change his shapes and colours
until he is yours. What you do on one piece shows in all his poses at once.

```
soldiers/raider/
  parts.svg    the drawing: this is the soldier
  parts.lua    his joints and settings, with joined = true
  parts.png    the same as a picture, for pieces parts.svg lacks and for older versions of this mod
  poses.lua    poses and sets of his own, if he has any
```

## The drawing

`parts.svg` is an ordinary SVG file; Inkscape and other programs open it. Each piece is a group with the piece's name as its
`id`, moved to its joint:

```xml
<g id="forearmLeft" transform="translate(120 40)"> ... </g>
```

Inside the group (0, 0) is the joint: the neck for heads and torsos, the shoulder, elbow, hip or knee for a limb, the wrist
for a hand and the ankle for a boot. He faces +y, and a limb runs to +y too, so its far joint is at (0, length). One unit is
one pixel of a 100x100 frame. The names are those of the [parts sheet](painting-units.md#2-the-pieces).

- Paint no dark line round a piece. The mod draws one round the finished limb and the finished man.
- Both halves of a limb have to look alike within 4 units of the joint, in width and cloth.
- `g`, `path`, `rect`, `circle`, `ellipse`, `line`, `polyline`, `polygon`, `use`, `image` (a PNG inside the file), `defs`,
  `clipPath`, linear and radial gradients and `feGaussianBlur` are drawn. Fills, strokes, dashes, opacity, `transform` and
  `style` work. Text, masks and other filters don't: turn them into paths first.
- `data-name="collar"` on a shape or group is its name in the editor.
- `data-body="1"` marks the shape that is the sleeve or trouser leg itself: its outline is what gets bent. Without it the
  first filled shape that is about as large as the piece is taken.

On the group of a limb's upper half, `data-folds="0.5"` makes the creases in its crook weaker (0: none, 1: as usual, up to
3) and `data-point="1.4"` lets the elbow or knee stand out more when it is bent. A half that points at the ground is
pushed together to 0.72 of its length at most, and the rest goes in at the shoulder or hip: `data-squeeze="0.25"` lets it be
pushed together further, so that a short sleeve's hem stays on the arm.

`data-crease="333333 1.8"` on the same group draws the fold in the crook as one line of ink, in that colour and width, longer
the more the limb is bent. It goes well with `data-folds="0"`, for men drawn in lines and flat colours.

## Values that change with the pose

Put `data-` before an attribute and write sums in braces. They are worked out again for every pose:

```xml
<path d="M-4 9H4" opacity="0" data-opacity="{ramp(bend, 30, 90)}"/>
<g data-transform="translate(0 {bend / 40})"> ... </g>
```

The first is a crease that shows once the arm is bent by 30 degrees and is dark from 90. Other programs show the plain
attribute, so give one that suits a straight limb.

| Value | What it is |
|---|---|
| `bend` | How far the limb is bent at elbow or knee, in degrees. 0 is straight |
| `short` | How much of the limb is seen end on, 0 to 1 |
| `cut` | How many units of this half are hidden at its end nearer to the body, because it is seen end on. On a forearm the elbow is at `y = cut`, so shade for the elbow goes there |
| `turn` | Which way the piece points, in degrees |
| `side` | 1 on the left of the picture, -1 on the right |
| `lying` | 1 while he lies on his belly, otherwise 0 |
| `fallen` | 1 on the ground, seen from the front, otherwise 0 |
| `head` | How far his head is turned against his body, in degrees |
| `raised` | For a part of his own on a limb: how far that limb is raised, 0 hanging down, 90 level |
| `out` | For the same: how far the limb points to his outside, 0 straight ahead, 90 sideways, 180 back |

There are `min`, `max`, `abs`, `floor`, `sqrt`, `sin` and `cos` (of degrees), `pi`, `clamp(v, a, b)`, which keeps v between a
and b, and `ramp(v, a, b)`, which goes smoothly from 0 at a to 1 at b.

## Parts of his own

A group with `data-on` is a part the game's soldiers don't have, such as a satchel, a holster or the end of a cape:

```xml
<g id="satchel" data-on="torso" data-order="34" data-poses="upright hunched" transform="translate(60 300)"> ... </g>
```

| Attribute | What it says |
|---|---|
| `data-on` | What it moves with: `torso`, `head`, `leftArm`, `leftForearm`, `leftHand`, `leftThigh`, `leftShin`, and the same with `right`. `hips` for the [fallen man](painting-units.md#the-fallen-man-in-pieces) |
| `data-order` | What it lies over: legs 10, arms 20, body 30, head 40. Without it 34, on his back and under his head |
| `data-poses` | When he wears it: `upright`, `hunched`, `lying`, `fallen`. Without it always, except on the fallen man, who is seen from the front |
| `data-line="none"` | No dark line round it |
| `data-values="size:1 skirt:11"` | Numbers of its own. Its sums can use them by name, and the editor shows a field for each |

A pose can give any part another place in the order: [Poses](poses-and-sets.md#poses).

## Things he holds

Mortar, shell, launchers, flare pistols, map, radio, binoculars, pistol and knife come ready-made and are put into his hands
in the poses that need them. They lie where the game's own do, and those he carries in one hand follow that hand when you
move the arm.

To give him another one, draw a group with its name: `mortar`, `shell`, `bazooka`, `bazookaFired`, `panzerfaust`, `panzerfaustFired`, `faust`,
`flareTube`, `flarePistol`, `flarePistolUp` (pointed up, seen from the muzzle), `paper`, `map`, `handset`, `radio`,
`binoculars`, `pistol` or `knife`. In the editor, a click on one of them under "What he holds" copies the ready-made one into
his drawing for you to change. (0, 0) is the point where the pose puts it.

`items = false` in `parts.lua` leaves the ready-made ones off. His own are still drawn.

## In the editor

Open him in QM Engine and pick **Drawing**.

- A click on the man or in the list opens a piece. On the left it is large, with its shapes as points and handles; on the
  right he stands in the pose you pick, and below are all the others. An arm or leg has a strip that shows it bent from 0 to
  150 degrees.
- Drag a point, or a whole shape. **Takes along** says how much of the line near a point goes with it. The outline of the
  piece itself only moves with Shift, since it sits on its joints.
- **Colour** changes a shape with its light and shade. With **Everywhere** all shapes of that colour change, in every piece.
- **Add shape**, **Fold**, **Line** and **Patch** put something new on the piece. Under **Shows** it can depend on the bend.
- **Copy to the other side** mirrors a limb, and **New part** makes a part of his own.
- **Its code** is the SVG of the picked shape. It can be copied out, changed and put back.
- **Open in another program** opens `parts.svg` in the program you draw with. The first time QM Engine asks which one that is:
  it finds Inkscape, Illustrator and Affinity, and you can pick any other. **Other program...** changes it. What you save
  there shows at once.

In **Poses** the elbow of a drawn man goes where you drag it, and the arm follows the hand. Layers are set there too.

## What it costs

On a fast desktop PC reading a drawing of 26 pieces takes about 80 ms, once. Putting a pose together takes 13 to 14 ms, the
first time a soldier in that look shows it; after that it is one picture like any other. A painted sheet is quicker at both
(about 40 ms and 2 ms).
