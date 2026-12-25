-- =============================================================================
-- WHAT THE SOLDIER EDITOR'S VIEWS SHARE: colours, a camera, thumbnails, panel rows
-- =============================================================================
local U = {}
local lg = love.graphics

function U.px(n) return math.floor(n * (qm.scale or 1) + 0.5) end
function U.color(name, a)
    local c = qm.theme[name] or { 0.7, 0.7, 0.7 }
    lg.setColor(c[1], c[2], c[3], a or 1)
end
local fonts, face = {}, nil
function U.font(size)
    size = U.px(size or 12)
    if not fonts[size] then
        if face == nil then
            local f = io.open("C:/Windows/Fonts/segoeui.ttf", "rb")
            face = f and love.filesystem.newFileData(f:read("*a"), "segoeui.ttf") or false
            if f then f:close() end
        end
        fonts[size] = face and lg.newFont(face, size) or lg.newFont(size)
    end
    lg.setFont(fonts[size])
    return fonts[size]
end
function U.held(key) return love.keyboard.isDown("l" .. key, "r" .. key) end
function U.inside(r, x, y) return r and x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h end
function U.round(v) return math.floor(v * 10 + 0.5) / 10 end

-- The ground a soldier stands on, and squares where a picture is see-through.
local squares
function U.ground(r) lg.setColor(0.36, 0.38, 0.30) lg.rectangle("fill", r.x, r.y, r.w, r.h) end
function U.squares(r)
    if not squares then
        local d = love.image.newImageData(16, 16)
        d:mapPixel(function(x, y) local v = (x < 8) == (y < 8) and 0.29 or 0.33 return v, v, v, 1 end)
        squares = lg.newImage(d)
        squares:setWrap("repeat", "repeat")
    end
    lg.setColor(1, 1, 1)
    lg.draw(squares, lg.newQuad(0, 0, r.w, r.h, 16, 16), r.x, r.y)
end
function U.label(text, x, y, size, name)
    local font = U.font(size or 11)
    lg.setColor(0, 0, 0, 0.55)
    lg.rectangle("fill", x, y, font:getWidth(text) + U.px(8), font:getHeight() + U.px(2), U.px(2))
    U.color(name or "text")
    if not name then lg.setColor(1, 1, 1) end
    lg.print(text, x + U.px(4), y + U.px(1))
end

-- ------------------------------------------------------------------ camera
local Cam = {}
Cam.__index = Cam
function U.camera(low, high) return setmetatable({ x = 0, y = 0, z = 1, low = low, high = high }, Cam) end
function Cam:to(x, y) return self.r.x + self.r.w / 2 + (x - self.x) * self.z, self.r.y + self.r.h / 2 + (y - self.y) * self.z end
function Cam:from(sx, sy) return (sx - self.r.x - self.r.w / 2) / self.z + self.x, (sy - self.r.y - self.r.h / 2) / self.z + self.y end
-- Shows this part of the drawing; `whole` steps keep pixels even.
function Cam:show(x, y, w, h, room)
    self.x, self.y = x + w / 2, y + h / 2
    self.z = math.max(self.low, math.min(self.high, math.min(self.r.w / w, self.r.h / h) * (room or 0.94)))
end
function Cam:wheel(mx, my, dy)
    local x, y = self:from(mx, my)
    self.z = math.max(self.low, math.min(self.high, self.z * 1.2 ^ dy))
    local nx, ny = self:from(mx, my)
    self.x, self.y = self.x + x - nx, self.y + y - ny
    self.free = true
end
function Cam:pan(dx, dy) self.x, self.y, self.free = self.x - dx / self.z, self.y - dy / self.z, true end
function Cam:push()
    lg.push()
    lg.translate(self:to(0, 0))
    lg.scale(self.z)
end

-- ------------------------------------------------------------------ thumbnails
-- names in cells across r, `wider` times as wide as high; `state` keeps the scroll. draw(name, x, y, size, i) draws one round its middle.
function U.grid(r, names, state, cell, draw, chosen, wider)
    local cols = math.max(1, math.floor(r.w / (cell * (wider or 1))))
    local wide, high = math.floor(r.w / cols), cell + U.px(15)
    local total = math.ceil(#names / cols) * high
    state.scroll = math.max(0, math.min(state.scroll or 0, total - r.h))
    state.r, state.cols, state.wide, state.high, state.names = r, cols, wide, high, names
    lg.setScissor(r.x, r.y, math.max(0, r.w), math.max(0, r.h))
    for i, name in ipairs(names) do
        local x, y = r.x + ((i - 1) % cols) * wide, r.y + math.floor((i - 1) / cols) * high - state.scroll
        if y + high > r.y and y < r.y + r.h then
            local on = chosen == name or chosen == i
            U.color(on and "raised" or "panel")
            lg.rectangle("fill", x + 1, y + 1, wide - 2, high - 2)
            lg.setColor(0.36, 0.38, 0.30)
            lg.rectangle("fill", x + 2, y + 2, wide - 4, cell - 4)
            lg.setScissor(math.max(r.x, x + 2), math.max(r.y, y + 2), wide - 4, math.max(0, math.min(y + cell - 2, r.y + r.h) - math.max(r.y, y + 2)))
            draw(name, x + wide / 2, y + cell / 2, cell, i)
            lg.setScissor(r.x, r.y, r.w, r.h)
            local font = U.font(11)
            U.color(on and "text" or "dim")
            local text = tostring(state.text and state.text(name, i) or name)
            while #text > 3 and font:getWidth(text) > wide - 6 do text = text:sub(1, -4) .. ".." end
            lg.print(text, math.floor(x + (wide - font:getWidth(text)) / 2), y + cell - 2)
            if on then U.color("info") lg.rectangle("line", x + 1.5, y + 1.5, wide - 3, high - 3) end
        end
    end
    lg.setScissor()
    if total > r.h then
        U.color("text", 0.3)
        lg.rectangle("fill", r.x + r.w - 4, r.y + r.h * state.scroll / total, 3, r.h * r.h / total)
    end
end
function U.cell(state, x, y)
    if not U.inside(state.r, x, y) then return nil end
    local i = math.floor((y - state.r.y + state.scroll) / state.high) * state.cols + math.min(state.cols - 1, math.floor((x - state.r.x) / state.wide)) + 1
    return state.names[i], i
end
function U.scroll(state, dy) state.scroll = (state.scroll or 0) - dy * state.high / 2 end

-- A picture round (x, y), `size` for the 100 pixels most frames have.
function U.picture(image, x, y, size, smooth)
    if not image then
        U.color("dim", 0.5)
        lg.line(x - 4, y, x + 4, y)
        return
    end
    image:setFilter(smooth ~= false and "linear" or "nearest", smooth ~= false and "linear" or "nearest")
    lg.setColor(1, 1, 1)
    local w, h = image:getDimensions()
    lg.draw(image, x, y, 0, size / 100, size / 100, w / 2, h / 2)
end

-- ------------------------------------------------------------------ panels
-- Rows for QM Engine, and what happens when one is pressed or changed.
local P = {}
P.__index = P
U.Rows = P
function U.rows() return setmetatable({ list = {}, acts = {} }, P) end
function P:add(row, act)
    self.list[#self.list + 1] = row
    if row.id then self.acts[row.id] = act or {} end
end
function P:head(text) self:add({ kind = "head", text = text }) end
function P:title(text, note) self:add({ kind = "title", text = text, note = note }) end
function P:text(text, tone) self:add({ kind = "text", text = text, tone = tone or "dim" }) end
function P:line() self:add({ kind = "line" }) end
function P:item(id, text, on, click, o)
    o = o or {}
    self:add({ kind = "item", id = id, text = text, on = on or false, right = o.right, dim = o.dim, deep = o.deep, tip = o.tip }, { click = click })
end
-- Each: { id, label, click, on = , off = , tip = }
function P:buttons(items)
    local row = {}
    for i, b in ipairs(items) do
        row[i] = { id = b[1], label = b[2], on = b.on, off = b.off or false, tip = b.tip }
        self.acts[b[1]] = { click = b[3], off = b.off }
    end
    self:add({ kind = "buttons", items = row })
end
-- o: step, unit, tip, low, high; changed with clear = function puts its reset beside it
function P:number(id, label, value, set, o)
    o = o or {}
    local function put(v) set(math.max(o.low or -1e4, math.min(o.high or 1e4, v))) end
    self:add({ kind = "number", id = id, label = label, value = ("%g"):format(math.floor(value * 100 + 0.5) / 100), unit = o.unit, tip = o.tip, counts = false,
        changed = o.changed or false, clear = o.clear ~= nil }, { value = value, step = o.step or 0.5, set = put, clear = o.clear, number = true })
end
function P:choice(id, label, value, options, set, tip)
    local list = {}
    for i, o in ipairs(options) do list[i] = type(o) == "table" and { value = o[1], label = o[2] } or { value = o, label = o } end
    self:add({ kind = "choice", id = id, label = label, value = value, options = list, tip = tip }, { set = set })
end
function P:check(id, label, on, set, tip) self:add({ kind = "check", id = id, label = label, on = on and true or false, tip = tip }, { set = function(v) set(v ~= "") end }) end
function P:field(id, label, value, set, tip) self:add({ kind = "field", id = id, label = label, value = value, tip = tip }, { set = set }) end
function P:color(id, label, value, set, tip) self:add({ kind = "color", id = id, label = label, value = value, tip = tip }, { set = set }) end

function P:press(id, button)
    local a = self.acts[id]
    if not a or a.off then return end
    if button == 2 and a.clear then a.clear() elseif button ~= 2 and a.click then a.click() end
end
function P:set(id, value)
    local a = self.acts[id]
    if not (a and a.set) then return end
    if not a.number then return a.set(value) end
    local v = tonumber((value:gsub(",", ".")))
    if v and math.abs(v) < 1e4 then a.set(v) end
end
function P:step(id, n)
    local a = self.acts[id]
    if a and a.number then a.value = a.value + n * a.step a.set(a.value) end
end

function U.hex(c) return ("#%02x%02x%02x"):format(c[1] * 255 + 0.5, c[2] * 255 + 0.5, c[3] * 255 + 0.5) end
function U.rgb(hex)
    local r, g, b = hex:match("^#?(%x%x)(%x%x)(%x%x)$")
    return r and { tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255 } or nil
end

return U
