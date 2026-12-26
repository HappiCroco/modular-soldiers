# Modular Soldiers

A [Mud and Blood](https://store.steampowered.com/app/1391530/) mod for [QuarterMaster](https://github.com/Gamiseus/QuarterMaster).
The game's soldiers are hand-drawn sprites; this mod draws soldiers from parts instead (a body, arms, hands,
helmet, gear, legs, held in poses), so new units can be made without drawing every frame by hand. It is also the
base for unit mods: new units built in code or painted piece by piece, and new looks for the game's own units.

What it does in the game:

- **F2** swaps the game's soldiers for the drawn-from-parts ones, and back.
- New weapon art for the top and side views.
- The **Brandenburg Infiltrator**: a German in a cloak who hides when no one is near.
- Other mods draw their units with it, for example [German Side](https://github.com/HappiCroco/german-side)'s
  American specialists and [Exclusion Zone](https://github.com/HappiCroco/exclusion-zone)'s stalkers.

Needs no other mod. Install it from QuarterMaster: Mods > Browse > Modular Soldiers.

## Make your own unit

You don't draw every frame. A soldier is about 18 pieces (head, torso upright / hunched / lying, upper arms,
forearms, three hands, thighs, shins, boots, and the body on the ground), and the mod puts them together in every
pose he has. Optional hand boxes let you paint a special grip or gesture for a pose.

**Not a programmer? Start here: [Make a skin (no programming)](docs/skins-for-artists.md).** The templates, the
examples and the guides are in `modular-soldiers-for-artists.zip` on the
[releases page](https://github.com/HappiCroco/modular-soldiers/releases).

| You want | What you do | Guide |
|---|---|---|
| A new look for units the game already has, no code | Paint parts sheets, drop them in a skin pack | [Make a skin (no programming)](docs/skins-for-artists.md) |
| A new look for a unit the game already has | Paint the pieces on a parts sheet; one line of Lua | [Paint a unit](docs/painting-units.md#3b-a-reskin) |
| A new unit, drawn | Change the shapes and colours of a ready-made man in QM Engine, and every pose follows | [Draw a unit](docs/live-soldiers.md) |
| A new unit, painted by hand | Paint the pieces on a parts sheet; a small mod puts him in battle | [Paint a unit](docs/painting-units.md#3a-a-new-unit) |
| Poses, frames or a walk of his own | The soldier editor in QM Engine, or one small Lua table | [Poses, frames and sets](docs/poses-and-sets.md) |
| A new unit, built in code | Copy a kit, change colours and gear in Lua | [Build a unit in code](docs/code-units.md) |

Then: [Put your unit in battle](docs/in-battle.md).

Ready-made starting points are in [`examples/`](examples/): a skin pack, a painted unit that joins German waves
in Classic, and a reskin of the US riflemen.

## In this repository

| Path | What it is |
|---|---|
| `script_*.lua`, `qm.toml`, `mod.json` | The mod itself (what QuarterMaster loads) |
| `templates/<kit>/` | Parts sheets to paint over, one per kit, plus `mannequin/` in greys for units painted from scratch and `live/`, a drawn man to start from |
| `docs/` | The guides |
| `examples/` | Three small example mods |
| `tools/soldierViewer/` | The soldier viewer: our frames next to the game's, a pose editor, and the template maker |

## The soldier viewer

A [LÖVE 11](https://love2d.org/) program. It reads the game's own sprites from your install as a reference (set
`MNB_GAME_DIR` if the game is not in the default Steam folder) and never copies them.

```
love tools/soldierViewer                      the US and Wehrmacht kits, every pose
love tools/soldierViewer --kit ss,fj          other kits side by side
love tools/soldierViewer --look path/to/script_look.lua --kit myunit
                                              preview a kit from your own mod
love tools/soldierViewer --kit all --template templates
                                              remake the parts sheets
```

Keys: number and letter keys pick kits (listed at the top of `main.lua`), G gun, S shadow, Z zoom, R reload the
files, right-click a soldier to edit its pose.

## The soldier editor in QM Engine

QM Engine comes with QuarterMaster 4.0.0 or later. Open your mod there and turn on "Soldier editor" under Mod >
Plugins. It draws soldiers and paints parts sheets with every pose changing as you work, moves joints, hands and what he
holds, puts frames in order for reloading, throwing and walking, and starts new soldiers.
[Poses, frames and sets](docs/poses-and-sets.md#in-qm-engine) goes through its views. Sheets and drawings
open in the program you pick, and what you save there shows up on the soldier at once.

## Status

Version numbers follow `major.minor.patch`. Unit mods can carry the drawing engine themselves (`tools/bundle.py`),
so a player never needs this mod just to see a unit; installing it gives every unit mod the newest engine.

## Licence

MIT with the Commons Clause: use it, change it, build on it, share it; just don't sell it. See [LICENSE](LICENSE).
Units you make with it are yours.
