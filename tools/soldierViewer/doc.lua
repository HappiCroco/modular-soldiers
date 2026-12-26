-- =============================================================================
-- THE SOLDIER THAT IS OPEN IN QM ENGINE: his files, what was changed, undo
-- A soldier is a folder of the open mod (parts.lua with parts.svg or parts.png,
-- poses.lua, frames/), or one of the game's units. For those the poses are Modular Soldiers'
-- own, and only that mod changes them.
--   doc.data     what an edit changes: own (poses), sets, shoulders, boxes, joined, pads, line, lineColor, items, and
--                drawing: parts.svg in pieces, { order = names, pieces = { [name] = { open = its <g ...>, inner } } }
--   doc.items    his painted pieces and finished pictures: { name, pixels, image, box }
--   doc.look     script_sets.lua's view of him, made of the two
-- =============================================================================
local D = {}
D.__index = D
local V, S
local LIMIT = 200 -- steps to undo

local function read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end
local function write(path, text)
    local f, why = io.open(path, "wb")
    if not f then return false, tostring(why) end
    f:write(text)
    f:close()
    return true
end
D.read, D.write = read, write

local function copy(t) return S.copy(t) end
local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
D.same = same

-- What has to be written for `now` to come out of `start` (script_sets.lua's merge).
local function diff(start, now)
    local out = {}
    for k, v in pairs(now) do
        local was = start[k]
        if type(v) == "table" and v[1] == nil and type(was) == "table" and was[1] == nil and next(v) then
            local inside = diff(was, v)
            if next(inside) then out[k] = inside end
        elseif not same(v, was) and (v or was) then out[k] = copy(v) end
    end
    for k in pairs(start) do if now[k] == nil then out[k] = false end end
    return out
end
D.diff = diff

function D.use(viewer) V = viewer end
function D.ready() S = modularSoldiers.sets end

-- ------------------------------------------------------------------ Lua text
local function number(v)
    local s = ("%.3f"):format(v):gsub("0+$", ""):gsub("%.$", "")
    return s == "-0" and "0" or s
end
local function key(k) return type(k) == "string" and k:find("^[%a_][%w_]*$") and k or "[" .. (type(k) == "number" and number(k) or ("%q"):format(k)) .. "]" end
local FIRST = { from = 1, torso = 2, helmet = 3, body = 4, left = 5, right = 6, legs = 7, gun = 8, props = 9, times = 1, every = 2 }
local function lua(v)
    if type(v) == "number" then return number(v) end
    if type(v) ~= "table" then return type(v) == "string" and ("%q"):format(v) or tostring(v) end
    local parts, keys = {}, {}
    for _, x in ipairs(v) do parts[#parts + 1] = lua(x) end
    for k in pairs(v) do if type(k) ~= "number" or k < 1 or k > #v then keys[#keys + 1] = k end end
    table.sort(keys, function(a, b)
        local x, y = FIRST[a] or 99, FIRST[b] or 99
        if x ~= y then return x < y end
        return tostring(a) < tostring(b)
    end)
    for _, k in ipairs(keys) do parts[#parts + 1] = key(k) .. " = " .. lua(v[k]) end
    return #parts == 0 and "{}" or "{ " .. table.concat(parts, ", ") .. " }"
end
D.lua = lua

local function sorted(t)
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
        local x, xn = tostring(a):match("^(.-)(%d*)$")
        local y, yn = tostring(b):match("^(.-)(%d*)$")
        if x ~= y then return x < y end
        return (tonumber(xn) or -1) < (tonumber(yn) or -1)
    end)
    return keys
end
D.sorted = sorted

-- One entry a line; a long pose gets a line for each of its parts.
local function entries(t, indent)
    local out = {}
    for _, k in ipairs(sorted(t)) do
        local line = indent .. key(k) .. " = " .. lua(t[k]) .. ","
        if #line > 150 and type(t[k]) == "table" and #t[k] == 0 then
            out[#out + 1] = indent .. key(k) .. " = {"
            local names = {}
            for name in pairs(t[k]) do names[#names + 1] = name end
            table.sort(names, function(a, b) return (FIRST[a] or 99) == (FIRST[b] or 99) and a < b or (FIRST[a] or 99) < (FIRST[b] or 99) end)
            for _, name in ipairs(names) do out[#out + 1] = indent .. "    " .. key(name) .. " = " .. lua(t[k][name]) .. "," end
            out[#out + 1] = indent .. "},"
        else out[#out + 1] = line end
    end
    return table.concat(out, "\n")
end

local function posesText(was, data, kit)
    local head = {}
    for line in (was or ""):gsub("\r\n", "\n"):gmatch("([^\n]*)\n") do
        if not line:find("^%s*%-%-") then break end
        head[#head + 1] = line
    end
    if #head == 0 then
        head = { "-- His own poses and sets of frames, for Modular Soldiers. QM Engine writes this file; it can be", "-- written by hand too. Finished pictures for frames go in frames/, named after them." }
    end
    head[#head + 1] = "return {"
    if kit then head[#head + 1] = ("  kit = %q,"):format(kit) end
    for _, name in ipairs({ "poses", "sets" }) do
        local list = name == "poses" and data.own or data.sets
        if next(list) then
            head[#head + 1] = "  " .. name .. " = {"
            head[#head + 1] = entries(list, "    ")
            head[#head + 1] = "  },"
        end
    end
    head[#head + 1] = "}"
    return table.concat(head, "\n") .. "\n"
end

local function run(text, name)
    local chunk = text and load(text, "=" .. name, "t", {})
    local ok, t = pcall(chunk or error)
    return ok and type(t) == "table" and t or nil
end

-- Puts `name = value` into the table a file returns, and leaves the rest as it is written.
local function put(text, name, value)
    local pattern = "\n(%s*)" .. name .. "%s*=%s*"
    local from, to, indent = text:find(pattern)
    if from then
        local rest = text:sub(to + 1)
        local old = rest:match("^%b{}") or rest:match("^\"[^\"]*\"") or rest:match("^[^,%s}]+") or ""
        rest = rest:sub(#old + 1)
        if value == nil then return text:sub(1, from - 1) .. rest:gsub("^%s*,", "", 1) end
        return text:sub(1, from) .. indent .. name .. " = " .. lua(value) .. rest
    end
    if value == nil then return text end
    return (text:gsub("(\n?return%s*{)", function(start) return start .. "\n  " .. name .. " = " .. lua(value) .. "," end, 1))
end

-- ------------------------------------------------------------------ opening
local function pixelsOf(bytes, name)
    if not bytes then return nil end
    local ok, data = pcall(love.image.newImageData, love.filesystem.newFileData(bytes, name))
    if not ok then return nil end
    if data:getFormat() ~= "rgba8" then
        local plain = love.image.newImageData(data:getWidth(), data:getHeight())
        plain:mapPixel(function(x, y) return data:getPixel(x, y) end)
        data = plain
    end
    return data
end

local function newImage(pixels, detail)
    local image = love.graphics.newImage(pixels, { dpiscale = detail })
    image:setFilter("nearest", "nearest")
    return image
end

local function clear(pixels, x, y, w, h)
    for py = math.max(0, y), math.min(pixels:getHeight(), y + h) - 1 do
        for px = math.max(0, x), math.min(pixels:getWidth(), x + w) - 1 do pixels:setPixel(px, py, 0, 0, 0, 0) end
    end
end

local function fresh(doc)
    doc.steps, doc.later, doc.count, doc.saved = {}, {}, 0, 0
    doc.baked, doc.stale, doc.wanted = {}, {}, {}
    return setmetatable(doc, D)
end

-- One of the game's units. `edits`: his poses can be changed, in Modular Soldiers itself.
function D.unit(kitName, edits)
    local reskin = modularSoldiers.painted.reskins[kitName]
    local doc = fresh({ kitName = kitName, poseKit = reskin and reskin.poseKit or kitName, kit = V.previewKit(kitName), engine = edits or false, locked = not edits,
        items = {}, order = {}, data = { own = {}, sets = {}, boxes = {} } })
    doc.look = modularSoldiers.sets.of[doc.kit] or S.new({ kit = doc.kit, base = S.base(doc.kit, doc.poseKit) })
    return doc
end

-- A folder of the open mod. `used`: the kit the mod's own code draws with it.
function D.folder(project, folder, used)
    local at = project .. "/" .. folder .. "/"
    local source, list = read(at .. "parts.lua"), read(at .. "poses.lua")
    local layout, poses = run(source, "parts.lua"), run(list, "poses.lua")
    if source and not (layout and layout.pieces) then return nil, folder .. "/parts.lua can't be read." end
    if list and not poses then return nil, folder .. "/poses.lua can't be read." end
    poses, layout = poses or {}, layout or { pieces = {} }
    local reskin = used and modularSoldiers.painted.reskins[used]
    local base = used and (reskin or soldierKits[used]) and used or layout.kit or poses.kit
    local kit, poseKit
    if used and (reskin or soldierKits[used]) then kit, poseKit = V.previewKit(used), reskin and reskin.poseKit or used
    else
        kit, poseKit = require("template").kit(base)
        if not kit then base, kit, poseKit = "axis", soldierKits.axis, "axis" end
    end
    kit = soldierKits.copy(kit)
    kit.images, kit.items, kit.line = {}, nil, nil
    if used and not reskin then -- the shoulders are the sheet's; without any they are his kind's
        local from = soldierKits[soldierPoses.FAMILY[used]]
        if from then kit.shoulders = soldierKits.copy(from.shoulders) end
    end
    local detail = math.max(1, math.min(4, math.floor(tonumber(layout.detail) or 1)))
    local doc = fresh({ project = project, path = folder, at = at, kitName = used or base, poseKit = poseKit, unit = layout.kit or poses.kit or base, kit = kit, detail = detail, source = source, poses = list,
        items = {}, order = {}, natural = soldierKits.copy(kit.shoulders), painted = source ~= nil,
        data = { own = poses.poses or {}, sets = poses.sets or {}, boxes = {}, shoulders = layout.shoulders, joined = layout.joined or false, pads = layout.shoulderPads or false,
            line = layout.line, lineColor = layout.lineColor, items = layout.items } })
    kit.detail = detail
    doc.items_kit = modularSoldiers.painted.items(function(rel) local b = read(project .. "/" .. rel) return b and love.filesystem.newFileData(b, rel) end, folder, layout, detail)
    kit.items = doc.items_kit

    doc.rest = pixelsOf(read(at .. "parts.png"), "parts.png")
    if source and not doc.rest then doc.rest = love.image.newImageData(1, 1) end
    doc.boots = not (layout.separateBoots or layout.pieces.bootDown or layout.pieces.bootSide)
    doc.sheet = read(at .. "parts.png") ~= nil
    doc.own = modularSoldiers.painted.own(layout, detail, function(_, box)
        local pixels = love.image.newImageData(box[3] * detail, box[4] * detail)
        pixels:paste(doc.rest, 0, 0, box[1] * detail, box[2] * detail, box[3] * detail, box[4] * detail)
        return pixels
    end)
    kit.extras = doc.own
    doc:readDrawing(read(at .. "parts.svg"))
    local drawn = doc.data.drawing and doc.data.drawing.pieces or {}
    for _, name in ipairs(modularSoldiers.painted.PIECES) do
        local box = layout.pieces[name]
        if box then
            doc.data.boxes[name] = copy(box)
            local x, y, w, h = box[1] * detail, box[2] * detail, box[3] * detail, box[4] * detail
            local alone = pixelsOf(read(at .. name .. ".png"), name)
            local pixels = alone
            if not pixels then
                pixels = love.image.newImageData(w, h)
                pixels:paste(doc.rest, 0, 0, x, y, w, h)
                clear(doc.rest, x, y, w, h)
            end
            doc.items[name] = { name = name, piece = true, alone = alone ~= nil, pixels = pixels, image = newImage(pixels, detail) }
            if not drawn[name] then doc.order[#doc.order + 1] = name end
        end
    end
    if doc.rest then doc.back = newImage(doc.rest, detail) end
    for _, file in ipairs(love.filesystem.getDirectoryItems("project/" .. folder .. "/frames")) do
        local name, fine = file:match("^(.-)(@?2?x?)%.png$")
        local pixels = name and pixelsOf(read(at .. "frames/" .. file), file)
        if pixels then
            if fine ~= "@2x" then name, fine = name .. fine, nil end
            doc:addPicture(name, pixels, fine and 2 or 1)
        end
    end
    doc.look = S.new({ kit = kit, base = S.base(kit, poseKit), only = not doc.painted,
        picture = function(name) local item = doc.items["frame " .. name] return item and item.image end })
    for name in pairs(doc.items) do doc:cut(name) end
    doc:refresh()
    return doc
end

-- ------------------------------------------------------------------ parts.svg
-- What stands between the pieces is kept as it is in `gaps`; only the pieces are changed here.
function D:readDrawing(text)
    if not text then return end
    local read_ = soldierSvg.read(text)
    if #read_.order == 0 then self.trouble = self.path .. "/parts.svg: " .. (read_.wrong[1] or "no piece in it: each is a <g id=\"its name\">") return end
    local drawing, at = { order = {}, pieces = {} }, 1
    self.gaps, self.shared, self.svg, self.live = {}, read_.shared, text, {}
    for _, name in ipairs(read_.order) do
        local p = read_.pieces[name]
        if not drawing.pieces[name] then
            drawing.order[#drawing.order + 1] = name
            drawing.pieces[name] = { open = text:sub(p.node.from, p.node.to), inner = p.text }
            self.gaps[name], at = text:sub(at, p.node.from - 1), p.node.last + 1
        end
    end
    self.gaps[""] = text:sub(at)
    self.data.drawing = drawing
end
function D:drawingText()
    local out = {}
    for _, name in ipairs(self.data.drawing.order) do
        local p = self.data.drawing.pieces[name]
        out[#out + 1] = self.gaps[name] or "\n"
        out[#out + 1] = p.open .. p.inner .. "</g>"
    end
    out[#out + 1] = self.gaps[""]
    return table.concat(out)
end
-- Pieces whose text is another one than before go to the rig anew.
function D:redraw()
    local drawing, extra = self.data.drawing, false
    if not drawing then return end
    local extras = { order = {}, pieces = {} }
    for name in pairs(self.live) do if not drawing.pieces[name] then self.live[name], extra = nil, true end end
    for i, name in ipairs(drawing.order) do
        local p, now = drawing.pieces[name], self.live[name]
        if not now or now.inner ~= p.inner or now.open ~= p.open then
            local node = soldierSvg.tree(p.open)[1]
            now = { inner = p.inner, open = p.open, at = node and node.at or {}, name = name, text = self.shared .. p.inner }
            now.wrong = soldierSvg.piece(now.text).wrong
            self.live[name] = now
            local box = self.data.boxes[name]
            if box then
                local piece = soldierLive.piece(now, box, self.detail)
                if piece then piece.includesBoot = self.boots and (name == "shinLeft" or name == "shinRight") end
                self.kit.images[name] = piece
            end
            extra = extra or not box
        end
        extras.order[i], extras.pieces[name] = name, now
    end
    if extra then
        self.kit.extras = soldierLive.extras(extras) or {}
        for _, part in ipairs(self.own) do if not drawing.pieces[part.name] then table.insert(self.kit.extras, part) end end
        self.held = soldierLive.items(extras, soldierProps.NAMES) -- the things he holds that are drawn for him
    end
end
-- What he has in his hands: drawn for him, pictures in his folder, and for the rest the engine's, unless items = false.
function D:holds()
    local items = self.data.items == false and { only = true } or nil
    for _, from in ipairs({ self.held or {}, self.items_kit or {} }) do
        for name, it in pairs(from) do if name ~= "only" then items = items or {} items[name] = it end end
    end
    self.kit.items = items
end
-- Another drawing for a piece; `open`: another start tag too.
function D:draw(name, inner, run, open)
    return self:edit(function(d)
        local p = d.drawing.pieces[name]
        p.inner, p.open = inner or p.inner, open or p.open
    end, run)
end
function D:addPiece(name, open, inner)
    return self:edit(function(d)
        d.drawing.order[#d.drawing.order + 1] = name
        d.drawing.pieces[name] = { open = open, inner = inner }
    end)
end
function D:dropPiece(name)
    return self:edit(function(d)
        d.drawing.pieces[name] = nil
        for i, n in ipairs(d.drawing.order) do if n == name then table.remove(d.drawing.order, i) break end end
        for _, own in pairs(d.own) do
            if type(own.order) == "table" then own.order[name] = nil end
            if type(own.hidden) == "table" then own.hidden[name] = nil end
        end
    end)
end

function D:addPicture(name, pixels, detail)
    self.items["frame " .. name] = { name = name, picture = true, pixels = pixels, image = newImage(pixels, detail), detail = detail }
    return self.items["frame " .. name]
end

-- A piece's picture for the rig, from its pixels and its box.
function D:cut(name)
    local item, box = self.items[name], self.data.boxes[name]
    if not (item and item.piece) or self.data.drawing and self.data.drawing.pieces[name] then return end
    self.kit.images[name] = modularSoldiers.painted.makePiece(item.pixels, box, self.boots and (name == "shinLeft" or name == "shinRight"), self.detail, name)
end

-- The data changed: the kit, the look and every frame follow.
function D:refresh()
    local data, kit = self.data, self.kit
    if not self.locked and not self.engine then
        kit.shoulders = { left = data.shoulders and data.shoulders.left or self.natural.left, right = data.shoulders and data.shoulders.right or self.natural.right }
        kit.joined = data.joined and (data.pads and "pads" or true) or false
        kit.line = modularSoldiers.painted.line(data)
        self.look.own, self.look.sets = data.own, data.sets
        self:redraw()
        self:holds()
    end
    self.look:forget()
    self:stir()
end
function D:stir()
    self.version, self.changed = (self.version or 0) + 1, love.timer.getTime()
    for name in pairs(self.baked) do self.stale[name] = true end
end

-- ------------------------------------------------------------------ frames
function D:names()
    local list, has = {}, {}
    local function add(name) if not has[name] then has[name], list[#list + 1] = true, name end end
    for _, name in ipairs(soldierPoses.ORDER) do if soldierPoses.get(name, self.poseKit) then add(name) end end
    for _, name in ipairs(sorted(self.data.own)) do add(name) end
    for _, name in ipairs(sorted(self.items)) do if self.items[name].picture then add(self.items[name].name) end end
    return list
end
function D:pose(name) return self.look:pose(name) end
function D:mine(name) return self.data.own[name] ~= nil or self.items["frame " .. name] ~= nil end

-- His frame as it was baked last; it is made again soon when something changed.
function D:image(name)
    if self.items["frame " .. name] then return self.items["frame " .. name].image end
    if self.baked[name] == nil then self.stale[name], self.baked[name] = true, false end
    if self.stale[name] then self.wanted[name] = true end
    local near = self.near
    if near and near.name == name and near.version == self.version and near.image then return near.image end
    return self.baked[name] or nil
end
-- A drawn soldier is as fine as he is looked at: k pixels to a unit for this frame, once nothing changes for a moment.
function D:closer(name, k)
    if not self.data.drawing then return end
    k = math.min(6, math.ceil(k - 0.25))
    self.wish = k > self.detail and { name = name, k = k } or nil
end
local function sharpen(self)
    local wish, near = self.wish, self.near
    if not wish or self.stale[wish.name] or love.timer.getTime() - (self.changed or 0) < 0.25 then return end
    if near and near.name == wish.name and near.version == self.version and near.k >= wish.k then return end
    local pose = self.look:pose(wish.name)
    if not pose then return end
    self.kit.detail = wish.k
    local ok, image = pcall(soldierRig.bake, self.kit, pose)
    self.kit.detail = self.detail
    if near and near.image then near.image:release() end
    self.near = { name = wish.name, version = self.version, k = wish.k, image = ok and image or nil }
end
-- As the game shows it: a frame that isn't his is the game's own.
function D:shown(name)
    local image = self:image(name)
    if image or not self.look.only or self.stale[name] then return image end
    return V.gameImage(V.gameBody(self.kitName, name))
end
local function bake(self, name)
    self.stale[name] = nil
    local pose = self.look:pose(name)
    if self.look.only and not self.data.own[name] then pose = nil end
    local ok, image = false, nil
    if pose then ok, image = pcall(soldierRig.bake, self.kit, pose) end
    if pose and not ok then self.trouble = name .. ": " .. tostring(image) end
    if self.baked[name] then self.baked[name]:release() end
    self.baked[name] = ok and image or false
end
-- `first` at once, the others for as long as there is time.
function D:work(first, seconds)
    for name in pairs(self.cuts or {}) do self:cut(name) end
    self.cuts = nil
    if first and self.stale[first] then bake(self, first) end
    local stop = love.timer.getTime() + seconds
    for name in pairs(self.wanted) do
        if self.stale[name] then
            if love.timer.getTime() > stop then break end
            bake(self, name)
        end
        self.wanted[name] = nil
    end
    if not next(self.wanted) then sharpen(self) end
end

-- ------------------------------------------------------------------ edits and undo
local function push(self, step)
    self.count = self.count + 1
    step.id, step.time = self.count, love.timer.getTime()
    self.steps[#self.steps + 1], self.later = step, {}
    if #self.steps > LIMIT then table.remove(self.steps, 1) self.cutoff = true end
end
local function top(self) return self.steps[#self.steps] end
function D:dirty() return (top(self) and top(self).id or (self.cutoff and -1 or 0)) ~= self.saved end

-- Changes in a row with the same `run` are one step: all of a drag, or what follows within a second.
local function going(self, run)
    local last, now = top(self), love.timer.getTime()
    if not (run and last and last.run == run and (run:find("^drag") or now - last.time < 1)) then return nil end
    last.time = now
    return last
end

-- Changes the data through fn(data) as one step.
function D:edit(fn, run)
    if self.locked then return false end
    local last = going(self, run)
    local before = not last and copy(self.data)
    fn(self.data)
    if last then last.after = copy(self.data) else push(self, { run = run, before = before, after = copy(self.data) }) end
    self:refresh()
    return true
end

-- Pixels were painted: `before` are the ones from before.
function D:painted_over(changes, data)
    for _, c in ipairs(changes) do c.after = self.items[c.name].pixels:clone() end
    push(self, { pixels = changes, before = data, after = data and copy(self.data) })
end
function D:touch(name)
    local item = self.items[name]
    item.image:replacePixels(item.pixels)
    item.dirty = true
    if item.piece then self.cuts = self.cuts or {} self.cuts[name] = true end
    self:stir()
end
local function setPixels(self, name, pixels)
    local item = self.items[name]
    if not item then return end
    item.pixels, item.image, item.dirty = pixels:clone(), nil, true
    item.image = newImage(item.pixels, item.piece and self.detail or item.detail)
end
local function go(self, step, which)
    for _, c in ipairs(step.pixels or {}) do setPixels(self, c.name, c[which]) end
    if step.picture then -- one was added or taken away
        local there = step.picture.added == (which == "after")
        self.items["frame " .. step.picture.name] = nil
        if there then self:addPicture(step.picture.name, step.picture.pixels:clone(), step.picture.detail).dirty = true end
    end
    if step.pose then self:putEngine(step.pose, step[which == "after" and "now" or "was"])
    elseif step[which] then self.data = copy(step[which]) end
    for _, c in ipairs(step.pixels or {}) do self:cut(c.name) end
    if step[which] and not step.pose then for name in pairs(self.data.boxes) do self:cut(name) end end
    self:refresh()
end
function D:undo()
    local step = table.remove(self.steps)
    if not step then return end
    self.later[#self.later + 1] = step
    go(self, step, "before")
end
function D:redo()
    local step = table.remove(self.later)
    if not step then return end
    self.steps[#self.steps + 1] = step
    go(self, step, "after")
end

function D:picture(name, pixels, detail) -- adds one, or without pixels takes it away
    local was = self.items["frame " .. name]
    if not pixels and not was then return end
    push(self, { picture = { name = name, added = pixels ~= nil, pixels = (pixels or was.pixels):clone(), detail = pixels and detail or was.detail } })
    self.items["frame " .. name] = nil
    if pixels then self:addPicture(name, pixels, detail).dirty = true end
    self:refresh()
end

-- ------------------------------------------------------------------ poses
-- The pose this one starts from, before what was changed.
function D:start(name)
    if self.engine then return V.raw[self:keyOf(name)] end
    local from, his = self.look:from(name)
    local own = self.data.own[name]
    local start = his and self.look:pose(from) or self.look.base(from) or self.look.base("idle")
    if own and own.torso then start = S.dress(copy(start), own.torso, self.look.base) end
    return start
end

-- Changes a pose through fn(pose), which gets it whole. What differs from where it starts is kept.
function D:setPose(name, fn, run)
    if self.locked then return false end
    if self.engine then return self:setEngine(name, fn, run) end
    local own = self.data.own[name]
    local from, his = self.look:from(name)
    local now = copy(self.look:pose(name))
    fn(now.flipY or now, now)
    return self:edit(function(data)
        local start = his and self.look:pose(from) or self.look.base(from) or self.look.base("idle")
        if now.torso then start = S.dress(copy(start), now.torso, self.look.base) end
        local new = diff(start, now)
        new.torso = now.torso
        new.from = own and own.from
        data.own[name] = (next(new) or not soldierPoses.get(name, self.poseKit)) and new or nil
    end, run)
end

-- In Modular Soldiers itself: the pose as the engine has it, shared by every state and unit that uses it.
function D:keyOf(name)
    local pose = soldierPoses.get(name, self.poseKit)
    for _, k in ipairs({ name .. "@" .. self.poseKit, name }) do if soldierPoses[k] == pose then return k end end
    for k, v in pairs(soldierPoses) do if v == pose and type(k) == "string" and k ~= "ORDER" then return k end end
    return name
end
function D:putEngine(k, pose)
    local t = soldierPoses[k]
    for name in pairs(t) do t[name] = nil end
    for name, v in pairs(copy(pose)) do t[name] = v end
    self.edited = self.edited or {}
    self.edited[k] = true
end
function D:setEngine(name, fn, run)
    local k = self:keyOf(name)
    local was = copy(soldierPoses[k])
    local now = copy(was)
    fn(now.flipY or now, now)
    if now.torso then now = S.dress(now, now.torso, self.look.base) now.torso = nil end
    self:putEngine(k, now)
    local last = going(self, run)
    if last and last.pose == k then last.now = now else push(self, { run = run, pose = k, was = was, now = now }) end
    self:refresh()
    return true
end

-- ------------------------------------------------------------------ boxes on the sheet
function D:clash(name, box)
    for other, b in pairs(self.data.boxes) do
        if other ~= name and not (self.items[other] and self.items[other].alone) and box[1] < b[1] + b[3] and b[1] < box[1] + box[3] and box[2] < b[2] + b[4] and b[2] < box[2] + box[4] then return other end
    end
end
-- Another place or size on the sheet. What is painted stays where it is on the sheet, and so do the joints.
function D:setBox(name, x, y, w, h, move)
    local item, box, d = self.items[name], self.data.boxes[name], self.detail
    x, y, w, h = math.max(0, math.floor(x + 0.5)), math.max(0, math.floor(y + 0.5)), math.max(8, math.min(400, math.floor(w + 0.5))), math.max(8, math.min(400, math.floor(h + 0.5)))
    if x == box[1] and y == box[2] and w == box[3] and h == box[4] then return true end
    if self:clash(name, { x, y, w, h }) then return false, self:clash(name, { x, y, w, h }) end
    local run = "drag box " .. name
    local last = going(self, run)
    local was, before = item.pixels:clone(), copy(self.data)
    local dx, dy = move and 0 or box[1] - x, move and 0 or box[2] - y
    local pixels = love.image.newImageData(w * d, h * d)
    pixels:paste(item.pixels, math.max(0, dx * d), math.max(0, dy * d), math.max(0, -dx * d), math.max(0, -dy * d), item.pixels:getWidth(), item.pixels:getHeight())
    box[1], box[2], box[3], box[4], box[5], box[6] = x, y, w, h, box[5] + dx, box[6] + dy
    if box[7] then box[7], box[8] = box[7] + dx, box[8] + dy end
    setPixels(self, name, pixels)
    if last then last.pixels[1].after, last.after = item.pixels:clone(), copy(self.data)
    else push(self, { run = run, pixels = { { name = name, before = was, after = item.pixels:clone() } }, before = before, after = copy(self.data) }) end
    self:cut(name)
    self:refresh()
    return true
end

-- Twice the pixels, for frames that are drawn twice as fine.
local function doubled(pixels)
    local out = love.image.newImageData(pixels:getWidth() * 2, pixels:getHeight() * 2)
    out:mapPixel(function(x, y) return pixels:getPixel(math.floor(x / 2), math.floor(y / 2)) end)
    return out
end
function D:finer()
    self.detail = self.detail * 2
    self.kit.detail = self.detail
    self.rest = doubled(self.rest)
    self.back = newImage(self.rest, self.detail)
    for name, item in pairs(self.items) do if item.piece then setPixels(self, name, doubled(item.pixels)) self:cut(name) end end
    self.steps, self.later, self.cutoff = {}, {}, true -- the steps before have the old size
    if self.live then self.live = {} end
    self:refresh()
end

-- ------------------------------------------------------------------ saving
local function bytes(pixels) return pixels:encode("png"):getString() end

local function savedParts(self)
    local text, data = self.source, self.data
    local was = run(self.source, "parts.lua") or {}
    for name, box in pairs(data.boxes) do if not same(box, was.pieces[name]) then
        text = text:gsub("(%f[%w_]" .. name .. "%s*=%s*{)([^{}]*)}", function(start, inside)
            local rest = inside:gsub("^[%s%d%.,%-+eE]*", "")
            local numbers = {}
            for i = 1, box[7] and 8 or 6 do numbers[i] = number(box[i]) end
            rest = rest:gsub("%s+$", "")
            return start .. " " .. table.concat(numbers, ", ") .. (rest ~= "" and ", " .. rest or "") .. " }"
        end, 1)
    end end
    local function set(name, value) if not same(was[name], value) and (was[name] or value) then text = put(text, name, value or nil) end end
    set("shoulders", data.shoulders)
    set("joined", data.joined)
    set("shoulderPads", data.pads)
    set("line", data.line)
    set("lineColor", data.lineColor)
    if (was.items == false) ~= (data.items == false) then text = put(text, "items", data.items) end
    if (was.detail or 1) ~= self.detail then text = put(text, "detail", self.detail) end
    -- a file that is written in a way this doesn't know keeps its own text
    local back = run(text, "parts.lua")
    if not back then return nil end
    for name, box in pairs(data.boxes) do
        for i = 1, 8 do if math.abs((back.pieces[name][i] or 0) - (box[i] or 0)) > 0.002 then return nil end end
    end
    return text
end

function D:save()
    if self.engine then return self:saveEngine() end
    if self.locked then return true end
    local at, data = self.at, self.data
    if data.drawing then
        local text = self:drawingText()
        if text ~= self.svg then
            local ok, why = write(at .. "parts.svg", text)
            if not ok then return false, why end
            -- parts.png shows the same, for engines that can't read the drawing
            local was = {}
            for name, p in pairs(soldierSvg.read(self.svg).pieces) do was[name] = p.text end
            for name in pairs(self.sheet and data.boxes or {}) do
                local p = data.drawing.pieces[name]
                if p and p.inner ~= was[name] then
                    local piece = self.kit.images[name]
                    setPixels(self, name, piece and soldierLive.pixels(piece, self.detail) or love.image.newImageData(self.items[name].pixels:getDimensions()))
                end
            end
            self.svg = text
        end
    end
    if self.painted then
        local text = savedParts(self)
        if not text then return false, self.path .. "/parts.lua is written in a way that can't be changed from here." end
        local ok, why = true, nil
        if text ~= self.source then ok, why = write(at .. "parts.lua", text) end
        if not ok then return false, why end
        self.source = text
        local paint = false
        for _, item in pairs(self.items) do paint = paint or item.piece and item.dirty and not item.alone end
        local w, h = self.rest:getDimensions()
        for name, box in pairs(data.boxes) do
            if not self.items[name].alone then w, h = math.max(w, (box[1] + box[3]) * self.detail), math.max(h, (box[2] + box[4]) * self.detail) end
        end
        local sheet = love.image.newImageData(w, h)
        sheet:paste(self.rest, 0, 0, 0, 0, self.rest:getDimensions())
        for name, box in pairs(data.boxes) do
            local item = self.items[name]
            if item.alone then if item.dirty then write(at .. name .. ".png", bytes(item.pixels)) end
            else sheet:paste(item.pixels, box[1] * self.detail, box[2] * self.detail, 0, 0, item.pixels:getDimensions()) end
        end
        if paint then ok, why = write(at .. "parts.png", bytes(sheet)) end
        if not ok then return false, why end
    end
    local files = {}
    for _, item in pairs(self.items) do
        if item.picture then files[item.name .. (item.detail == 2 and "@2x" or "") .. ".png"] = item end
    end
    if next(files) then qm.mkdir(self.path .. "/frames") end
    for file, item in pairs(files) do
        local ok, why = true, nil
        if item.dirty then ok, why = write(at .. "frames/" .. file, bytes(item.pixels)) end
        if not ok then return false, why end
    end
    qm.write_to(self.project)
    for _, file in ipairs(love.filesystem.getDirectoryItems("project/" .. self.path .. "/frames")) do
        if file:find("%.png$") and not files[file] then love.filesystem.remove(self.path .. "/frames/" .. file) end
    end
    qm.write_to(nil)
    if self.poses or next(data.own) or next(data.sets) then
        local text = posesText(self.poses, data, not self.painted and self.unit or nil)
        local ok, why = true, nil
        if text ~= self.poses then ok, why = write(at .. "poses.lua", text) end
        if not ok then return false, why end
        self.poses = text
    end
    for _, item in pairs(self.items) do item.dirty = nil end
    self.saved = top(self) and top(self).id or 0
    self.cutoff = nil
    if top(self) then top(self).run = nil end
    return true
end

-- Modular Soldiers' own poses go into script_poseEdits.lua: the joints as they are, and in `more` whatever else is
-- not as script_poses.lua has it.
local ARM, LEG = { "shoulder", "elbow", "foreFrom", "mid", "hand", "handAngle" }, { "hip", "knee", "foot", "footAngle", "toe" }
local function joints(pose)
    local j = { helmet = copy(pose.helmet), body = { angle = pose.body and pose.body.angle or 0 } }
    for _, side in ipairs({ "left", "right" }) do
        if pose[side] then j[side] = {} for _, k in ipairs(ARM) do j[side][k] = copy(pose[side][k]) end end
        local leg = pose.legs and pose.legs[side]
        if leg then j.legs = j.legs or {} j.legs[side] = {} for _, k in ipairs(LEG) do j.legs[side][k] = copy(leg[k]) end end
    end
    return j
end
function D:saveEngine()
    local edits = soldierPoseEdits
    for k in pairs(self.edited or {}) do
        local pose, raw = soldierPoses[k], copy(V.raw[k])
        if same(pose, raw) then edits[k] = nil goto next end
        if pose.helmet then
            edits[k] = joints(pose)
            raw.helmet, raw.body = copy(pose.helmet), copy(pose.body)
            for _, side in ipairs({ "left", "right" }) do
                for i, keys in ipairs({ ARM, LEG }) do
                    local a, b = i == 1 and raw or raw.legs, i == 1 and pose or pose.legs
                    if a and b and a[side] and b[side] then for _, key in ipairs(keys) do a[side][key] = copy(b[side][key]) end end
                end
            end
        else edits[k] = {} end
        local more = diff(raw, pose)
        edits[k].more = next(more) and more or nil
        ::next::
    end
    local text = table.concat({
        "-- =========================================================",
        "-- MODULAR SOLDIERS: POSE EDITS",
        "-- Written by the pose editor, in QM Engine or in the soldier viewer. Applied over",
        "-- script_poses.lua, in the viewer and in game: the joints as they stand here, and in",
        "-- `more` what else differs from script_poses.lua (hands, layers, things he holds).",
        "-- =========================================================",
        "soldierPoseEdits = {" }, "\n") .. "\n" .. entries(edits, "    ") .. "\n}\nreturn soldierPoseEdits\n"
    local path = V.root() .. "script_poseEdits.lua"
    if (read(path) or ""):find("\r\n", 1, true) then text = text:gsub("\n", "\r\n") end
    local ok, why = write(path, text)
    if ok then self.saved, self.cutoff = top(self) and top(self).id or 0, nil end
    return ok, why
end

return D
