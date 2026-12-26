-- =============================================================================
-- THE MAN BESIDE A VIEW: he stands next to his sheet or his drawing in one pose, with all
-- the others below him. Finds which piece lies under the mouse, and shows where one is.
-- =============================================================================
local U, V = require("ui"), nil
local lg = love.graphics
local B = {}

local cam, grid = U.camera(0.5, 24), {}
local doc
B.cam = cam

function B.use(viewer) V = viewer end
function B.open(d) doc, cam.free = d, false end

-- The pose drawn with each piece in a colour of its own.
local map = {}
local function where(name)
    if map.doc == doc and map.version == doc.version and map.pose == name then return map end
    map = { doc = doc, version = doc.version, pose = name, names = {}, light = {} }
    local pose = doc:pose(name)
    if not pose or doc.items["frame " .. name] or not doc.painted then return map end
    local kit, live, n = setmetatable({ images = {} }, { __index = doc.kit }), {}, 0
    local function colour(id)
        n = n + 1
        local r, g, b = (n % 4) / 3, math.floor(n / 4) % 4 / 3, math.floor(n / 16) % 4 / 3
        map.names[n] = { id, r, g, b }
        return r, g, b
    end
    for id, piece in pairs(doc.kit.images) do
        local r, g, b = colour(id)
        if rawget(piece, "live") then live[piece], kit.images[id] = { r, g, b }, piece
        elseif doc.items[id] then
            local flat = doc.items[id].pixels:clone()
            flat:mapPixel(function(_, _, _, _, _, a) return r, g, b, a > 0.5 and 1 or 0 end)
            kit.images[id] = setmetatable({ image = lg.newImage(flat, { dpiscale = doc.detail }) }, { __index = piece })
        end
    end
    kit.extras = {} -- the painted ones of his own aren't pieces one can pick
    for _, extra in ipairs(doc.kit.extras or {}) do
        if rawget(extra.piece, "live") then live[extra.piece], kit.extras[#kit.extras + 1] = { colour(extra.name) }, extra end
    end
    if next(live) then soldierLive.flat = function(p) return live[p] end end
    local ok, pixels = pcall(soldierRig.bakePixels, kit, pose)
    soldierLive.flat = nil
    map.pixels = ok and pixels or nil
    return map
end
local function pieceAt(m, x, y)
    if not m.pixels or x < 0 or y < 0 or x >= m.pixels:getWidth() or y >= m.pixels:getHeight() then return nil end
    local r, g, b, a = m.pixels:getPixel(x, y)
    if a < 0.6 then return nil end
    for _, n in ipairs(m.names) do
        if math.abs(n[2] - r) + math.abs(n[3] - g) + math.abs(n[4] - b) < 0.2 then return n[1] end
    end
end
-- The piece under a place on the screen
function B.at(pose, x, y)
    local m, px, py = where(pose), cam:from(x, y)
    if not m.pixels then return nil end
    local d = doc.kit.detail or 1
    return pieceAt(m, math.floor((px + m.pixels:getWidth() / d / 2) * d), math.floor((py + m.pixels:getHeight() / d / 2) * d))
end
local function light(name, pose) -- a picture of where the piece shows on him
    local m = where(pose)
    if not m.pixels then return nil end
    if m.light[name] == nil then
        local d = love.image.newImageData(m.pixels:getDimensions())
        local any = false
        d:mapPixel(function(x, y)
            if pieceAt(m, x, y) == name then any = true return 1, 1, 1, 1 end
            return 0, 0, 0, 0
        end)
        m.light[name] = any and lg.newImage(d, { dpiscale = doc.kit.detail or 1 }) or false
    end
    return m.light[name] or nil
end

function B.man(r, name, lit)
    cam.r = r
    U.ground(r)
    lg.setScissor(r.x, r.y, r.w, r.h)
    local image, pose = doc:shown(name), doc:pose(name)
    if not cam.free then cam:show(-50, -50, 100, 100, 1) end
    doc:closer(name, cam.z)
    lg.push()
    lg.translate(cam:to(0, 0))
    lg.scale(cam.z * 2)
    if image then V.soldier(image, name, V.weapon(), pose or {}) end
    lg.pop()
    local where_ = lit and light(lit, name)
    if where_ then
        local w, h = where_:getDimensions()
        lg.setColor(1, 0.85, 0.2, 0.4)
        where_:setFilter("nearest", "nearest")
        local x, y = cam:to(0, 0)
        lg.draw(where_, x, y, 0, cam.z, cam.z, w / 2, h / 2)
    end
    U.label(name, r.x + U.px(6), r.y + U.px(6))
    lg.setScissor()
end
function B.poses(r, name)
    U.color("canvas")
    lg.rectangle("fill", r.x, r.y, r.w, r.h)
    U.grid(r, doc:names(), grid, U.px(78), function(n, x, y, size) U.picture(doc:shown(n), x, y, size) end, name)
end
function B.cell(x, y) return U.cell(grid, x, y) end
function B.scroll(dy) U.scroll(grid, dy) end
-- Another pose with the arrow keys
function B.step(key, name)
    local by = key == "left" and -1 or key == "right" and 1 or key == "up" and -(grid.cols or 1) or key == "down" and (grid.cols or 1)
    if not by then return nil end
    local names = doc:names()
    for i, n in ipairs(names) do if n == name then return names[math.max(1, math.min(#names, i + by))] end end
end

return B
