-- =========================================================
-- MODULAR SOLDIERS: IN-GAME SWAP (test hook)
-- F2 swaps the game's soldier body sprites for
-- ones baked from our rig, and swaps the top/side weapon art with them.
-- The game draws a soldier with
-- _G[tag .. "_" .. state] (drawFiles.lua), so swapping those globals is all it
-- takes. Weapons use the same image globals for soldiers and their equipment cards.
-- Only states the game has and we have a pose for are swapped; the rest
-- keep the game's sprite. (dead is the front-view body of script_dead.lua.)
-- =========================================================
modularSoldiers = modularSoldiers or {}
local M = modularSoldiers

M.KEY = "f2" -- free in the game (it uses F1, F3, F4, F5, F7, F8, F9)
M.KITS = { "allied", "axis", "officer", "commando", "sarge", "ss", "luft", "volks", "feld", "jager",
    "fj", "vg", "frie", "french", "para", "crew" }
-- other sprite prefixes drawn with a kit's frames: the game loads every
-- grunt_* from the sarge_* files (main.lua), so grunts wear the sarge kit
M.ALIASES = { sarge = { "grunt" } }
-- kits worn by a spec rather than a sprite prefix: the game draws these
-- soldiers with their tag's sprites (a commando is tag "allied"), so they go
-- through M.frame, called from drawFiles.lua (regex patch in qm.toml)
M.SPEC_KITS = { commando = "commando" }
M.on = false

local saved = {} -- global name -> the game's own image
local baked = nil -- kit -> state -> canvas

local function bakeAll()
    baked = {}
    local count = 0
    for _, kitName in ipairs(M.KITS) do
        local kit = soldierKits[kitName]
        baked[kitName] = {}
        for _, name in ipairs(soldierPoses.ORDER) do
            local pose = soldierPoses.get(name, kitName)
            if pose then
                local ok, canvas = pcall(soldierRig.bake, kit, pose)
                if ok then
                    baked[kitName][name] = canvas
                    count = count + 1
                else
                    print("[modularSoldiers] could not bake " .. kitName .. "_" .. name .. ": " .. tostring(canvas))
                end
            end
        end
    end
    print("[modularSoldiers] baked " .. count .. " frames")
end

function M.set(on)
    if on then
        if not baked then bakeAll() end
        soldierWeaponArt.swap(saved)
        local swapped = 0
        for kitName, poses in pairs(baked) do
            local prefixes = { kitName }
            for _, alias in ipairs(M.ALIASES[kitName] or {}) do prefixes[#prefixes + 1] = alias end
            for name, canvas in pairs(poses) do
                for _, prefix in ipairs(prefixes) do
                    local g = prefix .. "_" .. name
                    if saved[g] == nil then saved[g] = rawget(_G, g) or false end
                    if saved[g] then -- only states the game itself has
                        _G[g] = canvas
                        swapped = swapped + 1
                    end
                end
            end
        end
        print("[modularSoldiers] ON: " .. swapped .. " frames swapped")
    else
        for g, img in pairs(saved) do
            if img then _G[g] = img end
        end
        print("[modularSoldiers] OFF: game sprites back")
    end
    M.on = on
    M.noticeUntil = love.timer.getTime() + 2
end

-- the body frame for one soldier, or nil to let the game pick its own
-- (_G[tag .. "_" .. state], which the swap above may already have replaced)
function M.frame(soldier)
    local sidearm = sargeSidearm and sargeSidearm.frame(soldier)
    if sidearm then return sidearm end
    local variant = M.variantFrame and M.variantFrame(soldier)
    if variant then return variant end
    -- one of the game's units given painted pieces by another mod (M.reskin)
    local reskin = soldier and M.painted and M.painted.reskinFrame(soldier.tag, soldier.state)
    if reskin then return reskin end
    if not (M.on and baked and soldier) then return nil end
    local kitName = soldier.spec and M.SPEC_KITS[soldier.spec]
    if not kitName then return nil end
    return baked[kitName] and baked[kitName][soldier.state]
end

-- a short note in the corner after each swap
local function drawNotice()
    if not M.noticeUntil or love.timer.getTime() > M.noticeUntil then return end
    local lg = love.graphics
    lg.push("all")
    lg.origin()
    local text = M.on and "Modular soldiers: ON (F2)" or "Modular soldiers: OFF (F2)"
    lg.setColor(0, 0, 0, 0.6)
    lg.rectangle("fill", 8, 8, lg.getFont():getWidth(text) + 16, lg.getFont():getHeight() + 10)
    lg.setColor(1, 1, 1, 1)
    lg.print(text, 16, 13)
    lg.pop()
end

if modLibrary and modLibrary.wrapInput then
    modLibrary.wrapInput("keypressed", function(nextHandler)
        return function(key, ...)
            if key == M.KEY then M.set(not M.on) end
            if nextHandler then return nextHandler(key, ...) end
        end
    end)
else
    print("[modularSoldiers] happiTweaks (modLibrary) is not loaded: no F2 key")
end

-- love.draw is safe to wrap (only the input handlers loop under QM)
local oldDraw = love.draw
love.draw = function(...)
    if oldDraw then oldDraw(...) end
    drawNotice()
end

return M
