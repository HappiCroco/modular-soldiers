-- Painted pieces in the game's poses, next to the game's own sprite: for checking how the rig
-- fits a painted parts sheet (limbs stretched or shortened, hands turned) pose by pose.
--   lovec tools/paintedCompare strip <engine.lua> <template dir> <out.png> <label> [zoom] [pose,pose,...] [kit]
--   lovec tools/paintedCompare join <top.png> <bottom.png> <out.png>
--   lovec tools/paintedCompare strip <engine.lua> templates/axis out.png "cover test" 6 pinCover axis
-- Add "left crop" or "right crop" to a strip label for joint-centred hand details.
-- strip: use HEAD for the engine and/or directory to read the committed version.
-- Include "marks" in the label for test marks, "upper only" or "fore only" to omit a half.
-- The kit (default axis) is reskinned with the template's parts.png plus optional marks on the
-- limbs (a dark red 3 px cuff at each far joint; on the upper arms a white patch a third of the
-- way down and a thin black band at the shoulder), so stretching shows. Row 1: the game's sprite
-- (from MNB_VANILLA_DIR or ../../../game-versions/current from the repo); row 2: the painted frame.
-- <engine.lua>: an engine file (engine/msEngine.lua, or a unit mod's qm/msEngine.lua for an older one).
-- join: one strip above the other (before / after).
function love.errorhandler(msg) io.write("ERROR " .. tostring(msg) .. "\n" .. debug.traceback("", 2) .. "\n"); io.flush(); os.exit(1) end

local HERE = (love.filesystem.getSource():gsub("\\", "/"):gsub("/+$", ""))
local VANILLA = os.getenv("MNB_VANILLA_DIR") or (HERE .. "/../../../../../game-versions/current")
local POSES = { "idle", "aim", "unjam1", "unjam2", "reload2", "reload3", "reload8", "mortar4" }
local Z = 3 -- zoom of the engine frames (they are twice the game's size)
local KIT = "axis"

local function read(path)
    if path:match("^HEAD/") then
        local file = path:sub(6)
        if not (file:match("^script_%w+%.lua$") or file:match("^templates/%w+/parts%.%w+$")) then return nil end
        local pipe = assert(io.popen("git show HEAD:" .. file, "rb"))
        local data = pipe:read("*a")
        pipe:close()
        return data
    end
    local f = io.open(path, "rb"); if not f then return nil end
    local s = f:read("*a"); f:close(); return s
end
local function image(path)
    local s = read(path)
    return s and love.graphics.newImage(love.image.newImageData(love.filesystem.newFileData(s, "x.png"))) or nil
end
local function save(canvas, out)
    local s = canvas:newImageData():encode("png"):getString()
    local o = assert(io.open(out, "wb")); o:write(s); o:close()
    print("wrote " .. out)
end

-- the sheet with test marks painted into the limb boxes
local function markedSheet(dir)
    local layout = assert(load(read(dir .. "/parts.lua"), "=parts", "t", {}))()
    local sheet = love.image.newImageData(love.filesystem.newFileData(read(dir .. "/parts.png"), "p.png"))
    local function paint(x0, y0, x1, y1, r, g, b, onlyOpaque)
        for y = math.max(0, math.floor(y0)), math.min(sheet:getHeight() - 1, math.floor(y1)) do
            for x = math.max(0, math.floor(x0)), math.min(sheet:getWidth() - 1, math.floor(x1)) do
                local _, _, _, a = sheet:getPixel(x, y)
                if a > 0.5 or not onlyOpaque then sheet:setPixel(x, y, r, g, b, math.max(a, 1)) end
            end
        end
    end
    for name, box in pairs(layout.pieces) do
        if name:find("rmLeft") or name:find("rmRight") then
            local x, y, w = box[1], box[2], box[3]
            local ax, ay, by = box[5], box[6], box[8]
            local natural = by - ay
            paint(x, y + by - 3, x + w - 1, y + by, 0.55, 0.08, 0.08, true)
            if name:find("upperArm") then
                local py = y + ay + natural * 0.35
                paint(x + ax - 2, py - 2, x + ax + 2, py + 2, 1, 1, 1, true)
                paint(x, y + ay + 1, x + w - 1, y + ay + 2, 0.05, 0.05, 0.05, true)
            end
        end
    end
    return sheet
end

local function strip(engine, dir, out, label)
    player = { gameType = 1, deployedTroops = {} }
    function love.update() end
    function drawState0() end
    if dir == "HEAD" then dir = "HEAD/templates/" .. KIT end
    local marks = label:find("marks")
    local sheetData = marks and markedSheet(dir):encode("png"):getString() or read(dir .. "/parts.png")
    modLibrary = { readModFile = function(_, rel)
        if rel:match("parts%.png$") then return love.filesystem.newFileData(sheetData, "parts.png") end
        local s = read(dir .. "/" .. rel:gsub("^parts/", ""))
        return s and love.filesystem.newFileData(s, rel:match("[^/]+$")) or nil
    end }
    if engine == "HEAD" then
        for _, n in ipairs({ "rig", "hands", "props", "dead", "kits", "poseEdits", "poses", "frame", "variants", "paint" }) do
            package.preload["includes/mods/modularSoldiers/" .. n] = assert(loadstring(read("HEAD/script_" .. n .. ".lua")))
        end
        package.preload["msEngine/compare"] = assert(loadstring(read("HEAD/script_engine.lua")))
    else
        package.preload["msEngine/compare"] = assert(loadfile(engine))
    end
    require("msEngine/compare")
    local ms = modularSoldiers
    assert(ms.reskin(KIT, "compare", "parts") > 0)
    local kit = ms.painted.reskins[KIT].kit
    if label:find("cover test") then
        local lg = love.graphics
        local pose = assert(soldierPoses.get("pinCover", KIT))
        local torso = kit.images.torsoCrouch
        local normal = soldierRig.bake(kit, pose)
        local game = image(VANILLA .. "/sprites/" .. KIT .. "_pinCover.png")
        local cut
        if torso then
            -- Simulate an artist leaving a clear strip down the back.
            local layout = assert(load(read(dir .. "/parts.lua"), "=parts", "t", {}))()
            local box = layout.pieces.torsoCrouch
            local sheet = love.image.newImageData(love.filesystem.newFileData(sheetData, "sheet.png"))
            local pixels = love.image.newImageData(box[3], box[4])
            pixels:paste(sheet, 0, 0, box[1], box[2], box[3], box[4])
            for y = 0, torso.ay - 18 do
                for x = torso.ax - 5, torso.ax + 5 do pixels:setPixel(x, y, 0, 0, 0, 0) end
            end
            local original = torso.image
            torso.image = lg.newImage(pixels)
            cut = soldierRig.bake(kit, pose)
            torso.image = original
        end
        local canvas = lg.newCanvas(4 * 54 * Z, 60 * Z)
        lg.setCanvas(canvas)
        lg.clear(0.33, 0.36, 0.27, 1)
        lg.setColor(1, 1, 1)
        lg.print(label, 8, 4)
        local function panel(i, title, img)
            local cx = (i - 0.5) * 54 * Z
            lg.printf(title, cx - 140, 26, 280, "center")
            if img then lg.draw(img, cx, 32 * Z, 0, Z / 2, Z / 2, img:getWidth()/2, img:getHeight()/2) end
        end
        panel(1, "Game", game)
        panel(2, torso and "Sheet  /  torsoCrouch" or "No crouch box", torso and torso.image)
        panel(3, "Painted in cover", normal)
        panel(4, "Test  /  transparent strip", cut)
        lg.setCanvas()
        save(canvas, out)
        return
    end
    if label:find("upper only") then kit.images.forearmLeft, kit.images.forearmRight = nil, nil end
    if label:find("fore only") then kit.images.upperArmLeft, kit.images.upperArmRight = nil, nil end
    for _, state in ipairs(label:find("all poses") and soldierPoses.ORDER or POSES) do
        local pose = soldierPoses.get(state, KIT)
        if pose then assert(soldierRig.bake(kit, pose), state) end
    end
    local lg = love.graphics
    local side = label:match("(%a+) crop")
    local CELL = (side and 14 or 54) * Z
    local ROWH = (side and 14 or 72) * Z
    local canvas = lg.newCanvas(110 + CELL * #POSES, 2 * ROWH + 60)
    lg.setCanvas(canvas)
    lg.clear(0.33, 0.36, 0.27, 1)
    lg.setColor(1, 1, 1, 1)
    lg.print(label, 8, 6)
    lg.print("the game", 8, 30 + ROWH / 2)
    lg.print(marks and "painted\n(test marks)" or "painted", 8, 30 + ROWH * 1.5)
    for i, state in ipairs(POSES) do
        local cx = 110 + (i - 1) * CELL + CELL / 2
        lg.setColor(1, 1, 1, 1)
        lg.print(state, cx - 20, 24)
        local sprite = state == "jagerMove" and state or KIT .. "_" .. state
        if state == "pistol" and (KIT == "fj" or KIT == "vg") then sprite = KIT .. "_pistolAim" end
        local game = image(VANILLA .. "/sprites/" .. sprite .. ".png")
        local turn = KIT == "officer" and (state == "pistol" or state == "point" or state:match("^rally") or state:match("^handtohand"))
        if turn and not side then lg.print("reference rotated 180", cx - 65, 43) end
        local x, y = 0, 0
        if side then
            local pose = assert(soldierPoses.get(state, KIT), state)
            local arm = assert((pose.flipY or pose)[side], side)
            x = arm.hand[1] * (pose.scale or 1)
            y = arm.hand[2] * (pose.scale or 1) * (pose.flipY and -1 or 1)
        end
        local function draw(img, row, angle)
            if side then lg.setScissor(cx - CELL / 2 + 1, 40 + row * ROWH, CELL - 2, ROWH - 1) end
            lg.draw(img, cx - x * Z / 2, 40 + ROWH * (row + 0.5) - y * Z / 2,
                angle, Z / 2, Z / 2, img:getWidth() / 2, img:getHeight() / 2)
            lg.setScissor()
        end
        if game then draw(game, 0, turn and math.pi or 0) end
        local frame = ms.frame({ tag = KIT, faction = "axis", state = state, health = 100 })
        if not game then lg.print("no game sprite", cx - 42, ROWH / 2) end
        if not frame then lg.print("game fallback", cx - 42, ROWH * 1.5) end
        if frame then draw(frame, 1, 0) end
    end
    lg.setCanvas()
    save(canvas, out)
end

local function join(a, b, out, compare)
    local A, B = image(a), image(b)
    local lg = love.graphics
    local skip = compare and (B:getHeight() - 60) / 2 + 40 or 0
    local canvas = lg.newCanvas(math.max(A:getWidth(), B:getWidth()), A:getHeight() + B:getHeight() - skip)
    lg.setCanvas(canvas)
    lg.clear(0, 0, 0, 1)
    lg.setColor(1, 1, 1, 1)
    if compare then
        assert(A:getWidth() == B:getWidth() and A:getHeight() == B:getHeight())
        lg.draw(B, 0, 0)
        lg.setScissor(0, skip, A:getWidth(), A:getHeight() - skip)
        lg.draw(A, 0, 0)
        lg.setScissor(0, A:getHeight(), B:getWidth(), B:getHeight() - skip)
        lg.draw(B, 0, A:getHeight() - skip)
        lg.setScissor()
        lg.setColor(0.33, 0.36, 0.27, 1)
        lg.rectangle("fill", 0, skip, 105, canvas:getHeight() - skip)
        lg.setColor(1, 1, 1, 1)
        lg.print("before", 8, (skip + A:getHeight()) / 2)
        lg.print("after", 8, (A:getHeight() + canvas:getHeight()) / 2)
    else
        lg.draw(A, 0, 0)
        lg.draw(B, 0, A:getHeight())
    end
    lg.setCanvas()
    save(canvas, out)
end

function love.load(args)
    if args[6] then Z = tonumber(args[6]) end
    if args[7] then POSES = {} for s in args[7]:gmatch("[^,]+") do POSES[#POSES + 1] = s end end
    if args[8] then KIT = args[8] end
    if args[1] == "strip" then strip(args[2], args[3], args[4], args[5]) else join(args[2], args[3], args[4], args[1] == "compare") end
    love.event.quit(0)
end
