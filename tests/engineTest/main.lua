-- Engine election test (msEngine). Emulates QuarterMaster's preloading (every module patch is in
-- package.preload before main.lua runs), then requires the way the mods' main.lua appends do, and
-- checks that every copy hands out the same working engine.
--   lovec tests/engineTest <case>
-- cases: see CASES (one run per case); "edges" checks that no frame cuts a soldier off; the last six
-- use the real unit mods in ../../workspace (their carried copies and their looks)
-- Run tools/bundle.py first: the unit copies are engine/msEngine.lua.
function love.errorhandler(msg)
    print(debug.traceback(tostring(msg), 2))
    os.exit(1)
end
local REPO = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local CASES = { "painted", "edges", "home", "homeAndSame", "homeAndNewer", "unitFirstNewer", "unitOnly", "twoUnits", "stossAlone",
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

-- a real unit mod (../../workspace/<folder>): its carried engine copy, plus its look
-- file run after the engines are required (as its main.lua append does)
local UNIT_MODS = "../../workspace/"
local looks = {}
local function realUnit(folder, id, noLook)
    preload("msEngine/" .. id, read(REPO .. UNIT_MODS .. folder .. "/qm/msEngine.lua"), "@" .. folder .. "/qm/msEngine.lua")
    if not noLook then looks[#looks + 1] = REPO .. UNIT_MODS .. folder .. "/script_look.lua" end
end

-- every unit mod that carries the engine, without the Modular Soldiers mod
local function allUnits()
    realUnit("axis-units/stossTrupp", "stossTrupp")
    realUnit("axis-units/sturmGrenadiers", "sturmGrenadiers")
    realUnit("axis-units/italianBlackshirts", "italianBlackshirts")
    realUnit("sargeSidearm", "sargeSidearm", true)
end

-- case -> setup, first require, expected winner, variant that must draw
local SETUP = {
    painted = { function() home(); allUnits() end, "msEngine/modularSoldiers", "modularSoldiers" },
    stossAlone = { function() realUnit("axis-units/stossTrupp", "stossTrupp") end, "msEngine/stossTrupp", "stossTrupp", "stoss" },
    stossWithHome = { function() home(); realUnit("axis-units/stossTrupp", "stossTrupp") end, "msEngine/modularSoldiers",
        "modularSoldiers", "stoss" },
    sturmAlone = { function() realUnit("axis-units/sturmGrenadiers", "sturmGrenadiers") end, "msEngine/sturmGrenadiers",
        "sturmGrenadiers", "sturm" },
    italiansAlone = { function() realUnit("axis-units/italianBlackshirts", "italianBlackshirts") end,
        "msEngine/italianBlackshirts", "italianBlackshirts", "ita" },
    -- the copies are all the same version: whichever is required first wins the tie
    allUnits = { allUnits, "msEngine/sargeSidearm", "sargeSidearm", "sturm", { "stoss", "ita" } },
    allWithHome = { function() home(); allUnits() end, "msEngine/stossTrupp", "modularSoldiers", "stoss",
        { "sturm", "ita" } },
    home = { function() home() end, "msEngine/modularSoldiers", "modularSoldiers" },
    edges = { function() home() end, "msEngine/modularSoldiers", "modularSoldiers" },
    homeAndSame = { function() home(); unit("stossTrupp") end, "msEngine/modularSoldiers", "modularSoldiers" },
    homeAndNewer = { function() home(); unit("stossTrupp", "9.0.0") end, "msEngine/modularSoldiers", "stossTrupp" },
    unitFirstNewer = { function() home(); unit("stossTrupp", "9.0.0") end, "msEngine/stossTrupp", "stossTrupp" },
    unitOnly = { function() unit("stossTrupp") end, "msEngine/stossTrupp", "stossTrupp" },
    twoUnits = { function() unit("stossTrupp", "0.0.1"); unit("sturmGrenadiers") end, "msEngine/stossTrupp", "sturmGrenadiers" },
}

local function checkSheets()
    local hook = { hand = { 0, 0 }, grip = { map = "hook" } }
    local choose = soldierRig.handPiece
    assert(choose(hook, { handHook = true, handGrip = true }) == "handHook")
    assert(choose(hook, { handGrip = true, handFist = true }) == "handGrip")
    assert(choose(hook, { handFist = true }) == "handFist" and not choose(hook, {}))
    local closing = soldierPoses.get("reload8", "axis")
    assert(choose(closing.left) == "handGrab")
    assert(choose(closing.left, { handWide = true, handGrip = true }) == "handWide")
    assert(choose(closing.left, { handGrip = true }) == "handGrip")
    for i = 5, 7 do
        local palm = soldierPoses.get("reload" .. i, "axis").right.grip
        assert(palm.map == "palm" and palm.flip and not closing.right.grip.flip)
    end
    assert(not choose({ hand = {}, grip = { map = "wrap", under = true } }, { handFist = true }))
    local function checkPistol(name, state)
        local pose = assert(soldierPoses.get(state, name))
        local body = pose.flipY or pose
        for _, prop in ipairs(body.props) do
            if prop[1] == "pistol" then
                assert(prop.hand and body[prop.hand].hand, name .. " pistol has no wrist")
                assert(math.abs(prop[2]) <= 2 and math.abs(prop[3] + prop.len / 2) < 1,
                    name .. " slide misses grip")
                return
            end
        end
        error(name .. " missing pistol")
    end
    for _, name in ipairs({ "officer", "fj", "vg", "french", "crew" }) do checkPistol(name, "pistol") end
    for _, state in ipairs({ "sidearmDraw", "sidearmRaise", "sidearmAim", "sidearmFire" }) do
        checkPistol("sarge", state)
    end
    modLibrary = { readModFile = function(_, rel)
        if rel:match("/parts%.%w+$") then return love.filesystem.newFileData(read(REPO .. rel), rel) end
    end }
    local frames = 0
    for name in ("allied axis commando crew feld fj french frie infiltrator ita jager luft mannequin officer para sarge ss stoss sturm vg volks"):gmatch("%w+") do
        local base = name == "mannequin" and "axis" or name
        local kit = soldierKits.copy(assert(soldierKits[base], name))
        local folder = "templates/" .. name
        kit.images = modularSoldiers.painted.load("test", folder)
        local layout = assert(loadstring(read(REPO .. folder .. "/parts.lua")))()
        for key in pairs(layout.pieces) do assert(kit.images[key], name .. "/" .. key) end
        local crouch = assert(kit.images.torsoCrouch, name)
        assert(crouch.completeCrouch, name .. " missing cover layout flag")
        if name == "axis" or name == "allied" then
            local cover = soldierPoses.get("pinCover", base)
            -- Put a marker in clear space, away from the painted silhouette.
            local function visible(layer)
                local marked = soldierKits.copy(cover)
                marked[layer] = { { "lowerBack", 35, -54, 0 } }
                local data = soldierRig.bakePixels(kit, marked)
                local x = data:getWidth()/2 + cover.helmet[1] + 35
                local y = data:getHeight()/2 + cover.helmet[2] - 54
                local _, _, _, alpha = data:getPixel(math.floor(x), math.floor(y))
                return alpha > 0.5
            end
            assert(not visible("back") and not visible("gear"), "extra layer behind complete " .. name)
            crouch.completeCrouch = nil
            assert(visible("back"), "missing legacy back " .. name)
            if name == "allied" then assert(visible("gear"), "missing shared gear") end
            crouch.completeCrouch = true
            kit.images.torsoCrouch = nil
            assert(visible("back"), "missing fallback back " .. name)
            kit.images.torsoCrouch = crouch
        end
        for _, key in pairs(soldierRig.HAND_DETAIL) do assert(kit.images[key], name .. "/" .. key) end
        for _, state in ipairs(soldierPoses.ORDER) do
            local pose = soldierPoses.get(state, base)
            if pose then
                local body = pose.flipY or pose
                for _, side in ipairs({ "left", "right" }) do
                    local wanted = choose(body[side])
                    assert(not wanted or kit.images[wanted], name .. "/" .. state .. "/" .. tostring(wanted))
                end
                soldierRig.bake(kit, pose):release()
                frames = frames + 1
            end
        end
        collectgarbage()
    end
    print("Painted frames: " .. frames)
end

-- No pose may have solid pixels on its canvas edge: there the frame cuts the soldier off.
-- Every kit as the rig draws it, and again with its template sheet's painted pieces.
-- (not the dead bodies: they lie in the game's own frame)
local function checkEdges()
    modLibrary = { readModFile = function(_, rel)
        if rel:match("/parts%.%w+$") then return love.filesystem.newFileData(read(REPO .. rel), rel) end
    end }
    local frames, cut = 0, {}
    local function check(kit, label, name)
        for _, state in ipairs(soldierPoses.ORDER) do
            local pose = soldierPoses.get(state, name)
            if pose and not pose.dead then
                local pixels = soldierRig.bakePixels(kit, pose)
                local w, h = pixels:getDimensions()
                local solid = false
                local function look(x, y)
                    local _, _, _, alpha = pixels:getPixel(x, y)
                    solid = solid or alpha > 0.5
                end
                for x = 0, w - 1 do look(x, 0); look(x, h - 1) end
                for y = 0, h - 1 do look(0, y); look(w - 1, y) end
                pixels:release()
                if solid then cut[#cut + 1] = label .. "/" .. state end
                frames = frames + 1
            end
        end
        collectgarbage()
    end
    for _, name in ipairs({ "allied", "axis", "commando", "crew", "feld", "fj", "french", "frie", "infiltrator",
        "jager", "luft", "officer", "para", "sarge", "ss", "vg", "volks" }) do
        local kit = assert(soldierKits[name], name)
        check(kit, name, name)
        kit = soldierKits.copy(kit)
        kit.images = modularSoldiers.painted.load("test", "templates/" .. name)
        check(kit, name .. " painted", name)
    end
    assert(#cut == 0, #cut .. " of " .. frames .. " frames cut off: " .. table.concat(cut, ", "))
    print("Whole frames: " .. frames)
end

local function run(case)
    local s = assert(SETUP[case], "unknown case " .. case)
    s[1]()
    local e = require(s[2])
    for name in pairs(package.preload) do
        if name:sub(1, 9) == "msEngine/" then assert(require(name) == e, "a different engine from " .. name) end
    end
    assert(e.from == s[3], "expected the engine from " .. s[3] .. ", got " .. tostring(e.from))
    for _, path in ipairs(looks) do assert(loadstring(read(path), "@" .. path))() end
    if case == "painted" then checkSheets() end
    if case == "edges" then checkEdges() end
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
