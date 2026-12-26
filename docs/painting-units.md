# Paint a unit

New to this, or not a programmer? Start with [Make a skin (no programming)](skins-for-artists.md); this page
is the full reference.

Modular Soldiers builds every soldier from body parts and moves them into each pose: aiming, reloading,
throwing, lying down, dying. Paint as little as one piece. Each sheet has up to 18 basic pieces and a group of
optional hands. The mod puts them together in all of his poses.

The same sheet works two ways:

- **A new unit** of your own (Mannequin Troopers, Gebirgsjäger, a Highland regiment): see [step 3a](#3a-a-new-unit).
- **A new look for a unit the game already has** (US riflemen in winter whites): see [step 3b](#3b-a-reskin).

Any piece you leave out is drawn by the mod as usual, so you can start with just a head.

Since 0.10.0 a soldier can also be a drawing that is worked out anew for every pose, sharp at every angle and with limbs
that bend in one piece: [Draw a unit](live-soldiers.md).

## 1. Pick a template

Each folder in [`templates/`](../templates/) is one kit, drawn by the mod piece by piece:

- `parts.png`: the pieces, each in a thin grey box with its name above it.
- `guides.png`: the same size, transparent. Red crosses are the joints each piece hangs from; limbs have a
  second cross where the next joint is. The blue arrow is the way he faces (for the head and torso) or the way
  the fingers point (for basic hands). Optional hands have a cross only. Keep the angle shown in the box.
- `parts.lua`: where the boxes and joints are. Ship it next to your painted sheet; the mod cuts the sheet up
  with it.

Start from the kit your unit is closest to: `templates/axis/` for a German rifleman, `templates/allied/` for a US
one. `templates/mannequin/` is the German kit in plain greys, the easiest to paint from scratch. `templates/rifleman/` is a US
rifleman whose limbs flow into each other, with [the fallen man in pieces](#the-fallen-man-in-pieces).

## 2. The pieces

Everything is seen **from above**, with him **facing down**, except `dead`. Draw at the size of the box (the game
shows soldiers at half size, so the boxes are twice the size he appears on screen).

| Piece | What it is | How the mod uses it |
|---|---|---|
| `head` | Helmet, cap or bare head, from above | Centred on the red cross, turned with his head |
| `torso` | Shoulders, back and the gear on it (pack, straps) | The red cross is where the head sits; turned with his body |
| `torsoCrouch` | Shoulders, full lower back and gear in cover | Paint the whole silhouette. An empty box falls back to `torso` or the rig |
| `torsoProne` | The same, lying flat: back, belt, pouches | Used when he lies down or is pinned |
| `upperArmLeft`, `upperArmRight` | Shoulder to elbow | The middle stretches on a reach. Keep the shoulder and elbow on the crosses |
| `forearmLeft`, `forearmRight` | Elbow to wrist, sleeve and cuff | The wrist follows the hand. A bent arm may hide part of the sleeve. It fades in over the upper arm, so paint elbow patches on the upper arm |
| `handFist` | A closed fist | The pose turns the hand around the red cross |
| `handOpen` | An open hand | Reaching, pointing, catching |
| `handGrip` | A hand round a grip or handle | Pistol grips, magazines, reloading |
| `thighLeft`, `thighRight` | Hip to knee (lying down) | Like the arms: hangs from the hip, stretched to the knee |
| `shinLeft`, `shinRight` | Knee to ankle, including any gaiter | Hangs from the knee, stretched to the ankle |
| `bootDown` | Complete boot with its toe dug in, seen from the heel | Sits at the ankle and turns with the shin |
| `bootSide` | Complete boot lying on its side | Sits at the ankle and turns with the shin and the pose's foot angle |
| `dead` | The body on the ground, seen from the front | Shown as it is, centred. A joined sheet can have him [in pieces](#the-fallen-man-in-pieces) instead |

Left and right in the names mean the left and right **of the picture**. Facing down, his right arm is `upperArmLeft`. Paint only one side if you
like. The other side borrows the limb mirrored. You can paint just the upper arm or just the forearm.
The pose sets each hand's turn and mirror.
When a prone grip shows only fingertips around the helmet, the rig draws those fingertips in the kit's colours.

Since 0.8.5 the `torsoCrouch` box has `completeCrouch = true` in the layout. When you paint this box,
the rig leaves transparent areas clear of its own lower back and shared gear. Older layouts still get
the separate back and shared gear. Keep each PNG with its matching layout.

Each boot box serves both feet. Keep the ankle on the red cross and the toe on the same side as in the
template. The rig mirrors the boot when the pose calls for it and keeps the boot at its painted size.
For `bootSide`, the toe turns at the instep while the shaft stays aligned with the shin.
Older sheets with boots painted into the shins still load with their original knee-to-foot layout.

Leave out the rifle, his shadow and muzzle flashes: the game draws those. Radios, bazookas and the other things
he holds are drawn by the mod, unless you [bring your own](#things-he-holds).

Paint a sleeve at full length. Keep a cuff in the last quarter near the hand. On a reach the two ends keep
their length. When the arm points towards you, all three sections shorten. The pose can also change the width
at the shoulder, elbow and wrist. Let the ends cover the crosses so they overlap when the elbow bends.

### Optional hands

Every sheet includes all 28 extra hands in the same order. Some poses only occur on other kits.
Paint the hands as shown, even if a finger points up or sideways.
The viewer at zoom 3 or higher lists the box for each hand above the middle picture. With a skin loaded it
shows the box in use or `rig` if no painting is used.

| Extra boxes | When you see them | Basic box used if empty |
|---|---|---|
| `handSide`, `handDiag`, `handWide`, `handStack`, `handFront` | Fists from different angles, at rest, aiming or fighting | `handFist` |
| `handKnuckles`, `handBino`, `handBag`, `handRunFist` | Radio, binoculars, parry and running | `handFist` |
| `handKnob`, `handBall`, `handEnd` | Cover and prone poses | `handFist` |
| `handPalm`, `handSpread`, `handSwing`, `handPoint` | Reaching, swinging and pointing | `handOpen` |
| `handRunOpen`, `handFree` | Running and a hand seen edge-on in cover or beside a pistol | `handOpen` |
| `handStock`, `handHook`, `handPinch`, `handClamp` | Rifle stock, curled fingers, pinching and holding the helmet | `handGrip` |
| `handReceiver`, `handClip`, `handGrab` | Steadying the rifle, lifting a clip and taking hold again | `handGrip` |
| `handPistol`, `handOfficer`, `handSidearm` | Pistol holds | `handGrip` |

A joined sheet may have hands for a single pose or two as well, as the game's rifleman does: `handSplay`, `handFinger`, `handSlim`,
`handStar`, `handEdge`, `handTwo`, `handTube`, `handRing`, `handTrigger`, `handShell`, `handLow`, `handDrop`, `handCup`, `handFlare`,
`handFar`, `handFlat`, `handRest`, `handWrap`, `handFrag` and `handCall`. [`templates/rifleman/`](../templates/rifleman/) has them all. Leave
one out and the pose takes the hand it has in the table.

An empty `handGrab` uses `handWide` first if you painted it. If the basic box is also blank, the mod tries
`handFist`, then draws the pose's own hand.
To keep all the rig's finger shapes, leave every hand blank. For the new boxes use Modular Soldiers 0.8.2
or later. Keep an older painting with its own `parts.lua`. To switch sheets, move each piece onto the new
crosses and ship the new pair together.

## Painting

Any editor with layers works: Aseprite, Krita, GIMP, Photoshop, Photopea (free, in a browser).

1. Open `parts.png`. Add `guides.png` as a layer on top if you want the joints showing.
2. Turn the sheet layer's opacity down: it is your guide, not your picture.
3. Paint on a new layer, one piece per box. Keep every piece inside its box and its joints on the red crosses.
   Don't move or resize boxes.
4. Leave a box empty to keep the mod's own drawing of that piece.
5. Hide the template and guide layers and export **only your painting** as `parts.png`: PNG, transparent
   background, the same size as the template.

In QM Engine the soldier editor opens the sheet for you: **Paint in another program**, in the Parts view. The first time it
asks what you paint with, and **Other program...** changes it. What you save there shows on the soldier at once.

You don't have to export each time either. Save your picture with its layers beside `parts.png`, as `parts.kra` (Krita),
`parts.aseprite`, `parts.psd` (Photoshop, Affinity, Clip Studio Paint) or `parts.ora`. While the editor is open, every save of
that file makes `parts.png` anew from the layers you can see, so hide the template and the guides. The `parts.png` from before
is kept as `parts.png.bak`. Finished pictures work the same way: `frames/idle.kra` makes `frames/idle.png` anew. GIMP's `.xcf`
can't be read: export `parts.png` once, and Ctrl+E does it again each time.

A single piece can also be its own file, named after it (`head.png`, `torso.png`...) at the size of its box. It
wins over the same piece on the sheet: handy for trying a variant of one piece.

### Sharper: 200x200 frames

A sheet at the template's size makes 100x100 frames, like the game's own. For large screens paint at twice the
size (since 0.10.0):

1. Make a template at that size: `love tools/soldierViewer --kit axis --template out --detail 2`. Or scale
   `parts.png` and `guides.png` of any template to 200% and add the line `detail = 2,` under `return {` in its
   `parts.lua`. The numbers of the boxes stay as they are.
2. Paint as usual, with lines twice as wide in pixels. Single files (`head.png`) are twice the size of their box too.

He is as large in the game as before, only finer. Each pose then takes four times the memory: about 12 MB for a unit
that has shown all of its poses, instead of 2.

A unit drawn in code, without a sheet, gets the same with `soldierKits.myUnit.detail = 2`.

### Parts of his own: a backpack, shoulder plates

Since 0.10.0 a joined sheet (below) can have pieces the game's soldiers don't have. Paint one anywhere on `parts.png` where nothing
else lies, and name its box under `own` in `parts.lua`, beside `pieces`:

```lua
own = {
  backpack = { 10, 900, 58, 28, 29, 37, on = "torso", order = 36 },
},
```

The numbers are those of any piece: x, y, width, height, and the joint it hangs on, inside the box. The joint may lie outside of
it: a backpack is painted behind the neck, and the neck is its joint. `on`, `order`, `poses` and `line = false` are the same as in
[a drawing](live-soldiers.md#parts-of-his-own).

A shoulder plate looks different with every arm: with the arm down you see its top, with the arm raised its side. Paint it
several times, and say for which arm each one is:

```lua
own = {
  padLeft = { on = "leftArm", order = 32,
    { 10, 940, 29, 35, 21, 15, raised = 20, out = 30 },
    { 49, 940, 33, 35, 22, 15, raised = 80, out = 30 },
    { 92, 940, 33, 33, 22, 18, raised = 40, out = 105 },
  },
},
```

`raised` is how far the arm is raised, 0 hanging down and 90 level. `out` is where it points: 0 straight ahead, 90 to his outside,
180 back. The mod takes the nearest one. Paint each as you see it from above while his body faces down, with the shoulder joint on
the red cross: it turns with his body, not with the arm. Three views do for a start, eight cover all of the game's poses well.

### Joined: limbs that flow into each other

On an ordinary sheet every piece has its own dark outline, so a line crosses each elbow, knee and wrist. Since 0.10.0
a sheet can leave the outlines to the mod. Add `joined = true,` under `return {` in its `parts.lua`, and:

- Paint pieces **without** an outline. The mod draws one dark line round the arms and body together, one round the legs
  and one round the head. Keep lines for things that lie on him: straps, pouches, fingers.
- Paint the shoulders of `torso`, `torsoCrouch` and `torsoProne` out over the shoulder joints, 18 units to either side
  of the red cross and 7 behind it, with ends as round and wide as the sleeve and in the same colour. The sleeve starts there
  with a thin seam.
- Paint both halves of a limb with straight middles and round ends, in the same cloth. Where they meet, the mod changes
  over from one to the other along the line that halves the bend, rounds the outside and draws the folds in the crook.
  Don't paint folds of your own within 4 units of an elbow or a knee.
- A half that points at the ground is shorter than you painted it. The mod pushes it together by up to a quarter, and what
  is left over goes in at the joint nearer to his body. So the cuff always shows, and anything that has to be seen
  belongs in the 12 units above it.
- Give every hand a wrist, about 11 units back from the red cross. The mod turns the hand with the forearm and lays the
  sleeve over its wrist. Paint every hand as the one on the left of the picture: fingers down, thumb to the right when
  you see its back. The mod mirrors it for the other arm.
- The mod places the elbows of a joined man itself, so that both halves of the arm keep a natural length and
  no elbow bends forwards. The hands stay where the pose has them, except one that would lie on his own shoulder. Keep
  the sleeve about as wide on both sides of the elbow, and badges 8 units away from it.
- Give boots an ankle narrower than the trouser leg, and end the leg a little above it.
- The head lies over arms and hands, unless he puts a hand on his helmet.
- The legs are seen from behind, as he lies on his belly. A knee pad facing up looks like a knee bent backwards.

The line is 1.5 pixels of a 100x100 frame wide and nearly black. To match soldiers who are drawn with another one, name it
in `parts.lua`: `line = 2,` and `lineColor = "333333",`. It is the same round every piece in every pose, and round the
fallen man. `hems = 2,` gives the same line to the end of a sleeve on his hand and of a trouser leg on his boot, as the game's
own men have it. Without it that one is thin.

If armour on the torso covers the shoulders, add `shoulderPads = true,` as well. The arms then stay under it, and plates
lie over each other with a thin line: the upper arm over the forearm, the shin over the thigh. Paint the elbow guard as
a round plate on the far end of the upper arm.

A joined sheet needs `head`, all three torsos, the arms and legs (at least one side of each), `handFist` and both boots.
If one is missing, he is put together the usual way.

### The fallen man in pieces

A joined sheet can bring the body on the ground in pieces as well. The mod then joins it like every other pose, elbows and knees bend, and
the pose `dead` can be changed in the editor. These pieces are seen from the front. Give them boxes of their own in `parts.lua`:

| Piece | Its joint |
|---|---|
| `deadHead` | The neck, at his chin |
| `deadChest` | The neck. His shoulders lie 12.6 units to either side and 8 below it. Paint it down to 35 units, under the belt |
| `deadHips` | The waist, 30 units below the neck. Belt, trousers down to the crotch, or the skirt of a coat |
| `deadThighLeft`, `deadShinLeft`, `deadUpperArmLeft`, `deadForearmLeft`, and the same with `Right` | Like the pieces for above: two joints, the limb runs down |
| `deadBootLeft`, `deadBootRight` | The ankle, each foot as it lies: the left one has rolled outwards, the right one is on its side |
| `deadFist`, `deadPalm` | His closed and his open hand, like the other hands, painted for the left of the picture |

`deadHead` and `deadChest` are enough. Whatever else is missing is taken from the pieces for above, and a side you leave out is the other one
mirrored.

All fallen men of the game lie in one pose: the head upright and in profile with the mouth wide open, short straight arms, one thrown down and
out and one flat out, one leg straight and the other bent outwards. `dead` has it so. [`templates/rifleman/`](../templates/rifleman/) is a US
rifleman in the game's look with every piece painted, the fallen man's too, on a joined sheet twice the size. Copy it for a new unit, or lay your
own pieces over his.

A body of another build names its joints in `parts.lua`: `fallen = { shoulder = { 14, 6 }, waist = 33, upper = 16, fore = 18 },`, the last two
for the length of his arm to the elbow and on to the hand once you move it. Parts of his own (`own`) are seen on him only when their `poses` has the word `fallen`.

### How a painted limb bends

The box of an upper arm or a thigh can say so: `folds = 0` leaves out the creases in the crook (1 is as usual, up to 3), `point = 1.4` lets the
elbow stand out more, and `crease = "333333 1.9"` draws the fold as one line of ink in that colour and width.

### Things he holds

In some poses he holds a launcher, a mortar, a map and so on. The mod puts them into his hands where the game's own men have
them: ready-made ones for a [joined](#joined-limbs-that-flow-into-each-other) man, simple ones in the kit's colours for any
other. The ready-made mortar, bazooka and flare pistol are drawn after the game's own. For a soldier with more detail than those,
[`examples/heldItems/`](../examples/heldItems/) has finer ones, a bazooka, a flare pistol, binoculars and more: copy the pictures beside his
`parts.png`. Since 0.10.0 you can also bring your own:

- To use your own, put a picture named after the item beside `parts.png`: `bazooka.png`, `faust.png`, `panzerfaust.png`,
  `mortar.png`, `shell.png`, `flareTube.png`, `flarePistol.png`, `paper.png`, `map.png`, `handset.png`, `binoculars.png`,
  `pistol.png`, `knife.png`, `radio.png` or `wire.png`. It is drawn with its middle in the item's place and turned with
  the pose. Paint it at the sheet's `detail`. `panzerfaustFired.png`, `bazookaFired.png` and `flarePistolUp.png` are for the empty tubes and the
  pistol pointed up.
- In a drawing, a group with that name does the same: [Things he holds](live-soldiers.md#things-he-holds).
- To leave the mod's own off, add `items = false,` under `return {` in `parts.lua`. Your own pictures are still drawn, and
  the hands show in full where an item would have covered them.

## 3a. A new unit

The working version is [`examples/paintedUnit/`](../examples/paintedUnit/): copy it and rename it. Your mod holds:

```
myUnit/
  mod.json         id, name, version, and that it needs Modular Soldiers
  qm.toml          which Lua file to load, and where your unit joins battles
  script_unit.lua  the unit
  parts/
    parts.png      your painted sheet
    parts.lua      the template's, unchanged
```

The unit itself is one call:

```lua
modularSoldiers.newUnit({
    name = "myUnit",                  -- the unit's own name
    base = "axis",                    -- the kit it starts from: its poses, and every piece you didn't paint
    tag = "axis",                     -- the game unit underneath: its AI, sounds and side
    displayName = "My Unit Soldier",  -- the name on his tooltip
    mod = "myUnit", folder = "parts", -- your mod's id (from mod.json) and the sheet's folder
})
```

`mod.json`:

```json
{
  "id": "myUnit",
  "name": "My Unit",
  "version": "0.1.0",
  "authors": ["you"],
  "description": "What it adds.",
  "relationships": {
    "requires": { "modular-soldiers": ">=0.8.5" },
    "load_after": ["modular-soldiers"]
  },
  "entry_patch": "qm.toml"
}
```

Poses and frames of his own go into the same folder: [Poses, frames and sets](poses-and-sets.md).

Then [put your unit in battle](in-battle.md): that page turns soldiers into your unit, with a Classic wave hook
and a console command for testing.

## 3b. A reskin

The working version is [`examples/reskin/`](../examples/reskin/). Use the template of the unit you are reskinning
(`templates/allied/` for US riflemen, `templates/ss/` for the SS...), paint, and the Lua is one line:

```lua
modularSoldiers.reskin("allied", "myReskin", "parts") -- the game unit's sprite tag, your mod's id, the folder
```

Soldiers of that unit are then drawn by the mod with your pieces, in every pose the mod has for them, and so are
their bodies left on the ground. A state the mod has no pose for keeps the game's own picture.

The sprite tags: `allied` (US rifleman, also commandos), `sarge` (US sergeant, also `grunt`), `para`, `french`,
`axis` (Wehrmacht), `officer`, `ss`, `luft`, `fj`, `jager`, `vg` (Volksgrenadier), `volks` (Volkssturm), `feld`
(Feldgendarmerie), `frie` (Brandenburgers), `crew` (German vehicle crew).

## Checking it

- Preview without the game: `love tools/soldierViewer --look path/to/your/script.lua --kit myUnit` shows every
  pose (for a reskin, look at the template kit after loading your script).
- The game's log (`Mods/qm/log/latest.log` in the QuarterMaster profile) says how many pieces were found:
  `[modularSoldiers] myUnit: 9 painted pieces from myUnit/parts`. Fewer than you painted means a box came out
  empty, or a single file is misnamed.
- A limb that looks detached: its joints are off the red crosses.
- A head or torso that looks turned: he should face down in the box.
