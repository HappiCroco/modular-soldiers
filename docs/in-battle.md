# Put your unit in battle

`addVariant` makes a unit known; soldiers only wear it once you give it to them. A unit is always a game unit
underneath, the **tag** you gave `addVariant` (`"axis"`, `"allied"`, `"vg"`...): that decides its AI, its sounds,
the frames it falls back to, and which side it is on. Your mod changes its look, name and stats.

## Turning a soldier into your unit

```lua
local soldier = player.deployedTroops[#player.deployedTroops] -- the one just spawned
if modularSoldiers.setVariant(soldier, "myUnit") then
    soldier.skill = soldier.skill + 5          -- aim
    soldier.maxHealth = soldier.maxHealth * 2
    soldier.health = soldier.maxHealth
    soldier.morale = 80
end
```

`setVariant` returns nil when the unit can't be drawn (no kit and no frames), so nothing half-made walks around.

Modular Soldiers also stops the game's own converters (the ones that turn plain riflemen into SS, Fallschirmjäger
or officers) from touching soldiers wearing a unit, so your men stay yours.

## In place of some of the game's soldiers

With QuarterMaster 3.3.0 or later no code of your own is needed: `share` gives the percent of a unit's soldiers
that arrive as yours, in every mode.

```lua
modularSoldiers.load("myMod", {
    { folder = "soldiers/raider", name = "myMod_raider", title = "Night Raider", unit = "axis", share = 25 },
})
```

`mod.json` needs `"qm_features": ["soldier_events"]` for it. The soldier editor in QM Engine writes both; see
[Poses, frames and sets](poses-and-sets.md#loading-several-soldiers).

## Joining German waves in Classic

`spawnAxisTroops(x, y, "")` is the game's own call to put a German rifleman on the map. In Classic, every wave
spawns in `spawnMNB2Wave`; a patch in your `qm.toml` calls you right after the wave's own infantry:

```toml
[[patches]]
[patches.pattern]
target = "includes/mnb2.lua"
pattern = "--check for vehicles"
position = "before"
match_indent = true
times = 1
payload = "if myUnit then myUnit.joinWave(position) end"
```

```lua
myUnit = {}
function myUnit.joinWave(position)
    if not (player and player.gameType == 1) then return end   -- Classic only
    if randNbr(100) > 25 then return end                       -- one wave in four
    spawnAxisTroops(position or (alliedFrontLine() + 1500), randNbr(720), "")
    modularSoldiers.setVariant(player.deployedTroops[#player.deployedTroops], "myUnit")
    anounceStuff("A soldier of my unit joins the wave")
end
```

`position` is where the wave came in; `randNbr(n)` is the game's dice (1 to n). The working version is in
[`examples/paintedUnit/`](../examples/paintedUnit/).

## Testing

Give your mod a console helper so you don't wait for the dice:

```lua
function myUnit.spawn(x)
    if not (player and player.gameState == 0) then return end   -- in a battle
    spawnAxisTroops(x or (alliedFrontLine() + 800), randNbr(720), "")
    modularSoldiers.setVariant(player.deployedTroops[#player.deployedTroops], "myUnit")
end
```

With a Lua console mod loaded (QuarterMaster's mod list has some), type `myUnit.spawn()` in a battle.

## Further

- Campaign squads, special waves, revenge blitzes: the Sturmgrenadiers and Stosstruppen mods do all of these and
  are the best reading.
- Your own side: `setVariant` works on any soldier. Hook where the game recruits your men, and use an Allied tag
  (`"allied"`, `"para"`...).
- Keep names to the game's style: the unit's name shows in the soldier's tooltip.
