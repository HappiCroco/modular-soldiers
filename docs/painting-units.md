# Paint a unit

New to this, or not a programmer? Start with [Make a skin (no programming)](skins-for-artists.md); this page
is the full reference.

Modular Soldiers builds every soldier from body parts and moves them into each pose: aiming, reloading,
throwing, lying down, dying. So to make a unit look your way you don't draw every frame. You paint **up to 18 small
pieces** on one sheet, and the mod puts them together in all of his poses.

The same sheet works two ways:

- **A new unit** of your own (Mannequin Troopers, Gebirgsjäger, a Highland regiment): see [step 3a](#3a-a-new-unit).
- **A new look for a unit the game already has** (US riflemen in winter whites): see [step 3b](#3b-a-reskin).

Any piece you leave out is drawn by the mod as usual, so you can start with just a head.

## 1. Pick a template

Each folder in [`templates/`](../templates/) is one kit, drawn by the mod piece by piece:

- `parts.png`: the pieces, each in a thin grey box with its name above it.
- `guides.png`: the same size, transparent. Red crosses are the joints each piece hangs from; limbs have a
  second cross where the next joint is. The blue arrow is the way he faces (for the head and torso) or the way
  the fingers point (for hands).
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
| `torsoCrouch` | The same, with the kit's hunched gear | Included only when the torso art differs in cover. Falls back to `torso`, and the rig draws any shared cover gear |
| `torsoProne` | The same, lying flat: back, belt, pouches | Used when he lies down or is pinned |
| `upperArmLeft`, `upperArmRight` | Shoulder to elbow | Hangs from the shoulder (top cross) and is **stretched lengthwise** to reach the elbow (bottom cross) in each pose |
| `forearmLeft`, `forearmRight` | Elbow to wrist, sleeve and cuff | Hangs from the elbow, stretched to reach the hand |
| `handFist` | A closed fist | The red cross sits on the hand's spot; the fingers point on along the forearm |
| `handOpen` | An open hand | Reaching, pointing, catching |
| `handGrip` | A hand round a grip or handle | Pistol grips, magazines, reloading |
| `thighLeft`, `thighRight` | Hip to knee (lying down) | Like the arms: hangs from the hip, stretched to the knee |
| `shinLeft`, `shinRight` | Knee to ankle, including any gaiter | Hangs from the knee, stretched to the ankle |
| `bootDown` | Complete boot with its toe dug in, seen from the heel | Sits at the ankle and turns with the shin |
| `bootSide` | Complete boot lying on its side | Sits at the ankle and turns with the shin and the pose's foot angle |
| `dead` | The body on the ground, seen from the front | Shown as it is, centred |

Left and right mean **his** left and right. Facing down, his left is on your right. Paint only one side if you
like: the other side borrows it mirrored. The left hand is the right hand mirrored.
When a prone grip shows only fingertips around the helmet, the rig draws those fingertips in the kit's colours.

Each boot box serves both feet. Keep the ankle on the red cross and the toe on the same side as in the
template. The rig mirrors the boot when the pose calls for it and keeps the boot at its painted size.
For `bootSide`, the toe turns at the instep while the shaft stays aligned with the shin.
Older sheets with boots painted into the shins still load with their original knee-to-foot layout.

Leave out the rifle, his shadow and muzzle flashes: the game draws those. Radios, bazookas and the other things
he holds are drawn by the mod.

Because limbs are stretched to fit each pose, keep detail along them simple (a cuff at the end, a band across).
Something painted at one end stays at that end.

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
    "requires": { "modular-soldiers": ">=0.8.0" },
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
