-- =========================================================
-- EXAMPLE: A PAINTED UNIT
-- "Mannequin Troopers": German riflemen whose body parts come from a painted
-- parts sheet (parts/parts.png, here simply the grey mannequin template).
-- Modular Soldiers puts the pieces together in every pose. One wave in four
-- in Classic brings one along. Copy this folder, rename it (folder, mod.json
-- id, MOD_ID and UNIT below) and paint your own sheet.
-- Guide: docs/painting-units.md and docs/in-battle.md in Modular Soldiers.
-- =========================================================
examplePaintedUnit = examplePaintedUnit or {}
local U = examplePaintedUnit

local MOD_ID = "examplePaintedUnit"         -- this mod's id: exactly as "id" in mod.json
local UNIT = "mannequinTrooper"             -- the unit's own name (one word, no spaces)
local DISPLAY_NAME = "Mannequin Trooper"    -- the name players see on his tooltip
local CHANCE = 25                           -- % of Classic waves that bring one

function U.ready()
    return modularSoldiers ~= nil and modularSoldiers.newUnit ~= nil
end

if U.ready() then
    modularSoldiers.newUnit({
        name = UNIT,
        base = "axis",                    -- starts from the Wehrmacht rifleman: his poses and any piece not painted
        tag = "axis",                     -- and is one underneath: his AI and sounds
        displayName = DISPLAY_NAME,
        mod = MOD_ID, folder = "parts",   -- the painted sheet: parts/parts.png + parts/parts.lua
    })
end

local function spawnOne(x)
    spawnAxisTroops(x, randNbr(720), "")
    local soldier = player.deployedTroops[#player.deployedTroops]
    if modularSoldiers.setVariant(soldier, UNIT) then
        soldier.skill = soldier.skill + 5
    end
    return soldier
end

-- Called by the qm.toml patch in spawnMNB2Wave, after the wave's own infantry.
function U.joinWave(position)
    if not (U.ready() and player and player.gameType == 1) then return end
    if player.mnb2SubGame == 8 then return end -- Trench mode runs its own war
    if randNbr(100) > CHANCE then return end
    spawnOne(position or (alliedFrontLine() + 1500))
    anounceStuff("A " .. DISPLAY_NAME .. " joins the wave")
end

-- Console: examplePaintedUnit.spawn() during a battle.
function U.spawn(x)
    if not (U.ready() and player and player.gameState == 0) then return end
    return spawnOne(x or (alliedFrontLine() + 800))
end

return U
