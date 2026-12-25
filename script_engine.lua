-- =========================================================
-- MODULAR SOLDIERS ENGINE: the loader
-- The engine is the part that draws soldiers from parts: rig, hands, props, dead
-- body, kits, poses, the frame lookup, variants and painted pieces. Unit mods
-- carry their own copy, msEngine.lua (built from these files by tools/bundle.py),
-- so they work without the Modular Soldiers mod; this file is that loader in the
-- mod itself, running the scripts next to it.
--
-- Every copy is preloaded by QuarterMaster as "msEngine/<mod id>" before main.lua
-- runs. The first one required looks at all of them and starts the newest (the
-- Modular Soldiers mod wins a tie, so its live files run); every later require
-- gets that same engine. Having the Modular Soldiers mod installed is the way to be
-- sure of the newest engine; without it a unit mod's own copy runs.
-- In a unit mod:  require("msEngine/<mod id>")  before its own files.
-- =========================================================
local VERSION = "0.10.0"
local PREFIX = "msEngine/"
local MODULE_NAME = ...
local FROM = type(MODULE_NAME) == "string" and MODULE_NAME:sub(#PREFIX + 1) or "?"
local HOME = "modularSoldiers"

-- @engine-modules (tools/bundle.py puts the scripts themselves here)
local MODULES = { "svg", "live", "rig", "hands", "items", "props", "dead", "kits", "poseEdits", "poses", "frame", "variants", "paint", "sets" }
local function init()
    for _, name in ipairs(MODULES) do require("includes/mods/modularSoldiers/" .. name) end
end
-- @end-engine-modules

local function parts(v)
    local a, b, c = tostring(v or ""):match("^(%d+)%.(%d+)%.(%d+)")
    return tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
end

-- does copy `a` beat copy `b`: a newer version, or the same one from the mod itself
local function beats(a, b)
    local a1, a2, a3 = parts(a.version)
    local b1, b2, b3 = parts(b.version)
    if a1 ~= b1 then return a1 > b1 end
    if a2 ~= b2 then return a2 > b2 end
    if a3 ~= b3 then return a3 > b3 end
    return a.from == HOME and b.from ~= HOME
end

local me = { version = VERSION, from = FROM, init = init }
if rawget(_G, "msEngineScanning") then return me end -- another copy is choosing
if rawget(_G, "msEngine") then return msEngine end   -- already chosen and started

local best, copies = me, 1
msEngineScanning = true
for name, load in pairs(package.preload) do
    if type(name) == "string" and name ~= MODULE_NAME and name:sub(1, #PREFIX) == PREFIX and type(load) == "function" then
        local ok, other = pcall(load, name)
        if ok and type(other) == "table" and type(other.init) == "function" then
            copies = copies + 1
            if beats(other, best) then best = other end
        end
    end
end
msEngineScanning = nil

msEngine = { version = best.version, from = best.from, copies = copies }
best.init()
print(string.format("[modularSoldiers] engine %s from %s (%d cop%s found)", best.version, best.from, copies,
    copies == 1 and "y" or "ies"))
return msEngine
