-- Engine election test (msEngine). Emulates QuarterMaster's preloading (every module patch is in
-- package.preload before main.lua runs), then requires the way the mods' main.lua appends do, and
-- checks that every copy hands out the same working engine.
--   lovec tests/engineTest <case>
-- cases: see CASES (one run per case); the last six use the real unit mods in ../mnb-qm-mods (their
-- carried copies and their looks)
-- Run tools/bundle.py first: the unit copies are engine/msEngine.lua.
local REPO = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local CASES = { "home", "homeAndSame", "homeAndNewer", "unitFirstNewer", "unitOnly", "twoUnits", "stossAlone",
    "stossWithHome", "sturmAlone", "italiansAlone", "allUnits", "allWithHome" }

local function read(path)
    local f = assert(io.open(path, "rb"), "missing " .. path)
    local s = f:read("*a")
    f:close()
    return s
end

local function preload(name, text, chunkname)
    package.preload[name] = assert(loadstring(text, chunkname or ("@" .. name)))
end

-- the Modular Soldiers mod itself: its loader and its scripts as separate modules
local function home()
    for _, n in ipairs({ "rig", "hands", "props", "dead", "kits", "poseEdits", "poses", "frame", "variants", "paint" }) do
        preload("includes/mods/modularSoldiers/" .. n, read(REPO .. "script_" .. n .. ".lua"), "@script_" .. n .. ".lua")
    end
    preload("msEngine/modularSoldiers", read(REPO .. "script_engine.lua"), "@script_engine.lua")
end

-- a unit mod carrying the bundle, optionally claiming another version
local function unit(id, version)
    local text = read(REPO .. "engine/msEngine.lua")
    if version then text = text:gsub('local VERSION = "[^"]+"', 'local VERSION = "' .. version .. '"', 1) end
    preload("msEngine/" .. id, text, "@msEngine.lua(" .. id .. ")")
end

-- a real unit mod next to this repo (../mnb-qm-mods/<folder>): its carried engine copy, plus its look
-- file run after the engines are required (as its main.lua append does)
local UNIT_MODS = "../mnb-qm-mods/"
local looks = {}
local function realUnit(folder, id, noLook)
    preload("msEngine/" .. id, read(REPO .. UNIT_MODS .. folder .. "/qm/msEngine.lua"), "@" .. folder .. "/qm/msEngine.lua")
    if not noLook then looks[#looks + 1] = REPO .. UNIT_MODS .. folder .. "/script_look.lua" end
end

-- every unit mod that carries the engine, without the Modular Soldiers mod
local function allUnits()
    realUnit("stossTrupp", "stossTrupp")
    realUnit("sturmGrenadiers", "sturmGrenadiers")
    realUnit("italianBlackshirts", "italianBlackshirts")
    realUnit("sargeSidearm", "sargeSidearm", true)
end

-- case -> setup, first require, expected winner, variant that must draw
local SETUP = {
    stossAlone = { function() realUnit("stossTrupp", "stossTrupp") end, "msEngine/stossTrupp", "stossTrupp", "stoss" },
    stossWithHome = { function() home(); realUnit("stossTrupp", "stossTrupp") end, "msEngine/modularSoldiers",
        "modularSoldiers", "stoss" },
    sturmAlone = { function() realUnit("sturmGrenadiers", "sturmGrenadiers") end, "msEngine/sturmGrenadiers",
        "sturmGrenadiers", "sturm" },
    italiansAlone = { function() realUnit("italianBlackshirts", "italianBlackshirts") end,
        "msEngine/italianBlackshirts", "italianBlackshirts", "ita" },
    -- the copies are all the same version: whichever is required first wins the tie
    allUnits = { allUnits, "msEngine/sargeSidearm", "sargeSidearm", "sturm", { "stoss", "ita" } },
    allWithHome = { function() home(); allUnits() end, "msEngine/stossTrupp", "modularSoldiers", "stoss",
        { "sturm", "ita" } },
    home = { function() home() end, "msEngine/modularSoldiers", "modularSoldiers" },
    homeAndSame = { function() home(); unit("stossTrupp") end, "msEngine/modularSoldiers", "modularSoldiers" },
    homeAndNewer = { function() home(); unit("stossTrupp", "9.0.0") end, "msEngine/modularSoldiers", "stossTrupp" },
    unitFirstNewer = { function() home(); unit("stossTrupp", "9.0.0") end, "msEngine/stossTrupp", "stossTrupp" },
    unitOnly = { function() unit("stossTrupp") end, "msEngine/stossTrupp", "stossTrupp" },
    twoUnits = { function() unit("stossTrupp", "0.0.1"); unit("sturmGrenadiers") end, "msEngine/stossTrupp", "sturmGrenadiers" },
}

local function run(case)
    local s = assert(SETUP[case], "unknown case " .. case)
    s[1]()
    local e = require(s[2])
    for name in pairs(package.preload) do
        if name:sub(1, 9) == "msEngine/" then assert(require(name) == e, "a different engine from " .. name) end
    end
    assert(e.from == s[3], "expected the engine from " .. s[3] .. ", got " .. tostring(e.from))
    for _, path in ipairs(looks) do assert(loadstring(read(path), "@" .. path))() end
    local variants = { s[4] }
    for _, v in ipairs(s[5] or {}) do variants[#variants + 1] = v end
    for _, v in ipairs(variants) do
        local man = { tag = "axis", state = "fire" }
        assert(modularSoldiers.setVariant(man, v), "variant " .. v .. " not registered")
        assert(modularSoldiers.frame(man), "no frame for variant " .. v)
    end
    assert(soldierRig and soldierKits and soldierPoses and modularSoldiers, "globals missing")
    assert(modularSoldiers.frame and modularSoldiers.setVariant and modularSoldiers.newUnit, "API missing")
    local img = soldierRig.bake(soldierKits.axis, soldierPoses.get("idle", "axis"))
    assert(img and img:getWidth() > 0, "bake failed")
    -- a variant registered the way unit mods do it
    soldierKits.testUnit = soldierKits.copy(soldierKits.axis)
    soldierPoses.addKit("testUnit", "axis", true)
    modularSoldiers.addVariant("testUnit", "axis", "Test")
    local soldier = { tag = "axis", state = "aim" }
    assert(modularSoldiers.setVariant(soldier, "testUnit"), "setVariant failed")
    assert(modularSoldiers.frame(soldier), "no variant frame")
    print(string.format("PASS %s: engine %s from %s, %d copies", case, e.version, e.from, e.copies))
end

function love.load(args)
    local case = args[1]
    if not case then
        print("give a case (each needs fresh globals, so one run per case): " .. table.concat(CASES, ", "))
        love.event.quit(1)
        return
    end
    local ok, err = pcall(run, case)
    if not ok then print("FAIL " .. case .. ": " .. tostring(err)) end
    love.event.quit(ok and 0 or 1)
end
