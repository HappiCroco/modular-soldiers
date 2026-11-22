# Examples

Two small mods to copy and rename. Both need Modular Soldiers 0.5.0 or later.

| Folder | What it does | Guide |
|---|---|---|
| `paintedUnit/` | Mannequin Troopers: German riflemen with painted body parts, joining one Classic wave in four. `examplePaintedUnit.spawn()` in a console puts one in front of you. | [Paint a unit: a new unit](../docs/painting-units.md#3a-a-new-unit) |
| `reskin/` | The US riflemen with painted body parts. | [Paint a unit: a reskin](../docs/painting-units.md#3b-a-reskin) |

Their `parts/parts.png` are plain copies of templates (the grey mannequin, the US kit), so they run as they are;
paint over them to make them yours.

To try one: drop its folder onto the QuarterMaster launcher window (or copy it into your mods folder), tick it in
your profile next to Modular Soldiers, and launch.

When you rename one, change the folder name, the `id` in `mod.json`, and the same id in the Lua file (`MOD_ID`, or
the second argument of `reskin`): Modular Soldiers finds your sheet through that id.
