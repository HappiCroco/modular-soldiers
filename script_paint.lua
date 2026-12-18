-- =========================================================
-- MODULAR SOLDIERS: PAINTED PIECES
-- A unit's body parts painted by hand on a parts sheet: the head, the torso
-- (upright, hunched, lying flat), the upper arms and forearms, basic and optional
-- hands, thighs, shins, boots, and the body on the ground. The rig
-- (script_rig.lua) puts the pictures together in every pose the unit has, so
-- a handful of small pictures make the whole unit. Any piece left unpainted is
-- drawn by the rig as usual.
--
--   modularSoldiers.paint(kitName, modId, folder)
--       paints a kit (your own unit's, made with soldierKits.copy)
--   modularSoldiers.newUnit{ name, base, tag, displayName, mod, folder }
--       a whole new unit in one call: copies kit `base`, paints it, borrows
--       base's poses, and registers it as a variant over the game's `tag`
--   modularSoldiers.reskin(tag, modId, folder)
--       a new look for one of the game's own units: soldiers with that sprite
--       tag are drawn by the rig with your pieces, in every state the rig has
--
-- The folder (inside the mod's own folder) holds parts.png and parts.lua, a
-- sheet made from a template (templates/<kit>/, tools/soldierViewer
-- --template); single pieces can also be given as <piece>.png at their box's
-- size, and win over the sheet. A box left fully transparent is unpainted.
-- docs/painting-units.md is the guide.
-- =========================================================
local M = modularSoldiers
local P = { reskins = {}, frames = {} }
M.painted = P

local PIECES = { "head", "torso", "torsoCrouch", "torsoProne", "upperArmLeft", "upperArmRight",
    "forearmLeft", "forearmRight", "handFist", "handOpen", "handGrip", "thighLeft", "thighRight",
    "shinLeft", "shinRight", "bootDown", "bootSide", "dead" }
for _, name in pairs(soldierRig.HAND_DETAIL) do PIECES[#PIECES + 1] = name end
P.PIECES = PIECES

-- A file from Mods/<modId>/<rel> as love FileData, or nil. The engine reads it
-- itself, so a unit mod carrying the engine needs no other mod (happiTweaks'
-- modLibrary.readModFile looks in the same places).
local function readFile(modId, rel)
    local fs = love.filesystem
    local places = {}
    if fs.getSourceBaseDirectory then places[#places + 1] = fs.getSourceBaseDirectory() .. "/Mods/" end
    if fs.getSaveDirectory then places[#places + 1] = fs.getSaveDirectory() .. "/Mods/" end
    places[#places + 1] = "Mods/"
    for _, base in ipairs(places) do
        local f = io.open(base .. modId .. "/" .. rel, "rb")
        if f then
            local bytes = f:read("*a")
            f:close()
            if bytes and #bytes > 0 then return fs.newFileData(bytes, rel:match("[^/\\]+$") or rel) end
        end
    end
    -- the soldier viewer and tests hand in their own reader
    if modLibrary and modLibrary.readModFile then return modLibrary.readModFile(modId, rel, true) end
end

local function blank(pixels)
    local w, h = pixels:getDimensions()
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local _, _, _, a = pixels:getPixel(x, y)
            if a > 0 then return false end
        end
    end
    return true
end

-- parts.lua: return { pieces = { head = { x, y, w, h, ax, ay }, upperArmLeft = { x, y, w, h, ax, ay, bx, by }, ... } }
local function readLayout(modId, rel)
    local fd = readFile(modId, rel)
    if not fd then return nil end
    -- run in an empty environment, text only: load's env argument (LuaJIT has it), not setfenv,
    -- which the QuarterMaster site's scan can't follow and holds a published mod for (2026-12-13)
    local chunk = load(fd:getString(), "=" .. rel, "t", {})
    if not chunk then return nil end
    local ok, layout = pcall(chunk)
    return ok and type(layout) == "table" and type(layout.pieces) == "table" and layout or nil
end

local function makePiece(pixels, box, includesBoot)
    if blank(pixels) then return nil end
    local x, y = math.floor(box[5]), math.floor(box[6])
    local pivot
    if x >= 0 and y >= 0 and x < pixels:getWidth() and y < pixels:getHeight() then
        pivot = { pixels:getPixel(x, y) }
    end
    return { image = love.graphics.newImage(pixels), pivot = pivot, ax = box[5], ay = box[6], bx = box[7], by = box[8],
        includesBoot = includesBoot, angle = box.angle, mirrored = box.mirrored, state = box.state,
        completeCrouch = box.completeCrouch == true }
end

-- Every painted piece in a folder, by name.
function P.load(modId, folder)
    folder = folder:gsub("[/\\]+$", "")
    local layout = readLayout(modId, folder .. "/parts.lua")
    if not layout then
        print("[modularSoldiers] " .. modId .. ": no " .. folder .. "/parts.lua (copy it from the template)")
        return {}, 0
    end
    local pieces, count = {}, 0
    local separateBoots = layout.separateBoots or layout.pieces.bootDown or layout.pieces.bootSide
    local sheetFile = readFile(modId, folder .. "/parts.png")
    local sheet = sheetFile and select(2, pcall(love.image.newImageData, sheetFile))
    if sheetFile and type(sheet) ~= "userdata" then
        print("[modularSoldiers] " .. modId .. ": could not read " .. folder .. "/parts.png")
        sheet = nil
    end
    for _, name in ipairs(PIECES) do
        local box = layout.pieces[name]
        if box then
            local x, y, w, h = box[1], box[2], box[3], box[4]
            local single = readFile(modId, folder .. "/" .. name .. ".png")
            local pixels
            if single then
                local ok, data = pcall(love.image.newImageData, single)
                if ok then pixels = data end
            elseif sheet and x + w <= sheet:getWidth() and y + h <= sheet:getHeight() then
                pixels = love.image.newImageData(w, h)
                pixels:paste(sheet, 0, 0, x, y, w, h)
            end
            local includesBoot = not separateBoots and (name == "shinLeft" or name == "shinRight")
            pieces[name] = pixels and makePiece(pixels, box, includesBoot) or nil
            if pieces[name] then count = count + 1 end
        end
    end
    return pieces, count
end

-- Paints a kit: its pieces from the folder join any it already has.
function M.paint(kitName, modId, folder)
    local kit = soldierKits and soldierKits[kitName]
    if not kit then
        print("[modularSoldiers] paint: no kit " .. tostring(kitName))
        return 0
    end
    local pieces, count = P.load(modId, folder)
    kit.images = kit.images or {}
    for name, p in pairs(pieces) do kit.images[name] = p end
    P.frames[kitName] = nil
    print("[modularSoldiers] " .. kitName .. ": " .. count .. " painted pieces from " .. modId .. "/" .. folder)
    return count
end

-- A whole new unit: { name, base, tag, displayName, mod, folder }.
-- base: the kit it starts from and borrows poses from ("axis", "allied"...);
-- tag: the game unit underneath (its AI, and the game's frames for any state
-- the rig has no pose for; default: base).
function M.newUnit(u)
    local base = soldierKits and soldierKits[u.base]
    if not (base and u.name) then
        print("[modularSoldiers] newUnit: no kit " .. tostring(u.base))
        return nil
    end
    local kit = soldierKits.copy(base)
    kit.name = u.name
    kit.images = nil
    soldierKits[u.name] = kit
    if soldierPoses and soldierPoses.addKit then soldierPoses.addKit(u.name, u.base, true) end
    M.addVariant(u.name, u.tag or u.base, u.displayName or u.name)
    if u.mod then M.paint(u.name, u.mod, u.folder or "parts") end
    return kit
end

-- Prefixes the game draws from another unit's pictures (grunt_* are sarge_*).
local KIT_OF = { grunt = "sarge" }

-- A new look for one of the game's units, by its sprite tag.
function M.reskin(tag, modId, folder)
    local kitName = KIT_OF[tag] or tag
    local base = soldierKits and soldierKits[kitName]
    if not base then
        print("[modularSoldiers] reskin: no kit for tag " .. tostring(tag))
        return 0
    end
    local kit = soldierKits.copy(base) -- a copy, so units built on this kit keep the plain look
    local pieces, count = P.load(modId, folder)
    kit.images = pieces
    P.reskins[tag] = { kit = kit, poseKit = kitName, frames = {} }
    for alias, of in pairs(KIT_OF) do -- reskinning the sarge reskins the grunts too
        if of == tag and not P.reskins[alias] then P.reskins[alias] = P.reskins[tag] end
    end
    print("[modularSoldiers] " .. tag .. ": reskinned with " .. count .. " painted pieces from " .. modId .. "/" .. folder)
    return count
end

-- The frame for a reskinned unit's state, or nil (not reskinned, or a state
-- the rig has no pose for: the game's own picture is drawn).
function P.reskinFrame(tag, state)
    local r = tag and P.reskins[tag]
    if not (r and state) then return nil end
    if r.frames[state] == nil then
        local pose = soldierPoses.get(state, r.poseKit)
        local ok, image = false, nil
        if pose then ok, image = pcall(soldierRig.bake, r.kit, pose) end
        r.frames[state] = ok and image or false
    end
    return r.frames[state] or nil
end

return P
