-- =============================================================================
-- THE SOLDIER EDITOR IN QM ENGINE (editor/plugin.toml names this file)
-- One soldier at a time: Drawing (parts.svg, for a live soldier) or Parts (his sheet,
-- painted in place), Poses, Sets (which frames the game's states are drawn with) and All poses (the game's
-- soldier, ours, and one over the other). doc.lua is the soldier that is open; the
-- lists and numbers beside the views are described here, and QM Engine shows them.
-- What the open mod's soldiers are is found by running its Lua files that make them.
-- =============================================================================
local V = require("main")
love.load = nil
local U, D = require("ui"), require("doc")
local parts, drawn, posing, sets = require("partsview"), require("drawview"), require("posing"), require("setsview")
local lg = love.graphics

-- the game's units, by their sprite tag
local UNITS = { { "allied", "US" }, { "commando", "Commando" }, { "sarge", "Sergeant" }, { "para", "Allied paratroopers" },
    { "french", "Frenchies" }, { "axis", "Wehrmacht" }, { "officer", "Officer" }, { "ss", "SS" }, { "luft", "Luftwaffe" },
    { "volks", "Volkssturm" }, { "feld", "Feldgendarmerie" }, { "jager", "Jäger" }, { "fj", "Fallschirmjäger" },
    { "vg", "Volksgrenadier" }, { "frie", "Brandenburg" }, { "infiltrator", "Brandenburg Infiltrator" },
    { "crew", "German vehicle crew" }, { "ita", "Italian Blackshirt" } }
local NAME = {}
for _, u in ipairs(UNITS) do NAME[u[1]] = u[2] end

local PROJECT = qm.project .. "/"
local LIST = "qm/soldiers.lua" -- the soldiers made here, and what the game does with them
qm.mount(qm.project, "project")
qm.mount(qm.game .. "/mnb.exe", "game")
-- Modular Soldiers itself is open: its own files are shown, and its poses can be changed.
local itself = D.read(PROJECT .. "script_rig.lua") ~= nil and D.read(PROJECT .. "script_poses.lua") ~= nil
if itself then V.root(PROJECT) V.keep = true end
D.use(V) parts.use(V) drawn.use(V) posing.use(V) sets.use(V, posing)

-- ------------------------------------------------------------------ the open mod's soldiers
local mine, troubles = {}, {} -- mine: { id = "folder x" or "unit x", folder, kit, label, from }
local docs, doc, chosen = {}, nil, nil
local entries, modId = {}, "" -- what LIST holds

local function find(name, folder, list)
    for _, item in ipairs(love.filesystem.getDirectoryItems("project" .. folder)) do
        local path = folder .. "/" .. item
        local info = love.filesystem.getInfo("project" .. path)
        if info and info.type == "directory" and not item:find("^%.") then find(name, path, list)
        elseif item == name then list[#list + 1] = folder:sub(2) end
    end
    return list
end

function V.looks(run)
    mine, troubles, entries = {}, {}, {}
    local before, used, inside, from = {}, {}, "", nil
    for name in pairs(soldierKits) do before[name] = true end
    for _, how in ipairs({ "paint", "reskin" }) do
        local real = modularSoldiers[how]
        modularSoldiers[how] = function(name, id, folder)
            if folder then
                local at = inside .. folder:gsub("[/\\]+$", "")
                if not used[at] then used[at] = { kit = name, how = how, from = from } end
            end
            return real(name, id, folder)
        end
    end
    local unit, load_ = modularSoldiers.newUnit, modularSoldiers.load
    local titles = {}
    modularSoldiers.newUnit = function(u)
        V.KIT_GAME[u.name], V.KIT_WEAPON[u.name] = V.KIT_GAME[u.tag or u.base] or u.tag or u.base, V.KIT_WEAPON[u.base]
        titles[u.name] = u.displayName or nil
        return unit(u)
    end
    modularSoldiers.load = function(id, list)
        if from == LIST then entries = list end
        return load_(id, list)
    end
    local function look(path)
        local source = D.read(PROJECT .. path)
        if not source or not (source:find("modularSoldiers", 1, true) or source:find("soldierKits", 1, true)) or path:find("msEngine") then return end
        inside, from = path ~= LIST and path:match("^(.*/)") or "", path
        if not run(PROJECT .. path, path, false, path == LIST and PROJECT or nil) then
            troubles[#troubles + 1] = { severity = "warning", path = path, text = "The soldier editor can't run this file by itself, so soldiers it makes may be missing there." }
        end
        for name in pairs(soldierKits) do
            if not before[name] and type(soldierKits[name]) == "table" and soldierKits[name].colors then
                before[name] = true
                mine[#mine + 1] = { id = "unit " .. name, kit = name, label = titles[name] or name, from = path }
            end
        end
    end
    if not itself then
        for _, name in ipairs(love.filesystem.getDirectoryItems("project")) do
            if name:find("%.lua$") then look(name) end
            if love.filesystem.getInfo("project/" .. name .. "/script_look.lua") then look(name .. "/script_look.lua") end
        end
        look(LIST)
        local units = {}
        for _, k in ipairs(mine) do units[k.kit] = k end
        local seen = {}
        for _, file in ipairs({ "parts.lua", "poses.lua" }) do
            for _, folder in ipairs(find(file, "", {})) do
                if not seen[folder] then
                    seen[folder] = true
                    local use = used[folder]
                    local k = use and use.how == "paint" and units[use.kit]
                    if k and not k.folder then k.id, k.folder = "folder " .. folder, folder
                    else mine[#mine + 1] = { id = "folder " .. folder, folder = folder, kit = use and use.kit, label = use and (NAME[use.kit] and NAME[use.kit] .. ", new look" or titles[use.kit]) or folder, from = use and use.from } end
                end
            end
        end
        -- soldiers of finished pictures alone
        for folder, use in pairs(used) do
            if not seen[folder] and love.filesystem.getInfo("project/" .. folder .. "/frames") then
                local k = use.how == "paint" and units[use.kit]
                if k and not k.folder then k.id, k.folder = "folder " .. folder, folder
                else mine[#mine + 1] = { id = "folder " .. folder, folder = folder, kit = use.kit, label = NAME[use.kit] and NAME[use.kit] .. ", new look" or titles[use.kit] or folder, from = use.from } end
            end
        end
    end
    table.sort(mine, function(a, b) return a.label:lower() .. a.id < b.label:lower() .. b.id end)
end
-- a mod's files are named from its folder, also from Lua files further in
local function readers()
    modLibrary.readModFile = function(_, rel)
        local bytes = D.read(PROJECT .. rel)
        return bytes and love.filesystem.newFileData(bytes, rel) or nil
    end
end

function V.weapon() return V.opts.weapon or doc and (V.KIT_WEAPON[doc.kitName] or V.KIT_WEAPON[doc.poseKit]) or "m1" end

-- ------------------------------------------------------------------ the views
local grid = { id = "all", name = "All poses" }
local views, view = { drawn, parts, posing, sets, grid }, parts
-- A soldier of drawings has no sheet to paint, unless some of his pieces or frames are pictures; and the other way round.
local function has(v)
    if v == drawn then return doc.data.drawing ~= nil end
    if v ~= parts then return true end
    if not doc.data.drawing then return doc.path ~= nil end
    for _, name in ipairs(doc.order) do if doc.kit.images[name] then return true end end
    for _, item in pairs(doc.items) do if item.picture then return true end end
    return false
end
local plugin = {} -- what the views may ask for
local form, opened, asked = nil, nil, nil

local cells = {}
function grid.open() cells.scroll = 0 end
function grid.draw(w, h)
    local r = { x = 0, y = 0, w = w, h = h }
    U.color("canvas")
    lg.rectangle("fill", 0, 0, w, h)
    local z = grid.zoom or 2
    local cell = U.px(56 * z)
    local names = {}
    for _, name in ipairs(doc:names()) do names[#names + 1] = name end
    -- three soldiers in a cell: the game's, ours, and ours over the game's
    U.grid(r, names, cells, cell, function(name, x, y)
        local wide = cells.wide / 3
        local ours, theirs = doc:image(name), V.gameImage(V.gameBody(doc.kitName, name))
        local scale = math.min(wide, cell) / 52
        for c = 1, 3 do
            lg.push()
            lg.translate(x + (c - 2) * wide, y)
            lg.scale(scale)
            if c ~= 2 and theirs then V.soldier(theirs, name, V.weapon()) end
            if c == 2 and ours then V.soldier(ours, name, V.weapon(), doc:pose(name) or {}) end
            if c == 3 and ours then
                lg.setColor(1, 1, 1, 0.55)
                lg.draw(ours, 0, 0, 0, 0.5, 0.5, ours:getWidth() / 2, ours:getHeight() / 2)
            end
            lg.pop()
        end
    end, posing.state.pose, 2.8)
end
function grid.first() end
function grid.mousepressed(x, y)
    local name = U.cell(cells, x, y)
    if name then plugin.go("poses", name) end
end
function grid.wheelmoved(dy)
    if U.held("ctrl") then grid.zoom = math.max(1, math.min(5, (grid.zoom or 2) + (dy > 0 and 0.5 or -0.5))) else U.scroll(cells, dy) end
end
function grid.hint() return "The game's soldier, ours, and ours over the game's. Click one to open its pose; Ctrl and the wheel change the size." end
function grid.side(p) posing.side(p) end
function grid.inspector(p) plugin.about(p) end

function plugin.go(id, name)
    for _, v in ipairs(views) do if v.id == id then view = v end end
    if not name then return end
    if id == "poses" then posing.show(name)
    elseif id == "drawing" then drawn.state.pose = name
    elseif id == "parts" then
        if doc.items["frame " .. name] then parts.paint(name) else parts.state.pose = name end
    end
end

-- ------------------------------------------------------------------ opening
local function stamp(d) -- what his files are like now
    if not d.path then return "" end
    local new = {}
    for _, folder in ipairs({ d.path, d.path .. "/frames" }) do
        for _, name in ipairs(love.filesystem.getDirectoryItems("project/" .. folder)) do
            local info = love.filesystem.getInfo("project/" .. folder .. "/" .. name)
            if info and info.type == "file" then new[#new + 1] = name .. " " .. tostring(info.modtime) .. " " .. tostring(info.size) end
        end
    end
    return table.concat(new, "\n")
end
local function get(id) for _, k in ipairs(mine) do if k.id == id then return k end end end

local function show(id, first)
    form = nil
    if not docs[id] then
        local k = get(id)
        local folder = k and k.folder
        local d, why
        if folder then d, why = D.folder(qm.project, folder, k.kit) else d = D.unit(id:match(" (.*)$"), itself) end
        if not d then
            qm.say(why)
            troubles[#troubles + 1] = { severity = "error", path = folder .. "/parts.lua", text = why }
            qm.problems(troubles)
            if not doc then return show("unit allied") end
            return
        end
        d.id, d.label, d.from = id, k and k.label or NAME[d.kitName] or d.kitName, k and k.from
        d.stamp = stamp(d)
        docs[id] = d
    end
    chosen = id
    if doc == docs[id] and not first then return end
    doc = docs[id]
    for _, v in ipairs(views) do v.open(doc) end
    if not doc:pose(posing.state.pose) then posing.show("idle") end
    for _, v in ipairs({ parts, drawn }) do if not doc:pose(v.state.pose) then v.state.pose = "idle" end end
    if first then
        view = first == "own" and sets or not doc.path and (view == sets and sets or posing) or doc.data.drawing and drawn or not doc.painted and not parts.state.target and sets or parts
    end
    if not has(view) then view = has(drawn) and drawn or doc.path and parts or posing end
end

local function reload(id, keep) -- keep: what isn't saved stays
    local status = V.load()
    readers()
    D.ready()
    for i, d in pairs(docs) do if not (keep and d.path and d:dirty()) then docs[i] = nil end end
    doc = nil
    local text = D.read(PROJECT .. "mod.json")
    local ok, mod = pcall(qm.json.decode, text or "")
    modId = ok and type(mod) == "table" and mod.id or qm.project:match("([^/]+)$")
    if not status:find("^loaded") then
        troubles[#troubles + 1] = { severity = "error", text = status }
        qm.problems(troubles)
        return
    end
    qm.problems(troubles)
    id = id or chosen
    show(id and (get(id) or id:find("^unit ") and (soldierKits[id:sub(6)] and id)) and id or mine[1] and mine[1].id or "unit allied")
end

function qm.on.open(kind, id, path)
    asked = function()
        if opened and opened.kind == kind and opened.id == id and doc and not form then return end
        opened = { kind = kind, id = id, path = path }
        if not soldierKits then reload("unit allied") end
        local folder = path and path:match("^(.*)/[^/]*$") or ""
        if kind == "sheet" or kind == "own" then
            if not get("folder " .. folder) then reload("folder " .. folder, true) end
            return show("folder " .. folder, kind)
        end
        if kind == "look" then for _, k in ipairs(mine) do if k.from == path then return show(k.id, "look") end end end
        show(chosen or "unit allied", kind)
    end
end
function qm.on.new() asked = function() if not doc then reload() end plugin.new() end end
function qm.on.undo() if doc then doc:undo() end end
function qm.on.redo() if doc then doc:redo() end end
function qm.on.save()
    for _, d in pairs(docs) do
        if d:dirty() then
            local ok, why = d:save()
            if not ok then return false, why end
        end
        d.stamp = stamp(d)
    end
    return true
end
function qm.on.drop() reload() end

-- What opens in another program: the drawing, the file with the layers of his sheet, or the sheet itself.
function plugin.file()
    if doc.data.drawing then return doc.path .. "/parts.svg" end
    local sheet = doc.path .. "/parts.png"
    return qm.layers_of and qm.layers_of(sheet) or sheet
end
-- Two buttons: open it, and pick the program for it. QM Engine asks for one by itself the first time.
function plugin.openers()
    local file, drawing = plugin.file(), doc.data.drawing
    local name, program = file:match("[^/]+$"), drawing and qm.drawer or not drawing and file:find("%.png$") and qm.painter or nil
    local text = program and " in " .. program or name:find("^parts%.[ps][nv]g$") and " in another program" or " " .. name
    return { "outside", (drawing and "Open" or "Paint") .. text, plugin.outside, tip = "Saves, and opens " .. name .. ". What is saved there shows here at once."
            .. (drawing and "" or " To keep layers, save it beside parts.png as parts.kra, parts.ora, parts.psd or parts.aseprite: parts.png is then made from that at each save.") },
        { "painter", "Other program...", function() qm.choose_painter(file) end, off = not qm.choose_painter, tip = "Which program it opens in" }
end

function plugin.outside()
    if doc:dirty() then
        local ok, why = doc:save()
        if not ok then return qm.say(why) end
    end
    doc.stamp = stamp(doc)
    qm.open_outside(plugin.file())
end

-- ------------------------------------------------------------------ what the game does with him: qm/soldiers.lua
local function entry(folder) for i, e in ipairs(entries) do if e.folder == folder then return e, i end end end
local function carries() -- the mod brings the engine itself
    return #find("msEngine.lua", "", {}) > 0
end
local function register() -- writes the list, and what makes the game read it
    qm.mkdir("qm")
    local lines, shares = {}, false
    for _, e in ipairs(entries) do
        lines[#lines + 1] = "    " .. D.lua(e) .. ","
        shares = shares or (e.share or 0) > 0
    end
    local ok, why = D.write(PROJECT .. LIST, table.concat({
        "-- This mod's soldiers for Modular Soldiers. QM Engine writes this list; it can be changed by hand too.",
        "-- { folder, look = \"allied\" }: how one of the game's units looks.",
        "-- { folder, name, unit, title, share }: a soldier of his own, drawn over one of the game's units. `share`",
        "-- percent of that unit's soldiers arrive as him.",
        "local soldiers = {", table.concat(lines, "\n"), "}",
        ("if modularSoldiers and modularSoldiers.load then modularSoldiers.load(%q, soldiers) end"):format(modId), "" }, "\n"))
    if not ok then return qm.say(why) end
    if not D.read(PROJECT .. "qm/soldiers.toml") then
        local id = modId:gsub("[^%w_%-]", "_")
        D.write(PROJECT .. "qm/soldiers.toml", ([==[
# Loads this mod's soldiers (soldiers.lua) after Modular Soldiers. Made by QM Engine.
[manifest]
version = "1.0.0"

[[patches]]
[patches.module]
id = "%s-soldiers"
source = "qm/soldiers.lua"
before = "main.lua"
name = "includes/mods/%s/soldiers"

[[patches]]
[patches.copy]
id = "%s-soldiers-start"
target = "main.lua"
position = "append"
payload = '''
require("includes/mods/%s/soldiers")
'''
]==]):format(id, id, id, id))
    end
    if not itself and not carries() then qm.need("modular-soldiers", ">=0.10.0") end
    qm.feature("mod_files") -- his files are read from a zipped mod too
    if shares then qm.feature("soldier_events") end
end
local function apply(fn) fn() register() end

function plugin.about(p)
    p:title(doc.label, doc.path and doc.path ~= doc.label and doc.path or nil)
    if doc.engine then p:text("A unit of Modular Soldiers. Its poses can be changed here; they go to script_poseEdits.lua.") return end
    if not doc.path then
        if doc.from then p:text("Made in " .. doc.from .. ", without a parts sheet of his own.") return end
        p:text("One of the game's units, as Modular Soldiers draws it.")
        p:buttons({ { "own", "Make a soldier from him", plugin.new, tip = "With a sheet to paint, poses and sets of his own" } })
        return
    end
    p:head("In the game")
    local e = entry(doc.path)
    if not e and doc.from then p:text("Set up in " .. doc.from .. ".") return end
    if not e then
        p:text("Nothing in this mod uses him yet.", "set")
        p:buttons({ { "use", "Put him in the game", function() form = { existing = doc.path, name = doc.path:match("([^/]+)$"), unit = NAME[doc.unit] and doc.unit or "axis", what = "own", share = 25 } end } })
        return
    end
    if e.look then p:text("Every soldier of this unit looks like him: " .. (NAME[e.look] or e.look) .. ".")
    else
        p:field("title", "Name", e.title or "", function(v) apply(function() e.title = v ~= "" and v or nil end) end, "Over his head in the game. Empty: he keeps the name the game gave him")
        p:number("share", "How many", e.share or 0, function(v) apply(function() e.share = v > 0 and v or nil end) end, { step = 5, low = 0, high = 100, unit = "%", tip = "Of the soldiers of the unit he is drawn over. 0: only where Lua asks for him" })
        p:text(("Out of the game's %s. In Lua he is %s."):format(NAME[e.tag or e.unit] or e.tag or e.unit, e.name))
    end
    p:buttons({ { "unuse", "Take him out of the game", function()
        apply(function() table.remove(entries, select(2, entry(doc.path))) end)
        doc.from = nil
    end, tip = "His files stay" } })
end

-- ------------------------------------------------------------------ a new soldier
function plugin.new() form = { name = "", unit = doc and NAME[doc.kitName] and doc.kitName or "axis", what = "own", from = "drawing", detail = "1", share = 25 } end
local function make()
    local title = form.name:gsub("^%s+", ""):gsub("%s+$", "")
    local word = title:lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
    if word == "" then form.wrong = "He needs a name with letters or digits." return end
    local folder = form.existing or "soldiers/" .. word
    if not form.existing then
        if love.filesystem.getInfo("project/" .. folder) then form.wrong = folder .. " is there already." return end
        if form.from == "drawing" then
            -- a plain man, drawn whole; his shoulders are where his own torso has them, whatever unit he is based on
            qm.mkdir(folder)
            for _, file in ipairs({ "parts.lua", "parts.png", "parts.svg" }) do
                local bytes = D.read(qm.own .. "/templates/live/" .. file)
                if not bytes then form.wrong = "Modular Soldiers' templates/live/" .. file .. " is missing." return end
                if file == "parts.lua" then
                    local at = soldierKits.axis.shoulders
                    bytes = bytes:gsub("^.-return {\n", function() return ([[
-- A drawn soldier for Modular Soldiers: parts.svg is what the engine draws, parts.png shows the same to older
-- ones. Each piece: { x, y, width, height, joint x, joint y [, next joint x, next joint y] }, where it lies on
-- the sheet and, inside that, the joint it hangs from (for limbs also the one it reaches to).
return {
  shoulders = { left = { %g, %g }, right = { %g, %g } },
]]):format(at.left[1], at.left[2], at.right[1], at.right[2]) end, 1):gsub('kit = "%w+"', ("kit = %q"):format(form.unit), 1)
                end
                local ok, why = D.write(PROJECT .. folder .. "/" .. file, bytes)
                if not ok then form.wrong = why return end
            end
        elseif form.from == "sheet" then
            local template = require("template")
            template.mkdir = qm.mkdir
            -- the template goes into a folder with the unit's name: here the soldier's own
            local ok, done, words = pcall(template.write, PROJECT .. "soldiers", form.unit, false, tonumber(form.detail), word)
            if not (ok and done) then form.wrong = tostring(ok and words or done) return end
        else
            qm.mkdir(folder .. "/frames")
            D.write(PROJECT .. folder .. "/poses.lua", ("-- His own poses and sets of frames, for Modular Soldiers. QM Engine writes this file; it can be\n-- written by hand too. Finished pictures for frames go in frames/, named after them.\nreturn {\n  kit = %q,\n}\n"):format(form.unit))
        end
    end
    if form.what ~= "none" and not itself then
        for _, e in ipairs(entries) do if form.what == "look" and e.look == form.unit then form.wrong = NAME[form.unit] .. " has a new look already: " .. e.folder return end end
        entries[#entries + 1] = form.what == "look" and { folder = folder, look = form.unit }
            or { folder = folder, name = (modId .. "_" .. word):gsub("[^%w_]", "_"), unit = form.unit, title = title, share = form.share > 0 and form.share or nil }
        register()
    end
    form = nil
    reload("folder " .. folder, true)
    show("folder " .. folder, "sheet")
    opened = { kind = doc.painted and "sheet" or "own", id = folder }
end

local function newPanel(p)
    local units = {}
    for _, u in ipairs(UNITS) do units[#units + 1] = u end
    if form.existing then p:title("Put him in the game", form.existing)
    else p:title("A new soldier") end
    p:field("name", "Name", form.name, function(v) form.name, form.wrong = v, nil end)
    if not itself then
        local list = { { "own", "A soldier of his own" }, { "look", "A new look for all of a unit" } }
        if not form.existing then list[3] = { "none", "Nothing yet, only his files" } end
        p:choice("what", "He is", form.what, list, function(v) form.what, form.wrong = v, nil end)
    end
    p:choice("unit", form.what == "look" and "Whose look" or "Based on", form.unit, units, function(v) form.unit, form.wrong = v, nil end, "Gives him his poses, his weapon's place, and any part you leave empty")
    if form.what == "own" and not itself then p:number("share", "How many", form.share, function(v) form.share = v end, { step = 5, low = 0, high = 100, unit = "%", tip = "Of that unit's soldiers arrive as him. 0: only where Lua asks for him" }) end
    if not form.existing then
        p:choice("from", "Drawn from", form.from, { { "drawing", "A drawing, changed in the editor" }, { "sheet", "A parts sheet, painted over" }, { "pictures", "Finished pictures, a frame each" } }, function(v) form.from = v end)
        if form.from == "drawing" then
            p:text("He begins as a plain man in tunic, helmet and boots. Change his shapes and colours in the Drawing view. He is drawn anew for every pose, so sleeves bend with his elbows and nothing gets blurred.")
        elseif form.from == "sheet" then
            p:choice("detail", "Size", form.detail, { { "1", "The game's own" }, { "2", "Twice as fine" } }, function(v) form.detail = v end)
            p:text("The sheet has each part of him in a box of its own, as Modular Soldiers draws it. What you paint shows in all his poses.")
        else p:text("Frames without a picture are the game's own. Start in Sets: pick a frame and draw a picture for it.") end
    end
    if form.wrong then p:text(form.wrong, "bad") end
    p:buttons({ { "make", form.existing and "Put him in" or "Make him", make, on = true }, { "cancel", "Cancel", function() form = nil end } })
end

-- ------------------------------------------------------------------ the panels
local PANELS, made = {}, {}
function PANELS.top(p)
    local row = {}
    for _, v in ipairs(views) do
        if has(v) or v == parts and not doc.data.drawing then row[#row + 1] = { "view " .. v.id, v.name, function() plugin.go(v.id) end, on = view == v, off = not has(v), tip = not has(v) and "He has no parts sheet in this mod" or nil } end
    end
    p:buttons(row)
    if view.top then p:line() view.top(p, plugin) end
end
function PANELS.side(p)
    local list = {}
    for _, k in ipairs(mine) do list[#list + 1] = { k.id, k.label .. (docs[k.id] and docs[k.id]:dirty() and " *" or "") } end
    for _, u in ipairs(UNITS) do if soldierKits[u[1]] then list[#list + 1] = { "unit " .. u[1], "The game's: " .. u[2] } end end
    p:choice("soldier", "", doc.id, list, function(v) show(v) opened = nil end, "Soldier")
    if not itself then p:buttons({ { "new", "New soldier", plugin.new } }) end
    view.side(p)
end
function PANELS.inspector(p)
    if form then return newPanel(p) end
    view.inspector(p, plugin)
    if view == sets then return end
    p:head("Shown")
    local now = V.view()
    local function flip(name) return function() V.set(name, not now[name]) end end
    p:check("gun", "Weapon", now.gun, flip("gun"))
    p:check("shadow", "Shadow", now.shadow, flip("shadow"))
    p:check("smooth", "Smooth, as in the game", now.smooth, flip("smooth"))
    local list, has, weapon = {}, false, V.weapon()
    for _, w in ipairs({ "m1", "m1Carbine", "tommy", "k98", "g33", "mp40", "stg44", "fg42", "mg42", "mas36" }) do list[#list + 1] = w has = has or w == weapon end
    if not has then list[#list + 1] = weapon end
    p:choice("weapon", "Weapon", weapon, list, function(v) V.opts.weapon = v end)
end

function qm.on.press(panel, id, button) if made[panel] then made[panel]:press(id, button) end end
function qm.on.set(panel, id, value) if made[panel] then made[panel]:set(id, value) end end
function qm.on.step(panel, id, n) if made[panel] then made[panel]:step(id, n) end end

-- ------------------------------------------------------------------ keys, mouse and loop
function love.keypressed(key)
    if not doc then return end
    if key == "escape" and form then form = nil return end
    local n = 0
    for _, v in ipairs(views) do if has(v) then n = n + 1 if key == tostring(n) then view = v return end end end
    if view.keypressed and view.keypressed(key, plugin) then return end
    if key == "r" and not U.held("ctrl") then
        for _, d in pairs(docs) do if d:dirty() then return end end
        reload()
    end
end
love.keyreleased, love.textinput = nil, nil
function love.mousepressed(x, y, button) if doc then view.mousepressed(x, y, button, plugin) end end
function love.mousemoved(x, y, dx, dy) if doc and view.mousemoved then view.mousemoved(x, y, dx, dy) end end
function love.mousereleased(x, y, button) if doc and view.mousereleased then view.mousereleased(x, y, button) end end
function love.wheelmoved(_, dy)
    local x, y = love.mouse.getPosition()
    if doc then view.wheelmoved(dy, x, y) end
end

local next_look, next_stamp = 0, 0
local empty = 0
function love.update(dt)
    if not doc and empty then -- opened with nothing to show: his first soldier, or one of the game's to look at
        empty = empty + dt
        if empty > 0.4 and not asked then empty, asked = nil, reload end
    end
    if asked then
        local go = asked
        asked = nil
        go()
    end
    if not doc then return end
    if view.update then view.update(dt) end
    doc:work(view.first(), 0.006)
    if doc.trouble then qm.say(doc.trouble) doc.trouble = nil end
    next_look, next_stamp = next_look - dt, next_stamp - dt
    if next_look > 0 then return end
    next_look = 0.08
    for _, name in ipairs({ "top", "side", "inspector" }) do
        made[name] = U.rows()
        PANELS[name](made[name])
        qm.panel(name, made[name].list)
    end
    local dirty = false
    for _, d in pairs(docs) do dirty = dirty or d:dirty() end
    local text, tone = view.hint()
    qm.state({ title = doc.label, open = opened and { kind = opened.kind, id = opened.id } or nil, dirty = dirty, undo = #doc.steps > 0, redo = #doc.later > 0, hint = form and "" or text, tone = tone })
    -- a sheet that is painted in another program shows at every save
    if next_stamp > 0 then return end
    next_stamp = 0.7
    -- pictures whose file with layers was saved since are made anew; a drawn man has no sheet that counts
    for _, folder in ipairs(doc.path and qm.renew_pictures and { doc.path .. "/frames", not doc.data.drawing and doc.path or nil } or {}) do
        for _, r in ipairs(qm.renew_pictures(folder, folder == doc.path and "parts" or nil)) do
            if r.wrong then qm.say(r.from .. " can't be used: " .. r.wrong .. ".")
            elseif r.note then qm.say(r.png .. " was made from " .. r.from .. ", but " .. r.note .. ".")
            elseif r.was and (r.was[1] ~= r.size[1] or r.was[2] ~= r.size[2]) then
                qm.say(("%s is %d x %d now and was %d x %d. The boxes in parts.lua count from the upper left corner."):format(r.png, r.size[1], r.size[2], r.was[1], r.was[2]))
            end
        end
    end
    local now = stamp(doc)
    if now ~= doc.stamp then
        if doc:dirty() then
            if doc.told ~= now then doc.told = now qm.say(doc.path .. " was changed outside QM Engine. Saving here overwrites that; undo what you changed to see it.") end
            return
        end
        local piece, open, id = parts.state.piece, drawn.state.piece, doc.id
        docs[id] = nil
        show(id)
        if doc.items[piece] then parts.state.piece = piece end
        if doc.data.drawing and doc.data.drawing.pieces[open] then drawn.state.piece = open end
    end
end
function love.draw()
    if not doc then return end
    view.draw(lg.getDimensions())
    lg.setColor(1, 1, 1)
end
