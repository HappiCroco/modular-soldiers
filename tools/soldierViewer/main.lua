-- =============================================================================
-- SOLDIER VIEWER (modularSoldiers)
-- Side by side, per pose: the game's soldier | ours | ours over the game's.
-- Both are drawn the way the game does it (drawFiles.lua): shadow, gun under
-- the body (top_ or side_ sprite with the state's adjust), body at half size.
-- The game's sprites are read from <game>/sprites as reference only; nothing
-- is copied into the repo.
--
-- Run:   lovec tools/soldierViewer [--sheet out.png] [--zoom N] [--weapon m1] [--kit allied,axis] [--sharp]
--        (--kit: one kit or several side by side (allied, axis, officer), default
--         allied,axis; each kit
--         shows its own rifle unless --weapon is given)
--                                  [--poses idle,aim,...]  (default: every pose in soldierPoses.ORDER)
-- Keys:  R reload the rig files   Z zoom   G gun on/off   S shadow on/off
--        F smooth (as in game) / sharp pixels (for measuring)
--        scroll: mouse wheel, drag, Up/Down, PageUp/PageDown (Space), Home/End
--        1 US   2 Wehrmacht   3 officer   7 Luftwaffe   8 Volkssturm   9 Feldgendarmerie   0 all
--        J Jäger   K Fallschirmjäger   V Volksgrenadier   B Brandenburg   T Sturmgrenadier preview
--        I Brandenburg Infiltrator preview
--        Y Frenchies   P Allied paratroopers   C German vehicle crew   N Italian Blackshirt   H Stosstrupp preview
--        - / = overlay strength   Esc quit
--        right-click a soldier: pose editor (drag the joints; see editor.lua)
-- --sheet writes the whole grid to a PNG and quits (for checking without looking at a window).
-- --export <dir> writes the selected poses as <kit>_<pose>.png and quits.
-- =============================================================================
--
-- Inside QM Engine plugin.lua runs this file: the table `qm` is there then, and
-- the lists and numbers beside the grid are QM Engine's.
-- =============================================================================
function love.errorhandler(msg)
    print(debug.traceback(tostring(msg), 2))
    os.exit(1)
end
local GAME_DIR = qm and qm.game or os.getenv("MNB_GAME_DIR") or "D:/Games/Steam/steamapps/common/MudandBlood"
local SPRITES = GAME_DIR .. "/sprites/"

-- kit: one kit or several side by side ("allied,axis", the default)
local opts = { zoom = 4, weapon = nil, kit = "allied,axis", sheet = nil }
local KIT_WEAPON = { allied = "m1", axis = "k98", officer = "mp40", commando = "tommy", sarge = "tommy", ss = "stg44",
    luft = "k98", volks = "k98", feld = "k98", jager = "g33", fj = "fg42", vg = "stg44", frie = "k98",
    sturm = "stg44", infiltrator = "k98", french = "mas36", para = "m1Carbine", crew = "mp40", ita = "k98", stoss = "mg42" }
-- kits with no game sprites of their own show the sprites the game uses for them
local KIT_GAME = { commando = "allied", sturm = "vg", infiltrator = "frie", ita = "axis", stoss = "axis" }
-- number keys pick the kit on screen (0 shows them all side by side)
local KIT_KEYS = { ["1"] = "allied", ["2"] = "axis", ["3"] = "officer", ["4"] = "commando", ["5"] = "sarge", ["6"] = "ss",
    ["7"] = "luft", ["8"] = "volks", ["9"] = "feld", j = "jager", k = "fj", v = "vg", b = "frie", t = "sturm",
    i = "infiltrator", y = "french", p = "para", c = "crew", n = "ita", h = "stoss",
    ["0"] = "allied,axis,officer,commando,sarge,ss,luft,volks,feld,jager,fj,vg,frie,sturm,infiltrator,french,para,crew,ita,stoss" }
local function kitList()
    local list = {}
    for k in opts.kit:gmatch("[^,]+") do list[#list + 1] = k end
    return list
end
local showGun, showShadow, overlayAlpha = true, true, 0.55
-- The game draws with LÖVE's default linear filter, so zoomed sprites blur a little.
-- F switches to sharp pixels (nearest) for measuring.
local filter = "linear"
local images = {}
local status = ""
local CELL = 64 -- game pixels per panel; full-size carried weapons need more room

local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

-- the game's sprites: a folder beside the game, or packed in its mnb.exe
local function readSprite(name)
    return readFile(SPRITES .. name .. ".png") or qm and love.filesystem.read("game/sprites/" .. name .. ".png") or nil
end
local function readSpritePixels(name)
    local bytes = readSprite(name)
    if bytes then return love.image.newImageData(love.filesystem.newFileData(bytes, name .. ".png")) end
end
local function gameImage(name)
    if soldierWeaponArt then name = soldierWeaponArt.stockName(name) end
    if images[name] == nil then
        local bytes = readSprite(name)
        images[name] = bytes and love.graphics.newImage(love.filesystem.newFileData(bytes, name .. ".png")) or false
    end
    return images[name] or nil
end

local function weaponImage(name)
    return soldierWeaponArt.get(name, readSpritePixels) or gameImage(name)
end

local function gameBodyName(kit, pose)
    kit = KIT_GAME[kit] or kit
    if kit == "french" or kit == "para" then
        if pose == "proneFire" then return kit .. "_proneAim" end
        if pose == "bazooka1" then return kit .. "_faustFired" end
        if pose == "bazooka2" or pose == "bazooka3" then return kit .. "_faustToss" end
    end
    if (kit == "luft" or kit == "volks" or kit == "feld" or kit == "jager") and pose == "faustToss" then
        return kit .. "_bazooka3"
    end
    if kit == "jager" and pose == "jagerMove" then return "jagerMove" end
    if kit == "crew" then
        if pose == "jagerMove" then return "jagerMove" end
        if pose == "faustToss" then return "crew_bazooka3" end
    end
    if kit == "fj" or kit == "vg" or kit == "frie" then
        if pose == "faustToss" then return kit .. "_bazooka3" end
        if pose == "pistol" then return kit .. "_pistolAim" end
    end
    return kit .. "_" .. pose
end

-- repo root = two folders up from this viewer (the mod's files are at the root)
local V = {} -- what plugin.lua uses of this file
local ROOT = qm and qm.own .. "/" or (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local RIG_FILES = { "script_svg.lua", "script_live.lua", "script_rig.lua", "script_hands.lua", "script_items.lua", "script_props.lua", "script_dead.lua", "script_kits.lua",
    "script_poseEdits.lua", "script_poses.lua", "script_weaponArt.lua" }
-- Unit mods' kits, added on top when their files are found. Paths from the
-- repo root; a unit mod of your own can be added here, or given with
-- --look path/to/script_look.lua (repeatable).
local UNIT_LOOKS = { "../../workspace/axis-units/sturmGrenadiers/script_look.lua",
    "../../workspace/axis-units/italianBlackshirts/script_look.lua", "../../workspace/axis-units/stossTrupp/script_look.lua" }
local extraLooks = {}

local editor = require("editor")

-- the poses on screen or in a requested export
local function shownPoses()
    if not soldierPoses then return {} end
    local list = {}
    if qm then -- one soldier at a time: only the poses he has
        for _, name in ipairs(soldierPoses.ORDER) do if soldierPoses.get(name, opts.kit) then list[#list + 1] = name end end
        return list
    end
    if not opts.poses then return soldierPoses.ORDER end
    for name in opts.poses:gmatch("[^,]+") do list[#list + 1] = name end
    return list
end

local baked = {}
local function previewKit(name)
    local skin = modularSoldiers.painted.reskins[name]
    return skin and skin.kit or soldierKits[name]
end
local bakeShown
local function loadRig()
    soldierRig, soldierKits, soldierPoses, soldierHands, soldierProps = nil, nil, nil, nil, nil
    soldierPoseEdits = nil
    local function run(path, name, optional)
        local src = readFile(path)
        if not src then
            if not optional then status = "missing " .. name end
            return optional
        end
        local chunk, err = loadstring(src, "@" .. name)
        if not chunk then status = err; return false end
        local ok, e = pcall(chunk)
        if not ok then status = e; return false end
        return true
    end
    for _, f in ipairs(RIG_FILES) do
        if V.keep and f == "script_poses.lua" then -- once without the edits, to tell what they change
            local edits = soldierPoseEdits
            soldierPoseEdits = nil
            if not run(ROOT .. f, f) then return end
            V.raw, soldierPoses, soldierPoseEdits = soldierPoses, nil, edits or {}
        end
        if not run(ROOT .. f, f) then return end
    end
    -- Painted pieces (script_paint.lua): a unit file's sheet is read from its
    -- own folder, whatever mod id it names. modularSoldiers here is only what
    -- unit files call; the game's side of it doesn't run in the viewer.
    local lookDir = ROOT
    modularSoldiers = { addVariant = function() end }
    modLibrary = { readModFile = function(_, rel)
        local bytes = readFile(lookDir .. rel)
        return bytes and love.filesystem.newFileData(bytes, rel) or nil
    end }
    for _, f in ipairs({ "script_sets.lua", "script_paint.lua" }) do if not run(ROOT .. f, f) then return end end
    local function runLook(path, name, optional, dir)
        lookDir = dir or path:match("^(.*[/\\])") or ""
        return run(path, name, optional)
    end
    editor.forget()
    if V.looks then V.looks(runLook) end
    for _, f in ipairs(qm and {} or UNIT_LOOKS) do
        if not runLook(ROOT .. f, f, true) then return end
    end
    for _, f in ipairs(extraLooks) do
        if not runLook(f, f) then return end
    end
    bakeShown()
end

-- The frames of the kits on screen. Pose edits that aren't saved yet stay.
function bakeShown()
    baked = {}
    CELL = 64
    for _, kitName in ipairs(kitList()) do
        local kit = previewKit(kitName)
        baked[kitName] = {}
        if not kit then status = "no kit " .. kitName
        else
            for _, name in ipairs(shownPoses()) do
                local pose = soldierPoses.get(name, kitName)
                if pose then -- (some states exist for one side only)
                    if pose.slungWeapon or pose.heldWeapon then CELL = 112 end
                    local ok, c = pcall(soldierRig.bake, kit, pose)
                    if ok then baked[kitName][name] = c else status = c end
                end
            end
        end
    end
    status = status ~= "" and status or ("loaded " .. os.date("%H:%M:%S"))
end

-- Gun placement per state, as in drawFiles.lua (its adjust values, reference only).
-- States not listed get the top-view gun straight (the game's default); NO_GUN
-- states draw none (mortar, and the bazooka ones, whose side gun is scaled to 0).
local d = math.rad
local GUN = {
    idle = { sprite = "top", angle = -1.1, x = 2, y = 0 },
    aim = { sprite = "top", angle = 0, x = 0, y = 0 },
    fire = { sprite = "top", angle = 0, x = 0, y = 0 },
    unjam1 = { sprite = "top", angle = 0.8, x = 0, y = 0 },
    unjam2 = { sprite = "top", angle = 0.8, x = 0, y = 0 },
    attack1 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-15), x = 0, y = -15 },
    attack4 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-15), x = 0, y = -15 },
    attack2 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(45), x = 15, y = -15 },
    attack3 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(45), x = 15, y = -15 },
    parry = { sprite = "side", sx = 0.7, sy = 0.8, angle = 0, x = 10, y = -20 },
    jagerMove = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(285), x = -5, y = -25 },
    fragThrow1 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-65), x = 10, y = -20 },
    fragThrow2 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-65), x = 10, y = -25 },
    fragThrow3 = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-95), x = -5, y = -20 },
    flare1 = { sprite = "top", angle = d(50), x = -20, y = 0 },
    flare2 = { sprite = "top", angle = d(50), x = -18, y = 5 },
    flare3 = { sprite = "top", angle = d(-10), x = -18, y = 15 },
    call = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-65), x = -10, y = -25 },
    observe = { sprite = "side", sx = 0.7, sy = 0.8, angle = d(-65), x = -10, y = -25 },
    analyze = { sprite = "side", sx = 0.6, sy = 0.7, angle = d(-105), x = 0, y = -25 },
    brief = { sprite = "side", sx = 0.6, sy = 0.7, angle = d(-105), x = 0, y = -25 },
    proneAim = { sprite = "top", angle = 0, x = -7.5, y = -30 },
    proneFire = { sprite = "top", angle = 0, x = -7.5, y = -30 },
    pinned = { sprite = "side", sx = -0.6, sy = 0.8, angle = 0, x = 0, y = -30 },
    pinCover = { sprite = "side", sx = 0.6, sy = 0.8, angle = d(260), x = 20, y = -18 },
}
for i = 1, 7 do GUN["reload" .. i] = { sprite = "side", sx = 0.7, sy = -0.9, angle = d(-100), x = 30, y = 10 } end
for i = 8, 10 do GUN["reload" .. i] = { sprite = "side", sx = 0.7, sy = 0.9, angle = d(-70), x = 10, y = -12 } end
local NO_GUN = { mortar1 = true, mortar2 = true, mortar3 = true, mortar4 = true, bazooka = true, bazookaFired = true, dead = true, pistol = true,
    bazooka1 = true, bazooka2 = true, bazooka3 = true }
local DEFAULT_GUN = { sprite = "top", angle = 0, x = 0, y = 0 }
-- Vanilla bug: drawFiles only places the gun for flare1-3, so in flare4-7 it is
-- drawn straight through the soldier. flare5-7 are the same body frames as 3, 2, 1
-- (putting the flare away) and flare4 holds the gun like flare3, so ours ("ours"
-- column, and later in game) uses those frames' placement. The game column keeps
-- the vanilla look.
local GUN_FIX = { flare4 = GUN.flare3, flare5 = GUN.flare3, flare6 = GUN.flare2, flare7 = GUN.flare1 }

-- A slung weapon lies over the cloak in body space. The pose position is in
-- sprite pixels, so convert it to the game's half-size body scale here.
local function drawSlungWeapon(weapon, pose)
    local img = weaponImage("side_" .. weapon)
    if not img then return end
    local anchor, head = pose.slungWeapon, pose.helmet
    local angle = d(pose.body and pose.body.angle or 0)
    local cos, sin = math.cos(angle), math.sin(angle)
    local x = head[1] + anchor[1] * cos - anchor[2] * sin
    local y = head[2] + anchor[1] * sin + anchor[2] * cos
    local w, h = img:getDimensions()
    img:setFilter(filter, filter)
    love.graphics.draw(img, x * 0.5, y * 0.5, angle, GUN.attack1.sx, GUN.attack1.sy, w / 2, h / 2)
end

-- Match the carried primary's grip to the off hand, as in the game.
local function drawHeldWeapon(weapon, pose)
    local held = pose.heldWeapon
    local hand = pose[held.hand] and pose[held.hand].hand
    local img = weaponImage("side_" .. weapon)
    if not (img and hand) then return end
    img:setFilter(filter, filter)
    local ox, oy = soldierPoses.heldWeaponOrigin(weapon, img:getDimensions())
    love.graphics.draw(img, hand[1] * 0.5, hand[2] * 0.5,
        d(held.angle or 0), GUN.attack1.sx, GUN.attack1.sy, ox, oy)
end

-- One soldier at (0,0) in game screen pixels, like the game's draw order.
-- at: where his weapon is, in place of where the state has it (motion.lua).
local function drawSoldier(body, state, weapon, pose, at)
    if not body then return end
    body:setFilter(filter, filter)
    local bw, bh = body:getDimensions()
    if showShadow then
        love.graphics.setColor(0, 0, 0, 100 / 255)
        love.graphics.draw(body, 2, 2, 0, 0.5, 0.5, bw / 2, bh / 2)
    end
    love.graphics.setColor(1, 1, 1, 1)
    local g = at or (pose and GUN_FIX[state]) or GUN[state] or (not NO_GUN[state] and DEFAULT_GUN) or nil
    local slung = pose and pose.slungWeapon
    local held = pose and pose.heldWeapon
    if showGun and held then drawHeldWeapon(weapon, pose) end
    if showGun and g and not (slung or held or pose and pose.gun and pose.gun.hide) then
        local name = g.sprite .. "_" .. weapon
        local img = pose and weaponImage(name) or gameImage(name)
        if img then
            img:setFilter(filter, filter)
            local w, h = img:getDimensions()
            local angle, sx, sy, ox, oy = g.angle, g.sx or 1, g.sy or 1, w / 2 + g.x, h / 2 + g.y
            if pose and pose.gun then angle, ox, oy = modularSoldiers.sets.place(pose.gun, angle, ox, oy, sx, sy) end
            love.graphics.draw(img, 0, 0, angle, sx, sy, ox, oy)
        end
    end
    love.graphics.draw(body, 0, 0, 0, 0.5, 0.5, bw / 2, bh / 2)
    if showGun and slung then drawSlungWeapon(weapon, pose) end
end

-- Scrolling (window only; --sheet always draws everything): mouse wheel,
-- Up/Down, PageUp/PageDown, Home/End, or drag with the left mouse button.
local scrollX, scrollY = 0, 0
local function maxScroll()
    local content = 20 + #shownPoses() * CELL * opts.zoom + 20
    return math.max(0, content - love.graphics.getHeight())
end
local function scrollBy(dy)
    scrollY = math.min(math.max(scrollY + dy, 0), maxScroll())
end

local function drawGrid(scroll, across)
    local z = opts.zoom
    love.graphics.clear(0.36, 0.38, 0.30, 1) -- grassy ground, like a map
    love.graphics.push()
    love.graphics.translate(-(across or 0), -(scroll or 0))
    local kits = kitList()
    for row, name in ipairs(shownPoses()) do
        local y0 = 20 + (row - 1) * CELL * z
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print(name, 4, y0 + CELL * z / 2 - 6)
        for k, kitName in ipairs(kits) do
            local gameBody = gameImage(gameBodyName(kitName, name))
            local ours = baked[kitName] and baked[kitName][name]
            local pose = ours and soldierPoses.get(name, kitName)
            local weapon = opts.weapon or KIT_WEAPON[kitName] or "m1"
            for c = 1, 3 do
                local x0 = 90 + ((k - 1) * 3 + c - 1) * CELL * z
                love.graphics.setColor(0, 0, 0, c == 1 and k > 1 and 0.7 or 0.25)
                love.graphics.rectangle("line", x0, y0, CELL * z, CELL * z)
                love.graphics.push()
                love.graphics.translate(x0 + CELL * z / 2, y0 + CELL * z / 2)
                love.graphics.scale(z, z)
                if c == 1 then
                    drawSoldier(gameBody, name, weapon)
                elseif c == 2 then
                    drawSoldier(ours, name, weapon, pose)
                else
                    drawSoldier(gameBody, name, weapon)
                    if ours then
                        ours:setFilter(filter, filter)
                        local bw, bh = ours:getDimensions()
                        love.graphics.setColor(1, 1, 1, overlayAlpha)
                        love.graphics.draw(ours, 0, 0, 0, 0.5, 0.5, bw / 2, bh / 2)
                    end
                end
                love.graphics.pop()
                if c == 2 and pose and not pose.dead and z >= 3 then
                    local body = pose.flipY or pose
                    local function label(side)
                        local arm = body[side]
                        local images = previewKit(kitName).images
                        return soldierRig.handPiece(arm, images) or "rig"
                    end
                    love.graphics.setColor(1, 1, 1, 1)
                    love.graphics.printf("R " .. label("right") .. "   L " .. label("left"),
                        x0, y0 + 2, CELL * z, "center")
                end
            end
        end
    end
    love.graphics.pop()
    -- column headers stay at the top while scrolling
    love.graphics.push()
    love.graphics.translate(-(across or 0), 0)
    love.graphics.setColor(0.36, 0.38, 0.30, 0.9)
    love.graphics.rectangle("fill", 0, 0, 90 + 3 * #kits * CELL * z + 10, 18)
    local headers = { "game", "ours", "overlay" }
    for k, kitName in ipairs(kits) do
        for c = 1, 3 do
            love.graphics.setColor(1, 1, 1, 1)
            local label = c == 1 and KIT_GAME[kitName] and KIT_GAME[kitName] .. " reference" or (V.label and V.label(kitName) or kitName) .. " " .. headers[c]
            love.graphics.print(label, 90 + ((k - 1) * 3 + c - 1) * CELL * z + 4, 4)
        end
    end
    love.graphics.pop()
    love.graphics.setColor(1, 1, 1, 1)
    if qm then return end
    local target = love.graphics.getCanvas()
    love.graphics.print(status, 4, (target and target:getHeight() or love.graphics.getHeight()) - 16)
end

function love.load(args)
    local i = 1
    while i <= #args do
        local a = args[i]
        if a == "--sheet" then opts.sheet = args[i + 1]; i = i + 1
        elseif a == "--zoom" then opts.zoom = tonumber(args[i + 1]); i = i + 1
        elseif a == "--weapon" then opts.weapon = args[i + 1]; i = i + 1
        elseif a == "--kit" then opts.kit = args[i + 1]; i = i + 1
        elseif a == "--export" then opts.export = args[i + 1]; i = i + 1
        elseif a == "--sharp" then filter = "nearest"
        elseif a == "--poses" then opts.poses = args[i + 1]; i = i + 1
        elseif a == "--look" then extraLooks[#extraLooks + 1] = args[i + 1]; i = i + 1
        elseif a == "--template" then opts.template = args[i + 1]; i = i + 1
        elseif a == "--detail" then opts.detail = tonumber(args[i + 1]); i = i + 1
        elseif a == "--examples" then opts.examples = true
        end
        i = i + 1
    end
    if opts.template then
        -- the rig only (no baked grid); "all" = every kit plus the mannequin
        local kits = opts.kit
        opts.kit, opts.poses = "allied", "idle"
        loadRig()
        if kits == "all" then
            local list = {}
            for name in pairs(soldierKits) do
                if type(soldierKits[name]) == "table" and soldierKits[name].colors then list[#list + 1] = name end
            end
            table.sort(list)
            list[#list + 1] = "mannequin"
            kits = table.concat(list, ",")
        end
        local template = require("template")
        for name in kits:gmatch("[^,]+") do
            local ok, msg = template.write(opts.template, name, opts.examples, opts.detail)
            assert(ok, msg)
            print((ok and "template " or "FAILED ") .. name .. ": " .. msg)
        end
        love.event.quit()
        return
    end
    loadRig()
    -- --export <dir>: write each selected pose at its native size and quit
    if opts.export then
        for kitName, list in pairs(baked) do
            for name in pairs(list) do
                local f = assert(io.open(opts.export .. "/" .. kitName .. "_" .. name .. ".png", "wb"))
                f:write(soldierRig.bakePixels(previewKit(kitName), soldierPoses.get(name, kitName)):encode("png"):getString())
                f:close()
            end
        end
        print("exported to " .. opts.export .. "  (" .. status .. ")")
        love.event.quit()
        return
    end
    local rows = math.max(1, #shownPoses())
    local function size() return 90 + 3 * #kitList() * CELL * opts.zoom + 10, 40 + rows * CELL * opts.zoom end
    if opts.sheet then -- a picture has a largest size
        while math.max(size()) > love.graphics.getSystemLimits().texturesize do opts.zoom = opts.zoom - 0.5 end
    end
    local w, h = size()
    if opts.sheet then
        local canvas = love.graphics.newCanvas(w, h)
        love.graphics.setCanvas(canvas)
        drawGrid()
        love.graphics.setCanvas()
        local f = assert(io.open(opts.sheet, "wb"))
        f:write(canvas:newImageData():encode("png"):getString())
        f:close()
        print("sheet: " .. opts.sheet .. "  (" .. status .. ")")
        love.event.quit()
        return
    end
    love.window.setMode(math.min(w, 1600), math.min(h, 1000), { resizable = true })
    love.window.setTitle("Soldier viewer - " .. opts.kit)
end

function love.draw()
    if editor.open then return editor.draw() end
    scrollBy(0) -- keep it in range after a zoom change or window resize
    drawGrid(scrollY, scrollX)
    if editor.message ~= "" and not qm then
        love.graphics.setColor(1, 0.9, 0.4, 1)
        love.graphics.print(editor.message, 300, love.graphics.getHeight() - 16)
    end
end

function love.wheelmoved(_, dy)
    if editor.open then return editor.wheelmoved(dy) end
    scrollBy(-dy * CELL * opts.zoom / 2)
end

-- right-click a soldier: open its pose in the editor (that row's pose, that column's kit)
local function openEditorAt(x, y)
    local z = opts.zoom
    local row = math.floor((y + scrollY - 20) / (CELL * z)) + 1
    local col = math.floor((x + scrollX - 90) / (CELL * z))
    local name = shownPoses()[row]
    local kitName = kitList()[math.floor(col / 3) + 1]
    if not (name and kitName and col >= 0) then return end
    V.edit(kitName, name)
end
function V.edit(kitName, name)
    return editor.start({ baked = baked, gameImage = gameImage, gameBody = gameBodyName, root = ROOT, kits = kitList() }, kitName, name)
end

local dragging = false
function love.mousepressed(x, y, button)
    if editor.open then return editor.mousepressed(x, y, button) end
    if button == 1 then dragging = true elseif button == 2 then openEditorAt(x, y) end
end
function love.mousereleased(x, y, button)
    if editor.open then return editor.mousereleased(x, y, button) end
    if button == 1 then dragging = false end
end
function love.mousemoved(x, y, dx, dy)
    if editor.open then return editor.mousemoved(x, y) end
    if dragging then
        scrollBy(-dy)
        local wide = 100 + 3 * #kitList() * CELL * opts.zoom
        scrollX = math.max(0, math.min(scrollX - dx, wide - love.graphics.getWidth()))
    end
end

function love.keypressed(key)
    if editor.open then return editor.keypressed(key) end
    local page = love.graphics.getHeight() - 40
    if key == "escape" then love.event.quit()
    elseif key == "down" then scrollBy(CELL * opts.zoom / 2)
    elseif key == "up" then scrollBy(-CELL * opts.zoom / 2)
    elseif key == "pagedown" or key == "space" then scrollBy(page)
    elseif key == "pageup" then scrollBy(-page)
    elseif key == "home" then scrollY = 0
    elseif key == "end" then scrollY = maxScroll()
    elseif key == "r" then status = ""; loadRig()
    elseif key == "z" then opts.zoom = (opts.zoom % 6) + 1
    elseif key == "g" then showGun = not showGun
    elseif key == "s" then showShadow = not showShadow
    elseif key == "f" then filter = filter == "linear" and "nearest" or "linear"
    elseif KIT_KEYS[key] then
        opts.kit = KIT_KEYS[key]
        status = ""
        bakeShown()
        love.window.setTitle("Soldier viewer - " .. opts.kit)
    elseif key == "-" then overlayAlpha = math.max(0.1, overlayAlpha - 0.1)
    elseif key == "=" then overlayAlpha = math.min(1, overlayAlpha + 0.1)
    end
end

-- ------------------------------------------------------------------ for plugin.lua
V.opts, V.previewKit, V.soldier, V.gameImage, V.gameBody = opts, previewKit, drawSoldier, gameImage, gameBodyName
V.KIT_WEAPON, V.KIT_GAME, V.weaponImage = KIT_WEAPON, KIT_GAME, weaponImage
function V.gun(state) return GUN_FIX[state] or GUN[state] or not NO_GUN[state] and DEFAULT_GUN or nil end -- where the game has his weapon
function V.root(path) if path then ROOT = path end return ROOT end
function V.load() status, opts.kit = "", "" loadRig() return status end
function V.view() return { gun = showGun, shadow = showShadow, smooth = filter == "linear" } end
function V.set(name, value)
    if name == "gun" then showGun = value
    elseif name == "shadow" then showShadow = value
    elseif name == "smooth" then filter = value and "linear" or "nearest" end
end
return V
