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

## 1. Pick a template

Each folder in [`templates/`](../templates/) is one kit, drawn by the mod piece by piece:

- `parts.png`: the pieces, each in a thin grey box with its name above it.
- `guides.png`: the same size, transparent. Red crosses are the joints each piece hangs from; limbs have a
  second cross where the next joint is. The blue arrow is the way he faces (for the head and torso) or the way
  the fingers point (for basic hands). Optional hands have a cross only. Keep the angle shown in the box.
- `parts.lua`: where the boxes and joints are. Ship it next to your painted sheet; the mod cuts the sheet up
  with it.

Start from the kit your unit is closest to: `templates/axis/` for a German rifleman, `templates/allied/` for a US
one. `templates/mannequin/` is the German kit in plain greys, the easiest to paint from scratch.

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
| `forearmLeft`, `forearmRight` | Elbow to wrist, sleeve and cuff | The wrist follows the hand. A bent arm may hide part of the sleeve |
| `handFist` | A closed fist | The pose turns the hand around the red cross |
| `handOpen` | An open hand | Reaching, pointing, catching |
| `handGrip` | A hand round a grip or handle | Pistol grips, magazines, reloading |
| `thighLeft`, `thighRight` | Hip to knee (lying down) | Like the arms: hangs from the hip, stretched to the knee |
| `shinLeft`, `shinRight` | Knee to ankle, including any gaiter | Hangs from the knee, stretched to the ankle |
| `bootDown` | Complete boot with its toe dug in, seen from the heel | Sits at the ankle and turns with the shin |
| `bootSide` | Complete boot lying on its side | Sits at the ankle and turns with the shin and the pose's foot angle |
| `dead` | The body on the ground, seen from the front | Shown as it is, centred |

Left and right mean **his** left and right. Facing down, his left is on your right. Paint only one side if you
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
he holds are drawn by the mod.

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

A single piece can also be its own file, named after it (`head.png`, `torso.png`...) at the size of its box. It
wins over the same piece on the sheet: handy for trying a variant of one piece.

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
