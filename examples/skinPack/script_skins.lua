-- =========================================================
-- A SKIN PACK: new looks for the game's own units, no programming needed.
-- For each of the game's units, if this mod has a folder skins/<unit>/ holding
-- a parts.png and its parts.lua (copied from Modular Soldiers' templates/<unit>/),
-- every soldier of that unit is drawn with those painted pieces.
-- Guide: docs/skins-for-artists.md in Modular Soldiers.
--
-- The one line to change: your mod's id, exactly as "id" in your mod.json.
-- (The whole file sits between "do" and "end", so two skin packs never get in each
-- other's way.)
-- =========================================================
do
    local MOD_ID = "my-skin-pack"

    -- the game's units that can be reskinned, by the name of their template folder
    local UNITS = { "allied", "sarge", "para", "french", "axis", "officer", "ss", "luft", "fj", "jager",
        "vg", "volks", "feld", "frie", "crew" }

    -- is there a file Mods/<MOD_ID>/<rel>? (where Modular Soldiers looks for it too)
    local function has(rel)
        local fs = love.filesystem
        local places = { "Mods/" }
        if fs.getSourceBaseDirectory then places[#places + 1] = fs.getSourceBaseDirectory() .. "/Mods/" end
        if fs.getSaveDirectory then places[#places + 1] = fs.getSaveDirectory() .. "/Mods/" end
        for _, base in ipairs(places) do
            local f = io.open(base .. MOD_ID .. "/" .. rel, "rb")
            if f then f:close() return true end
        end
        return false
    end

    if modularSoldiers and modularSoldiers.reskin then
        local found = 0
        for _, unit in ipairs(UNITS) do
            if has("skins/" .. unit .. "/parts.lua") then
                modularSoldiers.reskin(unit, MOD_ID, "skins/" .. unit)
                found = found + 1
            end
        end
        if found == 0 then
            print("[" .. MOD_ID .. "] no skins found: is MOD_ID the same as the id in mod.json, and is a template folder in skins/?")
        end
    else
        print("[" .. MOD_ID .. "] Modular Soldiers is not loaded: tick it in your profile")
    end
end
