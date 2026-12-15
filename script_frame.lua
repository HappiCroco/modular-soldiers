-- =========================================================
-- MODULAR SOLDIERS: WHICH BODY FRAME A SOLDIER GETS
-- The game draws a soldier with _G[tag .. "_" .. state] (drawFiles.lua); a regex
-- patch in qm.toml asks M.frame first. Part of the engine (msEngine), so unit mods
-- carrying the engine draw their soldiers without the Modular Soldiers mod.
-- =========================================================
modularSoldiers = modularSoldiers or {}
local M = modularSoldiers

-- the body frame for one soldier, or nil to let the game pick its own
function M.frame(soldier)
    if not soldier then return nil end
    local sidearm = sargeSidearm and sargeSidearm.frame(soldier)
    if sidearm then return sidearm end
    local variant = M.variantFrame and M.variantFrame(soldier)
    if variant then return variant end
    -- one of the game's units given painted pieces by another mod (M.reskin)
    local reskin = M.painted and M.painted.reskinFrame(soldier.tag, soldier.state)
    if reskin then return reskin end
    -- the Modular Soldiers mod's own extras (the F2 swap, script_game.lua)
    return M.extraFrame and M.extraFrame(soldier) or nil
end

return M
