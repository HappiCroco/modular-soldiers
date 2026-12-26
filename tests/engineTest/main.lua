-- Engine election test (msEngine). Emulates QuarterMaster's preloading (every module patch is in
-- package.preload before main.lua runs), then requires the way the mods' main.lua appends do, and
-- checks that every copy hands out the same working engine.
--   lovec tests/engineTest <case>
-- cases: see CASES (one run per case); "edges" checks that no frame cuts a soldier off, "drawn" that a
-- drawing arrives pixel by pixel; the last six
-- use the real unit mods in ../../workspace (their carried copies and their looks)
-- Run tools/bundle.py first: the unit copies are engine/msEngine.lua.
function love.errorhandler(msg)
    print(debug.traceback(tostring(msg), 2))
    os.exit(1)
end
local REPO = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local CASES = { "painted", "edges", "drawn", "sets", "home", "homeAndSame", "homeAndNewer", "unitFirstNewer", "unitOnly", "twoUnits", "stossAlone",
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
    local loader = read(REPO .. "script_engine.lua")
    for n in loader:match("local MODULES = (%b{})"):gmatch('"(%w+)"') do
        preload("includes/mods/modularSoldiers/" .. n, read(REPO .. "script_" .. n .. ".lua"), "@script_" .. n .. ".lua")
    end
    preload("msEngine/modularSoldiers", loader, "@script_engine.lua")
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
    drawn = { function() home() end, "msEngine/modularSoldiers", "modularSoldiers" },
    sets = { function() home() end, "msEngine/modularSoldiers", "modularSoldiers" },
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
        if rel:match("/parts%.%w+$") and not rel:match("svg$") then return love.filesystem.newFileData(read(REPO .. rel), rel) end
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
        if rel:match("/parts%.%w+$") and not rel:match("svg$") then return love.filesystem.newFileData(read(REPO .. rel), rel) end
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
        kit.joined = true
        check(kit, name .. " joined", name)
    end
    assert(#cut == 0, #cut .. " of " .. frames .. " frames cut off: " .. table.concat(cut, ", "))
    print("Whole frames: " .. frames)
end

-- a folder with poses.lua and a finished picture, and no parts sheet
local function checkSets()
    local files = {
        ["man/parts.lua"] = "return { pieces = {}, shoulders = { left = { -20, 1 } } }",
        ["man/poses.lua"] = [[return {
            poses = { aim = { helmet = { 3, 0 }, right = { foreFrom = false }, gun = { x = 10, angle = 90 } }, wave = { from = "aim" } },
            sets = { reload = { times = { 1, 3 }, "wave", "aim" }, walk = { every = 0.1, "wave" }, call = "seen" },
        }]],
        ["man/frames/seen.png"] = love.image.newImageData(8, 6):encode("png"):getString(),
        ["bare/poses.lua"] = "return { poses = { call = {} } }",
    }
    modLibrary = { readModFile = function(_, rel) return files[rel] and love.filesystem.newFileData(files[rel], rel) end }
    modularSoldiers.load("test", { { folder = "man", look = "axis" }, { folder = "bare", name = "bareMan", unit = "axis" } })
    local look = assert(modularSoldiers.sets.of[modularSoldiers.painted.reskins.axis.kit], "no look")
    assert(look.kit.shoulders.left[1] == -20 and look.kit.shoulders.right[1] > 0, "shoulders")
    assert(look:pose("aim").helmet[1] == 3 and not look:pose("aim").right.foreFrom and look:pose("aim").left.elbow, "own pose")
    assert(look:pose("fire") == look:pose("aim") and look:pose("wave").helmet[1] == 3, "poses that share")
    assert(soldierPoses.get("aim", "axis").helmet[1] ~= 3, "the engine's pose changed")
    local man = { tag = "axis", state = "reload1", stateTimer = 0.3, faction = "axis" }
    local function now(state, timer, moving) man.state, man.stateTimer, man.moving = state, timer, moving or 0 return look:now(man) end
    assert(now("reload1", 0.3) == "wave" and now("reload10", 0.4) == "aim" and now("reload2", 0.6) == "wave", "a list over a chain")
    assert(now("idle", 0) == "idle" and now("idle", 0, 1) == "wave", "walking")
    assert(now("call", 0) == "seen" and modularSoldiers.frame(man):getWidth() == 8, "a finished picture")
    man.state = "aim"
    local angle, x, y = modularSoldiers.gun(man, 0, 0, 0, 1, 1)
    assert(math.abs(angle - math.pi / 2) < 1e-6 and math.abs(x) < 1e-6 and math.abs(y - 5) < 1e-6, "the weapon's place")
    local bare = modularSoldiers.setVariant({ tag = "axis", state = "call", name = "Hans" }, "bareMan")
    assert(bare.name == "Hans" and modularSoldiers.frame(bare), "a soldier of his own")
end

-- A drawn piece arrives as it was worked out, also when it is an odd number of pixels wide or high.
local function checkDrawn()
    for wide = 8, 9 do for high = 8, 9 do
        local text = {}
        for i = 0, wide - 1 do text[#text + 1] = ('<rect x="%g" y="0" width="0.5" height="%g" fill="#%s"/>'):format(i / 2, high / 2, i % 2 == 0 and "ff0000" or "0000ff") end
        local canvas = love.graphics.newCanvas(20, 20, { msaa = 8, dpiscale = 2 })
        love.graphics.setCanvas(canvas)
        love.graphics.origin()
        love.graphics.translate(5, 5)
        soldierLive.draw({ live = soldierSvg.piece(table.concat(text)) })
        love.graphics.setCanvas()
        local pixels = canvas:newImageData()
        for y = 0, high - 1 do for x = 0, wide - 1 do
            local r, _, b, a = pixels:getPixel(10 + x, 10 + y)
            assert(a > 0.95 and (x % 2 == 0 and r - b or b - r) > 0.9, ("%d x %d pixels: torn at %d, %d"):format(wide, high, x, y))
        end end
    end end
end

-- What hangs on an arm knows how far that is raised and which way it points, however his body is turned.
local function checkLimbSeen()
    local kit = modularSoldiers.newUnit({ name = "seen", base = "axis" })
    modLibrary = { readModFile = function(_, rel) 
        local path = REPO .. "templates/live/" .. rel:match("[^/]+$")
        local there = io.open(path, "rb")
        if not there then return nil end
        there:close()
        return love.filesystem.newFileData(read(path), rel)
    end }
    assert(modularSoldiers.paint("seen", "test", "templates/live") > 0)
    local got = {}
    local draw = soldierLive.draw
    soldierLive.draw = function(p, ...) if p.name == "pad" then got[#got + 1] = { soldierLive.man.raised, soldierLive.man.out } end return draw(p, ...) end
    local long = kit.images.upperArmLeft.by - kit.images.upperArmLeft.ay
    for _, side in ipairs({ "left", "right" }) do
        kit.extras = { { name = "pad", on = side .. "Arm", order = 32, piece = { name = "pad", ax = 0, ay = 0, live = soldierSvg.piece('<rect width="4" height="4"/>') } } }
        for _, turned in ipairs({ 0, -40, 75 }) do for _, way in ipairs({ 0, 90, 200 }) do
            local s = kit.shoulders[side]
            local a, w = math.rad(turned), math.rad(way) * (side == "left" and 1 or -1)
            local function at(x, y) return { x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a) } end
            local e = at(s[1] - math.sin(w) * long / 2, s[2] + math.cos(w) * long / 2) -- half its length: raised by 30
            local other = side == "left" and "right" or "left"
            soldierRig.bake(kit, { helmet = { 0, 0, 0 }, body = { angle = turned }, [side] = { elbow = e, hand = { e[1], e[2] + 20 }, exact = true, grip = {} }, [other] = { elbow = { 0, 10 }, hand = { 0, 30 }, exact = true, grip = {} } })
            local v = got[#got]
            assert(v and math.abs(v[1] - 30) < 0.5 and math.abs((v[2] - way + 180) % 360 - 180) < 0.5, ("%s arm, body %d, way %d: %s, %s"):format(side, turned, way, tostring(v and v[1]), tostring(v and v[2])))
        end end
    end
    soldierLive.draw = draw
    assert(not soldierLive.man.raised, "and nothing else is told so")
end

-- Parts of his own on a sheet: the view that is nearest to his arm is drawn, turned with his body, and a single box as it is.
local function checkViews()
    local kit = modularSoldiers.newUnit({ name = "views", base = "axis" })
    local sheet = love.image.newImageData(240, 120)
    local function box(x, r, g, b) for px = x * 2, x * 2 + 39 do for py = 0, 19 do sheet:setPixel(px, py, r, g, b, 1) end end end -- 20 wide, 10 high, at detail 2
    box(0, 1, 0, 0) box(30, 0, 1, 0) box(60, 0, 0, 1)
    local own = [[own = {
        pad = { on = "leftArm", order = 50, line = false, { 0, 0, 20, 10, 10, 5, raised = 20, out = 0 }, { 30, 0, 20, 10, 10, 5, raised = 80, out = 90 } },
        tank = { 60, 0, 20, 10, 10, 30, on = "torso", order = 51, line = false }, gone = { 500, 0, 20, 10, 10, 5, on = "torso" }, broken = 7,
    }, pieces =]]
    modLibrary = { readModFile = function(_, rel)
        local name = rel:match("[^/]+$")
        if name == "parts.png" then return love.filesystem.newFileData(sheet:encode("png"):getString(), rel) end
        local f = io.open(REPO .. "templates/live/" .. name, "rb")
        if not f then return nil end
        local text = f:read("*a")
        f:close()
        return love.filesystem.newFileData(name == "parts.lua" and text:gsub("pieces =", own, 1) or text, rel)
    end }
    assert(modularSoldiers.paint("views", "test", "templates/live") > 0 and #kit.extras == 2, "two parts, and the two that aren't any are left out")
    local s, long = kit.shoulders.left, kit.images.upperArmLeft.by - kit.images.upperArmLeft.ay
    local function seen(raised, out, turned) -- how wide and high each colour is
        local far, w = long * math.sin(math.rad(raised)), math.rad(out)
        local e = { s[1] - math.sin(w) * far, s[2] + math.cos(w) * far }
        if turned then e = { -(s[2] + math.cos(w) * far), s[1] - math.sin(w) * far } end
        local pixels = soldierRig.bakePixels(kit, { helmet = { 0, 0, turned and 90 or 0 }, body = { angle = turned and 90 or 0 }, size = { 160, 160 },
            left = { elbow = e, hand = { e[1], e[2] + 9 }, exact = true, grip = {} }, right = { elbow = { 0, 10 }, hand = { 0, 30 }, exact = true, grip = {} } })
        local box = {}
        pixels:mapPixel(function(x, y, r, g, b, a)
            local c = a > 0.9 and (r > 0.9 and g + b < 0.1 and "red" or g > 0.9 and r + b < 0.1 and "green" or b > 0.9 and r + g < 0.1 and "blue")
            if c then local q = box[c] or { x, y, x, y } box[c] = { math.min(q[1], x), math.min(q[2], y), math.max(q[3], x), math.max(q[4], y) } end
            return r, g, b, a
        end)
        return function(c) return box[c] and ("%dx%d"):format((box[c][3] - box[c][1]) / kit.detail + 0.6, (box[c][4] - box[c][2]) / kit.detail + 0.6) end
    end
    local down, up, turned = seen(25, 10), seen(75, 80), seen(75, 80, true)
    assert(down("red") and not down("green") and up("green") and not up("red"), "each arm has its own view")
    local function near(size, w, h) local a, b = size:match("(%d+)x(%d+)") return math.abs(a - w) <= 2 and math.abs(b - h) <= 2 end
    assert(near(up("green"), 20, 10) and near(turned("green"), 10, 20), "it turns with his body: " .. up("green") .. ", " .. turned("green"))
    assert(near(down("blue"), 20, 10), "a single box is drawn as it is")
end

-- Hands and things: each has a layer of its own, a wrist stays in its sleeve however the hand is turned, an inked fold comes with the
-- bend, and an arm stands as the game's until its hand is moved.
local function checkHands()
    local kit = modularSoldiers.newUnit({ name = "layers", base = "allied" })
    modLibrary = { readModFile = function(_, rel)
        local f = io.open(REPO .. "templates/live/" .. rel:match("[^/]+$"), "rb")
        local text = f and f:read("*a")
        if f then f:close() end
        return text and love.filesystem.newFileData(text, rel)
    end }
    assert(modularSoldiers.paint("layers", "test", "templates/live") > 0)
    local function square(name, r, g, b, w, h)
        local pixels = love.image.newImageData(w * 2, h * 2)
        pixels:mapPixel(function() return r, g, b, 1 end)
        return modularSoldiers.painted.makePiece(pixels, { 0, 0, w, h, w / 2, 13 }, false, 2, name)
    end
    for name in pairs(kit.images) do if name:find("^hand") then kit.images[name] = square(name, 1, 0, 0, 12, 20) end end
    local green = love.image.newImageData(40, 40)
    green:mapPixel(function() return 0, 1, 0, 1 end)
    kit.items = { paper = love.graphics.newImage(green, { dpiscale = 2 }) }
    local function frame(more, thing, wrist)
        local pose = { size = { 160, 160 }, helmet = { 0, -20, 0 }, body = { angle = 0 }, props = thing and { thing },
            left = { hand = { -18, 0 }, elbow = { -20, -14 }, exact = true, grip = {} }, right = { hand = { 18, 30 }, elbow = { 18, 2 }, exact = true, grip = {}, wrist = wrist or 0 } }
        for k, v in pairs(more or {}) do pose[k] = v end
        return soldierRig.bakePixels(kit, pose)
    end
    local function at(pixels, x, y)
        local r, g, b = pixels:getPixel(math.floor(pixels:getWidth() / 2 + x * 2), math.floor(pixels:getHeight() / 2 + y * 2))
        return r > 0.8 and g < 0.2 and "hand" or g > 0.8 and r < 0.2 and "thing" or "else"
    end
    local function on(layer) return { "paper", 18, 33, 0, layer = layer } end
    for _, c in ipairs({ { nil, "mid", "hand" }, { nil, "over", "thing" }, { nil, "top", "thing" }, { nil, 21, "thing" }, { nil, 19, "hand" }, { { rightHand = 15.5 }, "mid", "thing" }, { { rightHand = 15.5 }, 15, "hand" },
        { { rightHand = 37 }, "over", "hand" } }) do
        assert(at(frame({ order = c[1] }, on(c[2])), 18, 33) == c[3], ("a thing at %s, his hand at %s"):format(tostring(c[2]), tostring(c[1] and c[1].rightHand)))
    end
    assert(at(frame({ order = { rightHand = 15.5 } }, on("mid")), 18, 14) == "else", "and his sleeve still lies over it")

    for _, wrist in ipairs({ -50, 0, 50 }) do -- the sleeve is 6 wide there, the painted wrist 12
        local pixels, out = frame(nil, nil, wrist), 0
        for y = 5, 19, 0.5 do for x = 4, 34, 0.5 do if at(pixels, x, y) == "hand" then out = out + 1 end end end
        assert(out == 0, ("bent by %d, %d pixels of his wrist stick out of the sleeve"):format(wrist, out))
    end

    for _, wrist in ipairs({ -40, 40 }) do -- the sleeve's end turns along with the hand: it is longer on the side away from where that points
        local pixels, turned = frame(nil, nil, wrist), math.rad(wrist)
        local wx, wy = 18 + math.sin(turned) * 6.5, 30 - math.cos(turned) * 6.5
        local function low(side)
            for y = wy + 5, wy - 5, -0.25 do
                local r, g, _, a = pixels:getPixel(math.floor(pixels:getWidth() / 2 + (wx + side * 2.5) * 2), math.floor(pixels:getHeight() / 2 + y * 2))
                if a > 0.9 and r > 0.25 and g > 0.25 then return y end
            end
        end
        local off = low(-1) - low(1)
        assert(off * wrist < 0, ("bent by %d, the left side of the sleeve's end lies %.1f lower"):format(wrist, off))
    end

    kit.images.upperArmLeft.folds, kit.images.upperArmLeft.crease = 0, "0000ff 2"
    local function inked(elbow, hand)
        local n = 0
        frame({ left = { elbow = elbow, hand = hand, exact = true, grip = {} } }):mapPixel(function(_, _, r, g, b, a) if b > 0.8 and r + g < 0.3 then n = n + 1 end return r, g, b, a end)
        return n
    end
    assert(inked({ -40, -28 }, { -36, 2 }) > 20 and inked({ -18, -8 }, { -18, 14 }) == 0, "the fold is there when he bends his arm")

    local usual = soldierRig.joinedPose(kit, soldierPoses.get("reload1", "allied"))
    local function elbow(dx) local pose = soldierRig.merge(usual, { right = { hand = { usual.right.hand[1] + dx, usual.right.hand[2] } } }) return soldierRig.bones(kit, pose).right.elbow end
    local s, a, b = usual.right.settled, elbow(0), elbow(20)
    assert(math.abs(a[1] - s[3]) + math.abs(a[2] - s[4]) < 0.01 and b[1] - a[1] > 3, "the elbow is the game's, and comes along with a hand that is moved")
end

-- The fallen man out of pieces: his limbs go where the pose puts them, what he carries for the view from above stays off, and a sheet that
-- has him as one picture still shows that.
local function checkFallen()
    local kit = modularSoldiers.newUnit({ name = "fallen", base = "allied" })
    modLibrary = { readModFile = function(_, rel)
        local f = io.open(REPO .. "templates/live/" .. rel:match("[^/]+$"), "rb")
        local text = f and f:read("*a")
        if f then f:close() end
        return text and love.filesystem.newFileData(text, rel)
    end }
    assert(modularSoldiers.paint("fallen", "test", "templates/live") > 0)
    local pose = soldierPoses.get("dead", "fallen")
    assert(soldierRig.isFallen(kit, pose), "his sheet has him in pieces")
    local function red(name)
        local pixels = love.image.newImageData(40, 40)
        pixels:mapPixel(function() return 1, 0, 0, 1 end)
        return modularSoldiers.painted.makePiece(pixels, { 0, 0, 20, 20, 10, 10 }, false, 2, name)
    end
    local function middle(p) -- of what is red
        local x, y, n, wide, high = 0, 0, 0, nil, nil
        local pixels = soldierRig.bakePixels(kit, p)
        wide, high = pixels:getDimensions()
        pixels:mapPixel(function(px, py, r, g, b, a) if r > 0.8 and g < 0.2 then x, y, n = x + px, y + py, n + 1 end return r, g, b, a end)
        return n > 0 and (x / n - wide / 2) / 2, n > 0 and (y / n - high / 2) / 2, n
    end
    kit.images.deadBootLeft = red("deadBootLeft")
    local legs = soldierRig.merge(pose, { legs = { right = false } })
    local x, y = middle(legs)
    local moved = soldierRig.merge(legs, { legs = { left = { foot = { pose.legs.left.foot[1] - 12, pose.legs.left.foot[2] } } } })
    assert(math.abs(x - pose.legs.left.foot[1]) < 7 and middle(moved) < x - 6, "his boot is at his foot, and goes with it")
    kit.images.deadBootLeft = nil

    local bones = soldierRig.bones(kit, pose)
    local a, b = bones.left.elbow, soldierRig.bones(kit, soldierRig.merge(pose, { left = { hand = { -20, 4 } } })).left.elbow
    local S = bones.left.shoulder
    assert(math.abs(a[1] - pose.left.elbow[1]) + math.abs(a[2] - pose.left.elbow[2]) < 0.01, "his arms lie as the game's own man has them")
    for _, e in ipairs({ b }) do assert(math.abs(math.sqrt((e[1] - S[1]) ^ 2 + (e[2] - S[2]) ^ 2) - soldierRig.FALLEN.upper) < 0.6, "his upper arm stays as long as it is") end

    kit.extras = { { name = "pack", on = "torso", piece = red("pack") } }
    local _, _, none = middle(pose)
    kit.extras[1].poses = "fallen"
    local _, _, some = middle(pose)
    assert(none == 0 and some > 100, "what hangs on his back isn't seen from the front, unless it says so")
    kit.extras = nil

    -- a taller frame, for a cap, has him lower by half of what it is taller
    local tall = soldierPoses.get("dead", "officer")
    assert(tall.size[2] == 123 and tall.helmet[2] == pose.helmet[2] + 3.5 and tall.legs.right.foot[2] == pose.legs.right.foot[2] + 3.5)

    kit.images.deadChest = nil
    kit.images.dead = red("dead")
    assert(not soldierRig.isFallen(kit, pose) and soldierRig.layers(kit, pose) == nil and soldierRig.bones(kit, pose) == nil)
    local px, py, whole = middle(pose)
    assert(whole > 1200 and math.abs(px) < 1 and math.abs(py) < 1, "one picture, in the middle of the frame")
end

-- A part's own numbers: its sums use them, its box grows with them, and the next piece knows nothing of them.
local function checkNumbers()
    local V = soldierSvg
    local own, names = V.numbers("skirt:30 min:4 size:-1.5")
    assert(own.skirt == 30 and own.size == -1.5 and own.min == nil and table.concat(names, " ") == "skirt size", "read, and min stays the engine's")
    local tree = V.piece('<path d="M0 0H1V1Z" data-d="M0 0H{max(skirt, 2)}V1Z"/>')
    V.live(nil, own)
    local _, _, wide = V.bounds(tree)
    assert(wide > 30 and wide < 32, "its box is as wide as it is drawn: " .. wide)
    -- a forearm seen end on: what is drawn at y = cut lies at his elbow
    local function half(marked)
        local text = '<path fill="#ffffff" d="M-5 -5H5V25H-5Z"/>' .. (marked and '<g data-transform="translate(0 {cut})"><path fill="#ff0000" d="M-5 -1H5V1H-5Z"/></g>' or "")
        return { live = V.piece(text), ax = 0, ay = 0, by = 20 }
    end
    for _, long in ipairs({ 20, 9 }) do
        local canvas = love.graphics.newCanvas(80, 80)
        love.graphics.setCanvas(canvas)
        love.graphics.push()
        love.graphics.origin()
        soldierLive.limb({ from = { 40, 10 }, joint = { 40, 30 }, to = { 40, 30 + long }, upper = half(), lower = half(true), upperWidth = { 1, 1 }, lowerWidth = { 1, 1 }, side = "left" })
        love.graphics.pop()
        love.graphics.setCanvas()
        local sum, n = 0, 0
        canvas:newImageData():mapPixel(function(_, y, r, g, b, a) if r > 0.8 and g < 0.6 and a > 0.5 then sum, n = sum + y + 0.5, n + 1 end return r, g, b, a end)
        assert(n > 5 and math.abs(sum / n - 30) < 1.2, ("a forearm %d long: its elbow is drawn at %.1f instead of 30"):format(long, sum / math.max(1, n)))
    end

    -- and where the halves go over into each other nothing of what lies under the topmost shape shows
    local function layered() return { live = V.piece('<path fill="#ffffff" d="M-5 -5H5V25H-5Z"/><path fill="#0000ff" d="M-9 -9H9V29H-9Z" opacity=".9"/>'), ax = 0, ay = 0, by = 20 } end
    local canvas = love.graphics.newCanvas(80, 80)
    love.graphics.setCanvas(canvas)
    love.graphics.push()
    love.graphics.origin()
    soldierLive.limb({ from = { 40, 10 }, joint = { 40, 30 }, to = { 40, 50 }, upper = layered(), lower = layered(), upperWidth = { 1, 1 }, lowerWidth = { 1, 1 }, side = "left" })
    love.graphics.pop()
    love.graphics.setCanvas()
    local pixels = canvas:newImageData()
    for y = 24, 36 do
        local r = pixels:getPixel(40, y)
        assert(r < 0.12, ("%.2f of the white under his sleeve shows at %d, by the elbow"):format(r, y))
    end

    V.live()
    assert(select(2, V.fill("{skirt}")) and not select(2, V.fill("{min(1, 2)}")), "and it is gone afterwards")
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
    if case == "sets" then return checkSets(), print("PASS sets") end
    if case == "drawn" then return checkDrawn(), checkLimbSeen(), checkNumbers(), checkViews(), checkHands(), checkFallen(), print("PASS drawn") end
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
    -- twice the pixels, the same size in the game
    local fine = soldierKits.copy(soldierKits.axis)
    fine.detail = 2
    local big = soldierRig.bake(fine, soldierPoses.get("idle", "axis"))
    assert(big:getWidth() == img:getWidth() and big:getPixelWidth() == 2 * img:getPixelWidth(), "detail 2 is not twice as fine")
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
