# Examples

Small mods to copy and rename.

| Folder | What it does | Guide |
|---|---|---|
| `skinPack/` | New looks for the game's own units, no programming: put a painted template folder in `skins/` (for example `skins/allied`) and every soldier of that unit wears it. Several units in one pack. | [Make a skin (no programming)](../docs/skins-for-artists.md) |
| `paintedUnit/` | Mannequin Troopers: German riflemen with painted body parts, joining one Classic wave in four. `examplePaintedUnit.spawn()` in a console puts one in front of you. | [Paint a unit: a new unit](../docs/painting-units.md#3a-a-new-unit) |
| `reskin/` | The US riflemen with painted body parts, in one line of Lua. | [Paint a unit: a reskin](../docs/painting-units.md#3b-a-reskin) |
| `heldItems/` | Not a mod: a bazooka, a Faustpatrone, a flare pistol, binoculars, a handset and a letter with more detail than the game's, at twice the size (`detail = 2`). Copy them beside a `parts.png` and he holds them. | [Things he holds](../docs/painting-units.md#things-he-holds) |

`paintedUnit` and `reskin` run as they are: their `parts/parts.png` are plain copies of templates (the grey
mannequin, the US kit); paint over them to make them yours. `skinPack` starts empty: copy template folders into its
`skins/` folder.

To try one: drop its folder onto the QuarterMaster launcher window (or copy it into your mods folder), tick it in
your profile next to Modular Soldiers (0.8.5 or later for the new crouching torsos), and launch.

When you rename one, change the folder name, the `id` in `mod.json` (small letters, numbers and dashes), and the
same id in the Lua file (`MOD_ID`, or the second argument of `reskin`): Modular Soldiers finds your sheet through
that id.
