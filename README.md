# Modular Soldiers

A [Mud and Blood](https://store.steampowered.com/app/1391530/) mod for [QuarterMaster](https://github.com/Gamiseus/QuarterMaster).
The game's soldiers are hand-drawn sprites; this mod draws soldiers from parts instead (a body, arms, hands,
helmet, gear, legs, held in poses), so new units can be made without drawing every frame by hand. It is also the
base for unit mods: new units built in code or painted piece by piece, and new looks for the game's own units.

What it does in the game:

- **F2** swaps the game's soldiers for the drawn-from-parts ones, and back.
- New weapon art for the top and side views.
- The **Brandenburg Infiltrator**: a German in a cloak who hides when no one is near.
- Other mods use it for their units, for example Sturmgrenadiers, Stosstruppen and Italian Blackshirts.

Needs **HappiCroco's Tweaks** (`happiTweaks`), which holds the shared helper library and the F2 key.

## Make your own unit

You don't draw every frame. A soldier is 16 pieces (head, torso upright / hunched / lying, upper arms, forearms,
three hands, thighs, shins, and the body on the ground), and the mod puts them together in every pose he has.

| You want | What you do | Guide |
|---|---|---|
| A new look for a unit the game already has | Paint the pieces on a parts sheet; one line of Lua | [Paint a unit](docs/painting-units.md#3b-a-reskin) |
| A new unit, painted by hand | Paint the pieces on a parts sheet; a small mod puts him in battle | [Paint a unit](docs/painting-units.md#3a-a-new-unit) |
| A new unit, built in code | Copy a kit, change colours and gear in Lua | [Build a unit in code](docs/code-units.md) |

Then: [Put your unit in battle](docs/in-battle.md).

Ready-made starting points are in [`examples/`](examples/): a painted unit that joins German waves in Classic, and
a reskin of the US riflemen.

## In this repository

| Path | What it is |
|---|---|
| `script_*.lua`, `qm.toml`, `mod.json` | The mod itself (what QuarterMaster loads) |
| `templates/<kit>/` | Parts sheets to paint over, one per kit, plus `mannequin/` in greys for units painted from scratch |
| `docs/` | The guides |
| `examples/` | Two small example mods |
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

## Status

Work in progress, private for now. Version numbers follow `major.minor.patch`.

## Licence

MIT with the Commons Clause: use it, change it, build on it, share it; just don't sell it. See [LICENSE](LICENSE).
Units you make with it are yours.
