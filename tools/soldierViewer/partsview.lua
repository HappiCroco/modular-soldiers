-- =============================================================================
-- PARTS: the sheet with all of a soldier's pieces, painted in place, beside the man
-- they make. What is painted shows on him and in all his poses at once.
-- =============================================================================
local U, V = require("ui"), nil
local B = require("beside")
local lg = love.graphics
local M = { id = "parts", name = "Parts" }

local TOOLS = {
    { "move", "Select", "Pick a piece, move and size its box, drag its joints (V)", "v" },
    { "pencil", "Pencil", "Hard pixels (B)", "b" },
    { "brush", "Brush", "Soft edge (N)", "n" },
    { "erase", "Eraser", "Makes see-through (E)", "e" },
    { "fill", "Fill", "Fills an area of one colour (G)", "g" },
    { "shade", "Darker", "Darkens what is there (D)", "d" },
    { "light", "Lighter", "Lightens what is there (L)", "l" },
    { "pick", "Pick colour", "Takes the colour under the mouse (I, or hold Alt with any tool)", "i" },
}
local GROUPS = {
    { "Head and body", "head", "torso", "torsoCrouch", "torsoProne", "dead" },
    { "Arms", "upperArmLeft", "forearmLeft", "upperArmRight", "forearmRight" },
    { "Legs, lying down", "thighLeft", "shinLeft", "thighRight", "shinRight", "bootDown", "bootSide" },
    { "Hands", "handFist", "handOpen", "handGrip" },
    { "Fallen, from the front", "deadHead", "deadChest", "deadHips", "deadUpperArmLeft", "deadForearmLeft", "deadUpperArmRight", "deadForearmRight",
        "deadThighLeft", "deadShinLeft", "deadThighRight", "deadShinRight", "deadBootLeft", "deadBootRight", "deadFist", "deadPalm" },
}
local LABEL = { head = "Head", torso = "Torso, upright", torsoCrouch = "Torso, hunched", torsoProne = "Torso, lying flat", dead = "Body on the ground",
    upperArmLeft = "Left upper arm", forearmLeft = "Left forearm", upperArmRight = "Right upper arm", forearmRight = "Right forearm",
    thighLeft = "Left thigh", shinLeft = "Left shin", thighRight = "Right thigh", shinRight = "Right shin", bootDown = "Boot, toe down", bootSide = "Boot, on its side",
    handFist = "Fist", handOpen = "Open hand", handGrip = "Gripping hand",
    deadHead = "Fallen: head", deadChest = "Fallen: chest", deadHips = "Fallen: hips", deadUpperArmLeft = "Fallen: left upper arm", deadForearmLeft = "Fallen: left forearm",
    deadUpperArmRight = "Fallen: right upper arm", deadForearmRight = "Fallen: right forearm", deadThighLeft = "Fallen: left thigh", deadShinLeft = "Fallen: left shin",
    deadThighRight = "Fallen: right thigh", deadShinRight = "Fallen: right shin", deadBootLeft = "Fallen: left boot", deadBootRight = "Fallen: right boot",
    deadFist = "Fallen: closed hand", deadPalm = "Fallen: open hand" }
-- What he holds in some poses (script_props.lua)
local ITEMS = { mortar = "Mortar", shell = "Mortar shell", bazooka = "Bazooka", bazookaFired = "Bazooka, fired", panzerfaust = "Panzerfaust", panzerfaustFired = "Panzerfaust, fired", faust = "Panzerfaust, short",
    flareTube = "Flare", flarePistol = "Flare pistol", flarePistolUp = "Flare pistol, pointed up", paper = "Paper", map = "Map", handset = "Radio handset", radio = "Radio",
    wire = "Wire", binoculars = "Binoculars", pistol = "Pistol", knife = "Knife" }
local function label(name)
    if LABEL[name] or ITEMS[name] then return LABEL[name] or ITEMS[name] end
    return "Hand: " .. name:gsub("^hand", ""):gsub("(%l)(%u)", "%1 %2"):lower()
end

-- Kept between soldiers
local s = { tool = "pencil", size = 2, strength = 100, color = { 0.35, 0.36, 0.25 }, sym = false, keep = false, split = 0.55, pose = "idle" }
M.state = s
local sheet = U.camera(0.5, 40)
local doc, stroke, drag, colours

function M.use(viewer) V = viewer B.use(viewer) end
function M.open(d)
    doc, stroke, drag, colours = d, nil, nil, nil
    sheet.free = false
    B.open(d)
    s.piece, s.target, s.hover = nil, nil, nil
    if not d.painted then
        for _, item in pairs(d.items) do if item.picture and (not s.target or item.name < s.target) then s.target = item.name end end
    end
end
-- Paints one of his finished pictures.
function M.paint(name) s.target, s.piece, sheet.free, s.pose, colours = name, nil, false, name, nil end

-- ------------------------------------------------------------------ what is on the left
local function item() -- the one that is painted on: its key, and its box
    if s.target then
        local it = doc.items["frame " .. s.target]
        if it then return "frame " .. s.target, { 0, 0, it.image:getWidth(), it.image:getHeight() }, it, it.detail end
        s.target = nil
    end
    local it = s.piece and doc.items[s.piece]
    if it then return s.piece, doc.data.boxes[s.piece], it, doc.detail end
end
local function boxAt(x, y)
    if s.target then local k, b = item() return b and x >= 0 and y >= 0 and x < b[3] and y < b[4] and k or nil end
    for _, name in ipairs(doc.order) do
        local b = doc.data.boxes[name]
        if x >= b[1] and y >= b[2] and x < b[1] + b[3] and y < b[2] + b[4] then return name end
    end
end
local function choose(name)
    if name ~= s.piece then s.piece, colours = name, nil end
end
local function shows(name) -- brings a piece into view
    local b = doc.data.boxes[name]
    if b and sheet.r then sheet:show(b[1] - 10, b[2] - 10, b[3] + 20, b[4] + 20) sheet.free = true end
end

local function gather() -- the colours used in what is painted on, the commonest first
    local _, _, it = item()
    colours = {}
    local count, list = {}, {}
    local function look(pixels, every)
        for y = 0, pixels:getHeight() - 1, every do
            for x = 0, pixels:getWidth() - 1, every do
                local r, g, b, a = pixels:getPixel(x, y)
                if a > 0.9 then
                    local k = math.floor(r * 31) * 1024 + math.floor(g * 31) * 32 + math.floor(b * 31)
                    if not count[k] then count[k] = { n = 0, r, g, b } list[#list + 1] = count[k] end
                    count[k].n = count[k].n + 1
                end
            end
        end
    end
    if it then look(it.pixels, 1) else for _, name in ipairs(doc.order) do look(doc.items[name].pixels, 2) end end
    table.sort(list, function(a, b) return a.n > b.n end)
    for _, c in ipairs(list) do
        local near = false
        for _, o in ipairs(colours) do near = near or math.abs(c[1] - o[1]) + math.abs(c[2] - o[2]) + math.abs(c[3] - o[3]) < 0.09 end
        if not near then colours[#colours + 1] = c end
        if #colours == 28 then break end
    end
    table.sort(colours, function(a, b) return a[1] + a[2] + a[3] < b[1] + b[2] + b[3] end)
end

-- ------------------------------------------------------------------ painting
local function blend(tool, r, g, b, a, c)
    if tool == "erase" then return r, g, b, a * (1 - c) end
    if tool == "shade" then local f = 1 - 0.35 * c return r * f, g * f, b * f, a end
    if tool == "light" then local f = 0.3 * c return r + (1 - r) * f, g + (1 - g) * f, b + (1 - b) * f, a end
    local q = s.color
    if s.keep then
        if a == 0 then return r, g, b, a end
        return q[1] * c + r * (1 - c), q[2] * c + g * (1 - c), q[3] * c + b * (1 - c), a
    end
    local n = c + a * (1 - c)
    if n <= 0 then return r, g, b, a end
    local k = a * (1 - c)
    return (q[1] * c + r * k) / n, (q[2] * c + g * k) / n, (q[3] * c + b * k) / n, n
end
local function put(x, y, c)
    local w, h = stroke.w, stroke.h
    if x < 0 or y < 0 or x >= w or y >= h then return end
    c = c * s.strength / 100
    local i = y * w + x
    if c <= (stroke.cover[i] or 0) then return end
    stroke.cover[i] = c
    local r, g, b, a = stroke.before:getPixel(x, y)
    stroke.item.pixels:setPixel(x, y, blend(stroke.tool, r, g, b, a, c))
    stroke.any = true
end
local function dab(x, y)
    local size = s.size
    local soft = stroke.tool == "brush" or stroke.tool == "shade" or stroke.tool == "light"
    local r = size / 2
    -- a hard tip of even size sits between pixels
    local cx, cy = x, y
    if not soft then cx, cy = math.floor(x - r + 0.5) + r, math.floor(y - r + 0.5) + r end
    for py = math.floor(cy - r), math.ceil(cy + r) do
        for px = math.floor(cx - r), math.ceil(cx + r) do
            local d = math.sqrt((px + 0.5 - cx) ^ 2 + (py + 0.5 - cy) ^ 2)
            local c = soft and math.max(0, math.min(1, (r - d) / math.max(0.7, r * 0.6) + 0.35)) or ((d <= r - 0.05 or size < 2.5 and math.abs(px + 0.5 - cx) < r and math.abs(py + 0.5 - cy) < r) and 1 or 0)
            if c > 0 then
                put(px, py, c)
                if stroke.mid then put(math.floor(2 * stroke.mid - 1 - px + 0.5), py, c) end
            end
        end
    end
end
local function to(x, y) -- the pixel under a place on the sheet
    local b, d = stroke.box, stroke.detail
    return (x - b[1]) * d, (y - b[2]) * d
end
local function flood(x, y)
    x, y = math.floor(x), math.floor(y)
    local w, h, src = stroke.w, stroke.h, stroke.before
    if x < 0 or y < 0 or x >= w or y >= h then return end
    local r, g, b, a = src:getPixel(x, y)
    local seen, list = { [y * w + x] = true }, { x, y }
    while #list > 0 do
        local py, px = table.remove(list), table.remove(list)
        put(px, py, 1)
        for i = 1, 4 do
            local qx, qy = px + (i == 1 and 1 or i == 2 and -1 or 0), py + (i == 3 and 1 or i == 4 and -1 or 0)
            local k = qy * w + qx
            if qx >= 0 and qy >= 0 and qx < w and qy < h and not seen[k] then
                seen[k] = true
                local r2, g2, b2, a2 = src:getPixel(qx, qy)
                if math.abs(a - a2) < 0.2 and (a < 0.05 or math.abs(r - r2) + math.abs(g - g2) + math.abs(b - b2) < 0.14) then list[#list + 1] = qx list[#list + 1] = qy end
            end
        end
    end
end
local function begin(x, y, tool)
    local key, box, it, detail = item()
    if not it then return end
    stroke = { key = key, box = box, item = it, detail = detail, tool = tool, before = it.pixels:clone(), cover = {}, w = it.pixels:getWidth(), h = it.pixels:getHeight() }
    if s.sym then stroke.mid = (box[5] or box[3] / 2) * detail end
    stroke.x, stroke.y = to(x, y)
    if tool == "fill" then flood(stroke.x, stroke.y) else dab(stroke.x, stroke.y) end
    if stroke.any then doc:touch(key) end
end
local function on(x, y)
    x, y = to(x, y)
    local dx, dy = x - stroke.x, y - stroke.y
    local far = math.sqrt(dx * dx + dy * dy)
    local step = math.max(0.5, s.size / 5)
    if far < step then return end
    for i = 1, math.floor(far / step) do dab(stroke.x + dx * i * step / far, stroke.y + dy * i * step / far) end
    stroke.x, stroke.y = x, y
    doc:touch(stroke.key)
end
local function finish()
    if stroke.any then doc:painted_over({ { name = stroke.key, before = stroke.before } }) end
    stroke, colours = nil, nil
end
local function pick(x, y)
    local key = boxAt(x, y)
    local it = key and doc.items[key]
    if not it then return end
    local b, d = s.target and { 0, 0 } or doc.data.boxes[key], it.piece and doc.detail or it.detail
    local px, py = math.floor((x - b[1]) * d), math.floor((y - b[2]) * d)
    if px >= it.pixels:getWidth() or py >= it.pixels:getHeight() then return end
    local r, g, bl, a = it.pixels:getPixel(px, py)
    if a > 0.05 then s.color = { r, g, bl } end
end

-- ------------------------------------------------------------------ whole pieces
local function replace(name, pixels)
    local it = doc.items[name]
    local before = it.pixels:clone()
    it.pixels:paste(pixels, 0, 0, 0, 0, pixels:getDimensions())
    doc:touch(name)
    doc:painted_over({ { name = name, before = before } })
    colours = nil
end
local function other(name)
    local o = name:find("Left$") and name:gsub("Left$", "Right") or name:find("Right$") and name:gsub("Right$", "Left")
    return o and doc.items[o] and o or nil
end
local function across(name, target)
    local from, to_ = doc.data.boxes[name], doc.data.boxes[target]
    local src, d = doc.items[name].pixels, doc.detail
    local out = love.image.newImageData(doc.items[target].pixels:getDimensions())
    out:mapPixel(function(x, y)
        local sx = math.floor((from[5] - (x + 0.5) / d + to_[5]) * d)
        local sy = math.floor((from[6] + (y + 0.5) / d - to_[6]) * d)
        if sx < 0 or sy < 0 or sx >= src:getWidth() or sy >= src:getHeight() then return 0, 0, 0, 0 end
        return src:getPixel(sx, sy)
    end)
    replace(target, out)
end
local function template(name)
    local pixels, ax, ay = require("template").piece(doc.unit, name, doc.detail)
    if not pixels then return end
    local b, it = doc.data.boxes[name], doc.items[name]
    local out = love.image.newImageData(it.pixels:getDimensions())
    local x, y = math.floor((b[5] - ax) * doc.detail + 0.5), math.floor((b[6] - ay) * doc.detail + 0.5)
    out:paste(pixels, math.max(0, x), math.max(0, y), math.max(0, -x), math.max(0, -y), pixels:getDimensions())
    replace(name, out)
end

-- ------------------------------------------------------------------ drawing
local function grips() -- what can be dragged with Select: joints and the box's edges
    local b = s.piece and not s.target and doc.data.boxes[s.piece]
    if not b or doc.items[s.piece].alone then return {} end
    local x, y, w, h = b[1], b[2], b[3], b[4]
    local out = { { "joint", x + b[5], y + b[6] } }
    if b[7] then out[2] = { "far", x + b[7], y + b[8] } end
    for _, e in ipairs({ { "l", x, y + h / 2 }, { "r", x + w, y + h / 2 }, { "t", x + w / 2, y }, { "b", x + w / 2, y + h } }) do out[#out + 1] = e end
    return out
end
local function drawSheet(r)
    sheet.r = r
    if not sheet.free then
        local _, b = item()
        if s.target and b then sheet:show(0, 0, b[3], b[4])
        elseif doc.back then
            local w, h = doc.back:getDimensions()
            sheet.z = math.max(0.5, r.w / w * 0.98)
            sheet.x, sheet.y = w / 2, r.h / sheet.z / 2
            if h * sheet.z < r.h then sheet.y = h / 2 end
        end
    end
    lg.setScissor(r.x, r.y, r.w, r.h)
    U.squares(r)
    sheet:push()
    lg.setColor(1, 1, 1)
    if s.target then
        local _, _, it = item()
        if it then lg.draw(it.image, 0, 0) end
    else
        if doc.back then lg.draw(doc.back, 0, 0) end
        for _, name in ipairs(doc.order) do lg.draw(doc.items[name].image, doc.data.boxes[name][1], doc.data.boxes[name][2]) end
    end
    lg.pop()
    local function frame(name, colour, a, thick)
        local b = s.target and { 0, 0, select(2, item())[3], select(2, item())[4] } or doc.data.boxes[name]
        local x, y = sheet:to(b[1], b[2])
        U.color(colour, a)
        lg.setLineWidth(thick)
        lg.rectangle("line", x - thick / 2, y - thick / 2, b[3] * sheet.z + thick, b[4] * sheet.z + thick)
        lg.setLineWidth(1)
    end
    if s.target then if item() then frame(nil, "info", 0.9, 1) end
    else
        for _, name in ipairs(doc.order) do if name ~= s.piece then frame(name, "border", s.hover == name and 1 or 0.35, 1) end end
        if s.piece then frame(s.piece, "info", 1, 2) end
        for i, g in ipairs(grips()) do
            local x, y = sheet:to(g[2], g[3])
            if #g[1] > 1 then
                lg.setColor(0, 0, 0, 0.7)
                lg.setLineWidth(3)
                lg.line(x - 6, y, x + 6, y) lg.line(x, y - 6, x, y + 6)
                lg.setLineWidth(1)
                lg.setColor(i == 1 and { 1, 0.3, 0.3 } or { 1, 0.75, 0.2 })
                lg.line(x - 6, y, x + 6, y) lg.line(x, y - 6, x, y + 6)
            elseif s.tool == "move" then U.color("info") lg.rectangle("fill", x - 3, y - 3, 7, 7) end
        end
    end
    -- the tip of the tool
    local mx, my = love.mouse.getPosition()
    if U.inside(r, mx, my) and s.tool ~= "move" and s.tool ~= "pick" and s.tool ~= "fill" and not U.held("alt") then
        local _, _, _, detail = item()
        lg.setColor(0, 0, 0, 0.8)
        lg.circle("line", mx, my, s.size / 2 / (detail or doc.detail or 1) * sheet.z + 1)
        lg.setColor(1, 1, 1, 0.9)
        lg.circle("line", mx, my, s.size / 2 / (detail or doc.detail or 1) * sheet.z)
    end
    lg.setScissor()
end

local strip
local function drawColours(r)
    if not colours then gather() end
    strip = { r = r, n = #colours }
    U.color("panel")
    lg.rectangle("fill", r.x, r.y, r.w, r.h)
    strip.w = math.min(r.h, r.w / math.max(1, #colours))
    for i, c in ipairs(colours) do
        lg.setColor(c[1], c[2], c[3])
        lg.rectangle("fill", r.x + (i - 1) * strip.w + 1, r.y + 2, strip.w - 2, r.h - 4)
    end
end

local rects = {}
local function lit() return not s.target and not stroke and (s.over or s.hover or s.tool == "move" and s.piece) or nil end
function M.draw(w, h)
    local bar = U.px(5)
    if not doc.painted and not s.target then
        rects = { man = { x = 0, y = 0, w = w, h = h } }
        B.man(rects.man, s.pose, lit())
        return
    end
    local left = math.floor(w * s.split)
    local swatches = U.px(22)
    rects.sheet = { x = 0, y = 0, w = left, h = h - swatches }
    rects.colours = { x = 0, y = h - swatches, w = left, h = swatches }
    rects.bar = { x = left, y = 0, w = bar, h = h }
    local rw = w - left - bar
    local high = math.floor(math.min(rw, h * 0.55))
    rects.man = { x = left + bar, y = 0, w = rw, h = high }
    rects.grid = { x = left + bar, y = high + 1, w = rw, h = h - high - 1 }
    drawSheet(rects.sheet)
    drawColours(rects.colours)
    U.color("border")
    lg.rectangle("fill", rects.bar.x, 0, bar, h)
    B.man(rects.man, s.pose, lit())
    B.poses(rects.grid, s.pose)
end
function M.first() return s.pose end

-- ------------------------------------------------------------------ the mouse
function M.mousepressed(x, y, button)
    if U.inside(rects.bar, x, y) then drag = { kind = "split" } return end
    if rects.grid and U.inside(rects.grid, x, y) then
        local name = B.cell(x, y)
        if name then s.pose = name end
        return
    end
    if U.inside(rects.man, x, y) then
        if button > 1 then drag = { kind = "pan", cam = B.cam } return end
        local name = B.at(s.pose, x, y)
        if name and doc.data.boxes[name] then s.target = nil choose(name) shows(name) end
        return
    end
    if U.inside(rects.colours, x, y) then
        local c = colours and colours[math.floor((x - rects.colours.x) / strip.w) + 1]
        if c then s.color = { c[1], c[2], c[3] } end
        return
    end
    if not U.inside(rects.sheet, x, y) then return end
    if button > 1 or love.keyboard.isDown("space") then drag = { kind = "pan", cam = sheet } return end
    local ux, uy = sheet:from(x, y)
    if s.tool == "pick" or U.held("alt") then pick(ux, uy) return end
    if s.tool == "move" then
        for _, g in ipairs(grips()) do
            local gx, gy = sheet:to(g[2], g[3])
            if math.abs(gx - x) < 8 and math.abs(gy - y) < 8 then drag = { kind = g[1] } return end
        end
        local name = boxAt(ux, uy)
        if s.target then return end
        choose(name)
        if name and not doc.items[name].alone then
            local b = doc.data.boxes[name]
            drag = { kind = "box", dx = ux - b[1], dy = uy - b[2], x = x, y = y }
        end
        return
    end
    local key = boxAt(ux, uy)
    if not key then return end
    if not s.target then choose(key) end
    begin(ux, uy, s.tool)
end
function M.mousemoved(x, y, dx, dy)
    if stroke then return on(sheet:from(x, y)) end
    if drag then
        if drag.kind == "split" then s.split = math.max(0.25, math.min(0.8, x / lg.getWidth())) return end
        if drag.kind == "pan" then return drag.cam:pan(dx, dy) end
        local ux, uy = sheet:from(x, y)
        local name = s.piece
        local b = doc.data.boxes[name]
        if drag.kind == "joint" or drag.kind == "far" then
            local i = drag.kind == "far" and 7 or 5
            doc:edit(function(d)
                d.boxes[name][i], d.boxes[name][i + 1] = math.floor((ux - b[1]) * 2 + 0.5) / 2, math.floor((uy - b[2]) * 2 + 0.5) / 2
            end, "drag " .. drag.kind .. name)
            doc.cuts = doc.cuts or {}
            doc.cuts[name] = true
            return
        end
        local x1, y1, x2, y2 = b[1], b[2], b[1] + b[3], b[2] + b[4]
        local ok, wall
        if drag.kind == "box" then
            if not drag.going and math.abs(x - drag.x) + math.abs(y - drag.y) < 6 then return end
            drag.going = true
            ok, wall = doc:setBox(name, ux - drag.dx, uy - drag.dy, b[3], b[4], true)
        else
            if drag.kind == "l" then x1 = math.min(ux, x2 - 8) elseif drag.kind == "r" then x2 = ux elseif drag.kind == "t" then y1 = math.min(uy, y2 - 8) else y2 = uy end
            x1, y1 = math.max(0, math.floor(x1 + 0.5)), math.max(0, math.floor(y1 + 0.5))
            ok, wall = doc:setBox(name, x1, y1, x2 - x1, y2 - y1)
        end
        M.message = not ok and wall and label(wall) .. " is in the way." or nil
        return
    end
    s.hover, s.over = nil, nil
    if U.inside(rects.sheet, x, y) and not s.target then s.hover = boxAt(sheet:from(x, y))
    elseif U.inside(rects.man, x, y) and doc.painted then
        s.over = B.at(s.pose, x, y)
    end
end
function M.mousereleased()
    if stroke then finish() end
    drag, M.message = nil, nil
end
function M.wheelmoved(dy, x, y)
    if rects.grid and U.inside(rects.grid, x, y) then return B.scroll(dy) end
    if U.inside(rects.man, x, y) then return B.cam:wheel(x, y, dy) end
    if rects.sheet and U.inside(rects.sheet, x, y) then
        if U.held("shift") then sheet:pan(0, dy * 60) else sheet:wheel(x, y, dy) end
    end
end
function M.keypressed(key)
    for _, t in ipairs(TOOLS) do if t[4] == key then s.tool = t[1] return true end end
    if key == "[" then s.size = math.max(1, s.size - (s.size > 8 and 2 or 1)) return true end
    if key == "]" then s.size = math.min(64, s.size + (s.size >= 8 and 2 or 1)) return true end
    if key == "x" then s.sym = not s.sym return true end
    if key == "home" or key == "0" then sheet.free, B.cam.free = false, false return true end
    if key == "escape" and (s.piece or s.target and doc.painted) then s.piece, s.target, sheet.free = nil, nil, false colours = nil return true end
    local name = B.step(key, s.pose)
    if name then s.pose = name return true end
end

-- ------------------------------------------------------------------ panels
function M.top(p)
    if doc.locked or doc.engine or not (doc.painted or s.target) then return end
    local row = {}
    for i, t in ipairs(TOOLS) do row[i] = { "tool " .. t[1], t[2], function() s.tool = t[1] end, on = s.tool == t[1], tip = t[3] } end
    p:buttons(row)
    p:color("colour", "Colour", U.hex(s.color), function(v) s.color = U.rgb(v) or s.color end)
    p:number("size", "Size", s.size, function(v) s.size = v end, { step = 1, low = 1, high = 64, tip = "[ and ]" })
    p:number("strength", "Strength", s.strength, function(v) s.strength = v end, { step = 5, low = 5, high = 100, unit = "%" })
    p:check("sym", "Both halves", s.sym, function(v) s.sym = v end, "Paints the other half of the piece too, mirrored at its joint (X)")
    p:check("keep", "Keep the outline", s.keep, function(v) s.keep = v end, "Paints only where something is already")
end

function M.side(p)
    if doc.painted then
        local done = {}
        local function one(name)
            done[name] = true
            if doc.items[name] then
                p:item("piece " .. name, label(name), s.piece == name and not s.target, function()
                    s.target = nil
                    choose(name)
                    shows(name)
                end, { right = not doc.kit.images[name] and "empty" or nil, dim = not doc.kit.images[name], tip = not doc.kit.images[name] and "Nothing is painted here, so Modular Soldiers draws this part" or nil })
            end
        end
        for _, g in ipairs(GROUPS) do
            local any = false
            for i = 2, #g do any = any or doc.items[g[i]] ~= nil end
            if any then p:head(g[1]) end
            for i = 2, #g do one(g[i]) end
        end
        local more = {}
        for _, name in ipairs(doc.order) do if not done[name] then more[#more + 1] = name end end
        table.sort(more)
        if #more > 0 then p:head("Hands of single poses") end
        for _, name in ipairs(more) do one(name) end
    end
    local pictures = {}
    for _, it in pairs(doc.items) do if it.picture then pictures[#pictures + 1] = it.name end end
    table.sort(pictures)
    if #pictures > 0 then p:head("Finished pictures") end
    for _, name in ipairs(pictures) do p:item("picture " .. name, name, s.target == name, function() M.paint(name) end) end
end

local function used(name)
    local n, first = 0, nil
    for _, state in ipairs(soldierPoses.ORDER) do
        local pose = soldierPoses.get(state, doc.poseKit)
        pose = pose and doc:pose(state)
        pose = pose and (pose.flipY or pose)
        if pose then
            local fallen = soldierRig.isFallen(doc.kit, pose)
            local hit = name == "dead" and pose.dead and not fallen or name:find("^dead%u") and fallen or not pose.dead and pose.helmet and (name == "head"
                or name == "torsoProne" and pose.legs or name == "torsoCrouch" and pose.gear and not pose.legs or name == "torso" and not pose.gear and not pose.legs
                or name:find("Arm") and true or name:find("forearm") and true or (name:find("thigh") or name:find("shin") or name:find("boot")) and pose.legs)
            for _, side in ipairs({ "left", "right" }) do
                local own = doc.kit.joined and pose[side] and pose[side].grip and pose[side].grip.hand
                hit = hit or name:find("^hand") and pose[side] and (fallen or not pose.dead) and (doc.kit.images[own] and own or soldierRig.handPiece(pose[side], doc.kit.images)) == name
            end
            for _, p in ipairs(ITEMS[name] and pose.props or {}) do
                hit = hit or p[1] .. (p.fired and p[1] == "panzerfaust" and "Fired" or p.bore and "Up" or "") == name and (not p.kit or p.kit == doc.poseKit or p.kit == soldierPoses.FAMILY[doc.poseKit])
            end
            if hit then n, first = n + 1, first or state end
        end
    end
    return n, first
end

function M.inspector(p, plugin)
    local key, box, it = item()
    if s.target and it then
        p:title(s.target, "finished picture")
        p:text("Shown whole for this frame, in place of a man put together from pieces.")
        p:buttons({ { "drop", "Throw the picture away", function() local name = s.target s.target = nil doc:picture(name) end } })
        return
    end
    if it then
        p:title(label(key), key)
        local n, first = used(key)
        p:text(n == 0 and "No pose of his uses it." or ("In %d of his poses"):format(n))
        local row = {}
        if first then row[1] = { "see", "Show one", function() s.pose = first end } end
        if other(key) then row[#row + 1] = { "across", "Copy to the other side", function() across(key, other(key)) end, tip = "Mirrored, over what is there" } end
        if #row > 0 then p:buttons(row) end
        p:buttons({ { "clear", "Clear", function() replace(key, love.image.newImageData(it.pixels:getDimensions())) end, tip = "An empty box is drawn by Modular Soldiers" },
            { "template", "Put the template back", function() template(key) end } })
        p:head("Joints")
        local function joint(i, name, tip)
            for axis = 0, 1 do
                p:number("joint" .. (i + axis), name .. (axis == 0 and " x" or " y"), box[i + axis], function(v)
                    doc:edit(function(d) d.boxes[key][i + axis] = v end, "joint " .. key .. i)
                    doc.cuts = doc.cuts or {}
                    doc.cuts[key] = true
                end, { tip = tip })
            end
        end
        joint(5, box[7] and "Upper" or "Hangs at", "The point of the piece that sits on the joint")
        if box[7] then joint(7, "Lower", "Where the next piece is joined") end
        if not it.alone then
            p:head("Box on the sheet")
            local function side(i, name) p:number("box" .. i, name, box[i], function(v)
                local b = { box[1], box[2], box[3], box[4] }
                b[i] = v
                local ok, wall = doc:setBox(key, b[1], b[2], b[3], b[4], i < 3)
                if not ok and wall then qm.say(label(wall) .. " is in the way.") end
            end, { step = 1, low = 0 }) end
            side(1, "Box x") side(2, "Box y") side(3, "Width") side(4, "Height")
        else p:text(key .. ".png is a file of its own, and its box is the size of that picture.") end
        p:line()
        p:buttons({ plugin.openers() })
        return
    end
    plugin.about(p)
    if not doc.painted then return end
    M.together(p)
    p:head("Files")
    p:text(("%s/parts.png, %s"):format(doc.path, doc.detail == 1 and "at the game's own size" or doc.detail .. " times as fine as the game's"))
    p:buttons({ plugin.openers() })
    p:buttons({ { "finer", "Make it twice as fine", function() doc:finer() colours = nil end, off = doc.detail > 2, tip = "Every pixel becomes four, for finer painting. Undo starts afresh from there." } })
end

-- What parts.lua says beside the pieces: also in the Drawing view
function M.together(p)
    local data = doc.data
    p:head("How he is put together")
    p:check("joined", "Arms joined to the body", data.joined, function(v) doc:edit(function(d) d.joined = v or false end) end, "Sleeves grow out of the torso and the elbows find their own place")
    if data.joined then p:check("pads", "Shoulder pads", data.pads, function(v) doc:edit(function(d) d.pads = v or false end) end, "For armour: the upper arms lie over the torso") end
    if data.joined then
        p:number("line", "Outline", data.line or 1.5, function(v) doc:edit(function(d) d.line = v end, "line") end, { step = 0.1, low = 0.5, high = 4, changed = data.line ~= nil, clear = function() doc:edit(function(d) d.line = nil end) end })
        p:check("items", "Holds the ready-made mortar, launchers and the like", data.items ~= false, function(v) doc:edit(function(d) if v then d.items = nil else d.items = false end end) end,
            "Off: only those drawn for him, or put in his folder as pictures, are in his hands")
        p:color("linecolour", "Outline colour", data.lineColor and "#" .. data.lineColor:gsub("#", "") or "#000000", function(v) doc:edit(function(d) d.lineColor = v:gsub("#", "") end, "linecolour") end)
    end
    p:head("Shoulders, from the middle of his head")
    for _, side in ipairs({ "left", "right" }) do
        local at = doc.kit.shoulders[side]
        local own = data.shoulders and data.shoulders[side]
        for axis = 1, 2 do
            p:number("shoulder" .. side .. axis, (side == "left" and "Left" or "Right") .. (axis == 1 and " x" or " y"), at[axis], function(v)
                doc:edit(function(d)
                    d.shoulders = d.shoulders or {}
                    d.shoulders[side] = d.shoulders[side] or { at[1], at[2] }
                    d.shoulders[side][axis] = v
                end, "shoulder" .. side)
            end, { changed = own ~= nil, clear = function() doc:edit(function(d) d.shoulders[side] = nil if not next(d.shoulders) then d.shoulders = nil end end) end })
        end
    end
end

function M.hint()
    if M.message then return M.message, "set" end
    if not doc.painted and not s.target then return doc.locked and "Nothing of this soldier is painted in this mod." or "He has no parts sheet." end
    if s.hover and s.tool == "move" then return label(s.hover) .. ": click to pick it, drag it to move its box." end
    if s.over then return label(s.over) .. ": click to find it on the sheet." end
    if s.hover or stroke then return label(s.hover or stroke.key) .. ". Wheel zooms, right button moves, Alt picks a colour, [ and ] change the size." end
    return "Paint in a box, and every pose changes with it. Click the soldier to find a piece."
end

M.label, M.used, M.GROUPS, M.ITEMS = label, used, GROUPS, ITEMS
return M
