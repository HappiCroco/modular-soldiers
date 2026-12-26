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
-- A sheet painted at twice the size says `detail = 2` in parts.lua and keeps the
-- numbers of its boxes; the frames are then baked at 200x200 instead of 100x100.
-- poses.lua and frames/ in the same folder are his own poses, finished pictures
-- and sets of frames (script_sets.lua).
-- docs/painting-units.md is the guide.
-- =========================================================
local M = modularSoldiers
local P = { reskins = {}, frames = {} }
M.painted = P

local PIECES = { "head", "torso", "torsoCrouch", "torsoProne", "upperArmLeft", "upperArmRight",
    "forearmLeft", "forearmRight", "handFist", "handOpen", "handGrip", "thighLeft", "thighRight",
    "shinLeft", "shinRight", "bootDown", "bootSide", "dead",
    -- the fallen man in pieces (script_rig.lua: R.FALLEN). The first two make him; the rest is taken from the standing man
    "deadHead", "deadChest", "deadHips", "deadUpperArmLeft", "deadUpperArmRight", "deadForearmLeft", "deadForearmRight",
    "deadThighLeft", "deadThighRight", "deadShinLeft", "deadShinRight", "deadBootLeft", "deadBootRight", "deadFist", "deadPalm",
    -- hands of single poses (script_poses.lua: HANDS). Where one is missing he shows the usual hand for its kind
    "handSplay", "handFinger", "handSlim", "handStar", "handEdge", "handTwo", "handTube", "handRing", "handShell", "handLow", "handDrop",
    "handCup", "handFlare", "handFar", "handFlat", "handRest", "handWrap", "handFrag", "handCall", "handTrigger" }
for _, name in pairs(soldierRig.HAND_DETAIL) do PIECES[#PIECES + 1] = name end
P.PIECES = PIECES

-- A file from Mods/<modId>/<rel> as love FileData, or nil. The engine reads it
-- itself, so a unit mod carrying the engine needs no other mod (happiTweaks'
-- modLibrary.readModFile looks in the same places). QuarterMaster's own reader comes first
-- where a mod asks for it (its feature mod_files): it opens zipped mods too.
local function readFile(modId, rel)
    local fs = love.filesystem
    if QM and QM.Files and QM.Files.read then
        local bytes = QM.Files.read(modId, rel)
        if bytes and #bytes > 0 then return fs.newFileData(bytes, rel:match("[^/\\]+$") or rel) end
    end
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

-- How far a limb reaches to both sides of its middle, row by row (script_rig.lua joins shortened sleeves with it).
local function edgesOf(pixels, box, detail)
    local edges, wide = {}, pixels:getWidth()
    for y = 0, box[4] - 1 do
        local row, l, r = math.min(pixels:getHeight() - 1, math.floor((y + 0.5) * detail)), nil, nil
        for x = 0, wide - 1 do
            local _, _, _, a = pixels:getPixel(x, row)
            if a > 0.5 then l = l or x; r = x + 1 end
        end
        if l then edges[y] = { l / detail - box[5], r / detail - box[5] } end
    end
    -- the widest of the rows around: a plate that ends in a corner must not stick out when it is widened
    local soft = {}
    for y in pairs(edges) do
        local l, r = edges[y][1], edges[y][2]
        for near = y - 2, y + 2 do
            if edges[near] then l, r = math.min(l, edges[near][1]), math.max(r, edges[near][2]) end
        end
        soft[y] = { l, r }
    end
    return soft
end

soldierLive.edgesOf = edgesOf

function P.makePiece(pixels, box, includesBoot, detail, name)
    if blank(pixels) then return nil end
    local x, y = math.floor(box[5] * detail), math.floor(box[6] * detail)
    local pivot
    if x >= 0 and y >= 0 and x < pixels:getWidth() and y < pixels:getHeight() then
        pivot = { pixels:getPixel(x, y) }
    end
    return { image = love.graphics.newImage(pixels, { dpiscale = detail }), pivot = pivot, ax = box[5], ay = box[6], bx = box[7], by = box[8],
        folds = tonumber(box.folds), point = tonumber(box.point), crease = type(box.crease) == "string" and box.crease or nil, -- as data-folds, data-point, data-crease in a drawing
        includesBoot = includesBoot, angle = box.angle, mirrored = box.mirrored, state = box.state,
        completeCrouch = box.completeCrouch == true, edges = (box[7] or name and name:find("^hand")) and edgesOf(pixels, box, detail) or nil }
end

-- What he holds: items = false in parts.lua leaves it off, and <item>.png in the folder, or a group of that name in
-- parts.svg, is drawn in place of the engine's own, its middle on the item's point. nil: the engine's own.
function P.items(read, folder, layout, detail, drawn)
    local items = layout.items == false and { only = true } or nil
    for name, piece in pairs(drawn and soldierLive.items(drawn, soldierProps.NAMES) or {}) do
        items = items or {}
        items[name] = piece
    end
    for _, name in ipairs(soldierProps.NAMES) do
        local file = read(folder .. "/" .. name .. ".png")
        local ok, image = false, nil
        if file then ok, image = pcall(love.graphics.newImage, file, { dpiscale = detail }) end
        if ok then
            items = items or {}
            items[name] = image
        end
    end
    return items
end

-- Parts of his own on a joined sheet, beside the engine's pieces: own = { satchel = { x, y, w, h, joint x, joint y, on = "torso",
-- order = 34 } } in parts.lua, with poses and line as data-poses and data-line in a drawing (script_live.lua). One that shows another
-- side when its limb moves, as a shoulder plate does, is a list of such boxes, each with raised and out: how far the limb is raised
-- and where it points in that view. The nearest is drawn, turned with his body and not with the limb.
-- cut(name, box): the pixels of a box.
function P.own(layout, detail, cut)
    local out, names = {}, {}
    for name, part in pairs(type(layout.own) == "table" and layout.own or {}) do
        if type(name) == "string" and type(part) == "table" and type(part.on) == "string" then names[#names + 1] = name end
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local part, pieces = layout.own[name], {}
        local many = type(part[1]) == "table"
        for _, box in ipairs(many and part or { part }) do
            local pixels = #box >= 6 and cut(name, box)
            local piece = pixels and P.makePiece(pixels, box, false, detail)
            if piece then piece.raised, piece.out, pieces[#pieces + 1] = tonumber(box.raised), tonumber(box.out), piece end
        end
        if pieces[1] then
            out[#out + 1] = { name = name, on = part.on, order = tonumber(part.order), poses = part.poses, line = part.line ~= false, piece = pieces[1], views = many and pieces or nil }
        end
    end
    return out
end

-- line and lineColor in parts.lua: the dark line round a joined man, to match men drawn in another way.
function P.line(layout)
    local width, hex = tonumber(layout.line), type(layout.lineColor) == "string" and layout.lineColor:match("^#?(%x%x%x%x%x%x)$")
    local hems = tonumber(layout.hems)
    if not (width or hex or hems) then return nil end
    local color
    if hex then
        color = {}
        for i = 1, 3 do color[i] = tonumber(hex:sub(i * 2 - 1, i * 2), 16) / 255 end
    end
    -- hems: the line where a sleeve ends on his hand and a trouser leg on his boot
    return { width = width and math.max(0.5, math.min(4, width)), color = color, hems = hems and math.max(0.1, math.min(4, hems)) }
end

-- Every painted piece in a folder, by name.
function P.load(modId, folder)
    folder = folder:gsub("[/\\]+$", "")
    local layout = readLayout(modId, folder .. "/parts.lua")
    if not layout then
        return {}, 0, 1, nil
    end
    local pieces, count = {}, 0
    local detail = tonumber(layout.detail) or 1
    detail = math.max(1, math.min(4, math.floor(detail)))
    local separateBoots = layout.separateBoots or layout.pieces.bootDown or layout.pieces.bootSide
    local sheetFile = readFile(modId, folder .. "/parts.png")
    local sheet = sheetFile and select(2, pcall(love.image.newImageData, sheetFile))
    if sheetFile and type(sheet) ~= "userdata" then
        print("[modularSoldiers] " .. modId .. ": could not read " .. folder .. "/parts.png")
        sheet = nil
    end
    local function cut(_, box)
        local x, y, w, h = box[1] * detail, box[2] * detail, box[3] * detail, box[4] * detail
        if not sheet or x + w > sheet:getWidth() or y + h > sheet:getHeight() then return nil end
        local pixels = love.image.newImageData(w, h)
        pixels:paste(sheet, 0, 0, x, y, w, h)
        return pixels
    end
    -- parts.svg: the drawing itself, worked out anew for every pose (script_live.lua). What it lacks comes from parts.png.
    local file = readFile(modId, folder .. "/parts.svg")
    local drawn = file and soldierLive.read(file:getString())
    for _, what in ipairs(drawn and drawn.wrong or {}) do print("[modularSoldiers] " .. modId .. "/" .. folder .. "/parts.svg: " .. what) end
    for _, name in ipairs(PIECES) do
        local box = layout.pieces[name]
        if box and drawn and drawn.pieces[name] then
            pieces[name] = soldierLive.piece(drawn.pieces[name], box, detail)
            if pieces[name] then
                pieces[name].includesBoot = not separateBoots and (name == "shinLeft" or name == "shinRight")
                count = count + 1
            end
        elseif box then
            local single = readFile(modId, folder .. "/" .. name .. ".png")
            local pixels
            if single then
                local ok, data = pcall(love.image.newImageData, single)
                if ok then pixels = data end
            else pixels = cut(name, box) end
            local includesBoot = not separateBoots and (name == "shinLeft" or name == "shinRight")
            pieces[name] = pixels and P.makePiece(pixels, box, includesBoot, detail, name) or nil
            if pieces[name] then count = count + 1 end
        end
    end
    local extras = drawn and soldierLive.extras(drawn) or {}
    for _, part in ipairs(P.own(layout, detail, cut)) do
        if not (drawn and drawn.pieces[part.name]) then extras[#extras + 1] = part end
    end
    return pieces, count, detail, layout.joined and (layout.shoulderPads and "pads" or true) or false,
        P.items(function(rel) return readFile(modId, rel) end, folder, layout, detail, drawn), P.line(layout), layout.shoulders, extras[1] and extras or nil, type(layout.fallen) == "table" and layout.fallen or nil
end

-- Where the arms are joined, when the sheet says so: { left = { x, y }, right = { x, y } } from the middle of his head.
local function setShoulders(kit, at, fallen) -- fallen: the same for the man on his back (script_rig.lua: R.FALLEN)
    kit.fallen = fallen or kit.fallen
    if type(at) ~= "table" then return end
    kit.shoulders = { left = at.left or kit.shoulders.left, right = at.right or kit.shoulders.right }
end

-- His own poses, pictures and sets. A folder with none of them and no sheet either is a mistake.
local function attach(kit, poseKit, modId, folder, painted)
    folder = folder:gsub("[/\\]+$", "")
    local look = M.sets.attach(kit, poseKit, folder, function(rel) return readFile(modId, rel) end, painted)
    if not (look or painted) then
        print("[modularSoldiers] " .. modId .. ": no " .. folder .. "/parts.lua (copy it from the template)")
    end
end

-- Paints a kit: its pieces from the folder join any it already has.
function M.paint(kitName, modId, folder)
    local kit = soldierKits and soldierKits[kitName]
    if not kit then
        print("[modularSoldiers] paint: no kit " .. tostring(kitName))
        return 0
    end
    local pieces, count, detail, joined, items, line, shoulders, extras, fallen = P.load(modId, folder)
    setShoulders(kit, shoulders, fallen)
    attach(kit, kitName, modId, folder, joined ~= nil)
    kit.images = kit.images or {}
    kit.items = items or kit.items
    kit.joined = kit.joined or joined
    kit.line = line or kit.line
    kit.extras = extras or kit.extras
    kit.detail = math.max(kit.detail or 1, detail)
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
    -- displayName = false: soldiers given this look keep their names
    M.addVariant(u.name, u.tag or u.base, u.displayName or u.displayName == nil and u.name or nil)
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
    local pieces, count, detail, joined, items, line, shoulders, extras, fallen = P.load(modId, folder)
    kit.images, kit.detail, kit.joined, kit.items, kit.line, kit.extras = pieces, detail, joined or false, items, line, extras
    setShoulders(kit, shoulders, fallen)
    attach(kit, kitName, modId, folder, joined ~= nil)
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
    local look = M.sets.of[r.kit]
    if look and look.only then return nil end -- finished pictures: the rest is the game's
    if r.frames[state] == nil then
        local pose = soldierPoses.get(state, r.poseKit)
        local ok, image = false, nil
        if pose then ok, image = pcall(soldierRig.bake, r.kit, pose) end
        r.frames[state] = ok and image or false
    end
    return r.frames[state] or nil
end

return P
