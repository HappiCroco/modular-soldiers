# Poses, frames and sets

A soldier's folder can hold more than his parts sheet: poses of his own, finished pictures for single frames, and
lists that say which frames he reloads, throws or walks with. Everything here is since 0.10.0 and works for
[new units](painting-units.md#3a-a-new-unit) and [reskins](painting-units.md#3b-a-reskin) alike.

QM Engine's [soldier editor](#in-qm-engine) makes all of it with the mouse. The files can be written by hand too:

```
soldiers/raider/
  parts.png, parts.lua    his parts sheet, if he has one
  parts.svg               his drawing, if he is a drawn one
  poses.lua               his own poses and sets
  frames/wave1.png        a finished picture for the frame "wave1"
  frames/wave1@2x.png     the same with twice the pixels
```

## Frames

The game asks for a soldier by his **state**: `idle`, `aim`, `reload1` to `reload10`, `pinned` and so on. For each
state the mod looks for a frame with that name, in this order:

1. a picture in `frames/`
2. a pose in his `poses.lua`
3. the mod's own pose, drawn with his parts

A soldier without a parts sheet skips the third step. A state you made nothing for keeps the game's own picture, so you
can replace one frame of a unit and leave the rest alone.

A picture is 100x100 pixels at the game's own size, or 200x200 with `@2x`, with the soldier's middle in the middle
of the picture and him facing down. It may be larger if he reaches further. Leave out the weapon and the shadow.

## Poses

```lua
return {
  poses = {
    -- the mod's own aim, with his back bent and the left hand further out
    aim = { torso = "hunched", left = { hand = { -14, 24 } } },
    -- a new one, made from his aim
    wave1 = { from = "aim", torso = "upright", left = { hand = { -34, -10 } }, gun = { hide = true } },
  },
}
```

A pose gives only what differs from the one it starts from. That is `from`, or without it the mod's pose with the same
name, or `idle`. Positions are in pixels of a 100x100 frame, counted from its middle, with y going down. Left and right
are those of the picture.

| Key | What it is |
|---|---|
| `helmet = { x, y, angle }` | Where his head is, and how it is turned |
| `body = { angle = 20 }` | How his body is turned. `x` and `y` move it |
| `torso` | His back: `"upright"`, `"hunched"` or `"lying"` (with legs) |
| `left`, `right` | An arm: `shoulder`, `elbow` and `hand` are points, `handAngle` turns the hand |
| `grip = { map = "palm" }` in an arm | The shape of the hand: `palm`, `spread`, `point`, `fistWide`, `fistSide`, `grip`, `pistolGrip`, `pinch` and so on. The editor lists them all |
| `over = { left = true }` | That arm lies over his body |
| `front = "left"` | That arm lies over his head too |
| `props` | Things he holds: `{ { "map", x, y, angle, layer = "top", hand = "left", scale = 1.2 } }`. `layer` is `"under"` him, `"body"` (under his arms), `"mid"` (under his hands), `"over"` his hands or on `"top"` of everything, or a number as in `order` below. With `hand` the point is counted in that hand, y along its fingers and x to its thumb, and the thing goes where the hand goes |
| `gun = { x, y, angle }` | Moves his weapon from where the game draws it |
| `gun = { hide = true }` | Leaves the weapon out |

`false` takes a point or a table away: `right = { foreFrom = false }`.

A [joined](painting-units.md#joined-limbs-that-flow-into-each-other) or [drawn](live-soldiers.md) man has four more:

| Key | What it is |
|---|---|
| `exact = true` in an arm | The elbow is where the pose says. Otherwise the mod finds a natural place for it |
| `wrist = 20` in an arm | How far the hand is bent against the forearm, in degrees. The end of the sleeve turns half of the way with it. Past 25 or so it looks broken: move the elbow instead |
| `cuff = 8` in an arm | How many units before the hand the sleeve ends. Without it 6.5 |
| `wide = { 1, 0.8, 1.1 }` in an arm or a leg | How wide a joined limb is in this pose against how it is painted: at the shoulder, the elbow and the cuff, or at the hip, the knee and the hem. Between 0.6 and 1.6 |
| `order = { leftArm = 35 }` | What lies over what: legs 10, arms 20, body 30, head 40. The names are `legs`, `torso`, `head`, `leftArm`, `leftForearm`, `leftHand`, the same on the right, and those of his own parts. A forearm or a hand without a number lies with its arm. `{ rightHand = 15.5 }` puts that hand under a mortar that lies at `"mid"`, 16, with the sleeve still over it |
| `hidden = { satchel = true }` | Leaves out one of his own parts in this pose |
| `waist = 10` in `dead` | How far his hips are turned against his chest, in degrees. The pose `dead` has head, arms and legs like the others for a man whose sheet has the fallen man [in pieces](painting-units.md#the-fallen-man-in-pieces) |

## Sets

A set says which frames a state is drawn with.

```lua
return {
  sets = {
    reload = { "load1", "load2", "load3", times = { 1, 2, 1 } },
    walk = { "walk1", "idle", "walk2", "idle", every = 0.6 },
    call = "wave1",
  },
}
```

- A name is one frame. Your frames can have any names; this is where they are tied to the game's.
- A list plays over the time the game takes. `times` gives some frames a larger share of it.
- `every` makes a list go round, each frame for that many seconds on average, for as long as the state lasts.

A set can be for a single state (`aim`, `pinned`, `observe`) or for a chain of states that belong together:

| Set | The game's states | Seconds |
|---|---|---|
| `reload` | `reload1` to `reload10` | 5.7 |
| `throw` | `fragThrow1` to `fragThrow3` | 0.9 |
| `strike` | `attack1` to `attack4` | 1 |
| `flare` | `flare1` to `flare7` | 3.1 |
| `mortar` | `mortar1` to `mortar4` | 2 |
| `rocket` | `bazooka1` to `bazooka3` | 3 |
| `faust` | `faustFired`, `faustToss` | 1.5 |
| `unjam` | `unjam1`, `unjam2` | 0.9 |
| `smoke` | `smoking1`, `smoking2` | 4 |
| `walk` | `idle` while he moves | goes round |
| `crawl` | `proneAim` while he moves | goes round |

The game's own soldiers hold still as they walk; with a `walk` set yours can move their arms.

A chain may have any number of frames. The reload still takes as long as the game says, so three frames simply show for
longer than ten.

## Loading several soldiers

One call takes all the soldiers of a mod:

```lua
modularSoldiers.load("myMod", {
    { folder = "soldiers/raider", name = "myMod_raider", title = "Night Raider", unit = "axis", share = 25 },
    { folder = "soldiers/winter", look = "allied" },
})
```

The first is a soldier of his own. He is drawn over the unit `unit` and has its AI and sounds, and `share` percent of that
unit's soldiers arrive as him. Without `share` your own code [puts him in battle](in-battle.md). The second is a new look
for one of the game's units, like `modularSoldiers.reskin`.

`share` needs QuarterMaster 4.0.0 or later and `"soldier_events"` in the `qm_features` of your `mod.json`. Add
`"mod_files"` there as well, and the pictures are also found when your mod is a zip.

## In QM Engine

Open your mod in QM Engine (QuarterMaster 4.0.0 or later) and turn on **Soldier editor** under Mod > Plugins. Your
soldiers are then listed in the Outline, and New has one more thing to make. The editor has five views:

- **Drawing**, for a drawn man: his pieces as shapes with points, folds and colours, each beside the bent limb, the man in
  a pose and all his poses. [Draw a unit](live-soldiers.md#in-the-editor) has the details.
- **Parts**: the sheet on the left, him on the right, all his poses below. Paint in a box and every pose changes with it.
  Clicking a part of the soldier finds its box. With Select you move joints, boxes and their edges.
- **Poses**: drag his joints, hands, head, weapon and what he holds. The arm follows the hand. The frame before and
  after, the game's own picture or another pose can show behind him.
- **Sets**: the chains, with a strip of frames you put in order, stretch and play at the game's speed. From here you can
  turn a frame into a new pose or a finished picture. [Live (cursed) mode](#live-cursed-mode) fills the gaps between them.
- **All poses**: the game's frame, yours, and one laid over the other.

### Live (cursed) mode

The game shows one frame after the other and nothing between them. Tick **Live (cursed)** in Sets, and he moves from frame
to frame without a stop, as in an animation program. It is only for looking: in the game he still jumps.

It is useful when two frames lie too far apart. Space stops him wherever he is, and dragging the clock above the frames puts
him exactly where you want him. **Keep as a frame** (`K`) then makes a pose out of what you see, puts it between the two
frames, and opens it in Poses with both of them behind it. You only correct what looks wrong. The chain takes as long as
before.

Arms and legs swing round their joints, and his weapon goes along. A hand of another kind, or what covers what, changes
halfway. A finished picture has no joints, so he can't move to or from one.

**New soldier** starts one from any of the game's units, as a drawing, from a parts sheet or from finished pictures, and puts
him in the game: as a soldier of his own, or as the new look of a unit.
QM Engine keeps that list in `qm/soldiers.lua`.
