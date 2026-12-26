-- =========================================================
-- MODULAR SOLDIERS: DRAWN PIECES
-- Reads parts.svg and draws its pieces at any size, turned, and bent at a joint. A piece that
-- is kept as a drawing is worked out anew for every pose: the outline of a sleeve runs round
-- the elbow as far as that is bent, and every fold, seam and patch on it goes along.
--
-- parts.svg is an ordinary SVG file. Each piece is a group with its name as id, moved to its
-- joint on the sheet:
--   <g id="forearmLeft" transform="translate(120 40)"> ... </g>
-- Known: g, path, rect, circle, ellipse, line, polyline, polygon, use, image (a PNG inside the file),
-- defs, clipPath, linear and radial gradients, feGaussianBlur; fill, stroke, widths, dashes, opacity, transform, style.
--
-- Live values: data-<attribute> is used in place of <attribute> and may hold sums in braces,
-- which are worked out for each pose. Other programs show the plain attribute.
--   <path d="M-4 9H4" data-opacity="{bend / 90}"/>
-- docs/live-soldiers.md lists what can stand in them.
-- =========================================================
local V = {}
soldierSvg = V
local min, max, floor, ceil, abs, sqrt = math.min, math.max, math.floor, math.ceil, math.abs, math.sqrt
local sin, cos, tan, pi, exp = math.sin, math.cos, math.tan, math.pi, math.exp

-- ---------------------------------------------------------
-- Live values
-- ---------------------------------------------------------
-- What sums in braces may use. The rig sets them before it draws a piece (script_live.lua).
V.REST = { bend = 0, short = 0, cut = 0, turn = 0, side = 1, lying = 0, fallen = 0, head = 0, raised = 35, out = 30 }
local env = { min = min, max = max, abs = abs, floor = floor, sqrt = sqrt, pi = pi,
    sin = function(d) return sin(math.rad(d)) end, cos = function(d) return cos(math.rad(d)) end,
    clamp = function(v, a, b) return max(a or 0, min(b or 1, v)) end,
    ramp = function(v, a, b) local t = max(0, min(1, (v - a) / (b - a))) return t * t * (3 - 2 * t) end } -- 0 below a, 1 above b
local mine = {}
function V.live(values, own) -- own: the numbers of the piece itself (V.numbers)
    for name in pairs(mine) do env[name] = nil end
    mine = own or {}
    for name, v in pairs(mine) do env[name] = v end
    for name, rest in pairs(V.REST) do env[name] = values and values[name] or rest end
end
V.live()
local TAKEN = {}
for name in pairs(env) do TAKEN[name] = true end
-- A part's own numbers, for its sums to use: data-values="size:1 skirt:11". Also their names in order; the engine's can't be taken.
function V.numbers(text)
    local out, names = {}, {}
    for name, v in (text or ""):gmatch("([%a_][%w_]*):(%-?[%d.]+)") do
        v = tonumber(v)
        if v and not TAKEN[name] and not out[name] then out[name], names[#names + 1] = v, name end
    end
    return out, names
end
local sums = {}
-- A text with sums in braces, worked out. The second result says what is wrong with it.
local function fill(text)
    local wrong
    local out = text:gsub("{([^{}]*)}", function(sum)
        local fn = sums[sum]
        if fn == nil then
            fn = load("return " .. sum, "=" .. sum, "t", env) or false
            sums[sum] = fn
        end
        local ok, v = false, nil
        if fn then ok, v = pcall(fn) end
        if not ok or type(v) ~= "number" or v ~= v then wrong = "{" .. sum .. "} can't be worked out" return "0" end
        return ("%.4g"):format(v)
    end)
    return out, wrong
end
V.fill = fill

-- ---------------------------------------------------------
-- Reading
-- ---------------------------------------------------------
local ENTITY = { lt = "<", gt = ">", amp = "&", quot = '"', apos = "'" }
-- The elements of an SVG text as a tree: { tag, at = attributes, from, to = its start tag in the text, last = its end, ... }
function V.tree(text)
    local root = { tag = "", at = {}, from = 1, to = 0, last = #text }
    local open, i = { root }, 1
    while true do
        local a = text:find("<", i, true)
        if not a then break end
        if text:sub(a, a + 3) == "<!--" then i = (select(2, text:find("-->", a, true)) or #text) + 1
        elseif text:find("^<[!?]", a) then i = (text:find(">", a, true) or #text) + 1
        else
            local z = a
            repeat -- a > inside quotes doesn't end it
                z = text:find("[>\"']", z + 1) or #text
                local c = text:sub(z, z)
                if c ~= ">" and z < #text then z = text:find(c, z + 1, true) or #text end
            until c == ">" or z >= #text
            local inside = text:sub(a + 1, z - 1)
            if inside:sub(1, 1) == "/" then
                if #open > 1 then open[#open].last = z open[#open] = nil end
            else
                local node = { tag = inside:match("^[^%s/]+") or "", at = {}, from = a, to = z, last = z }
                for name, _, value in inside:gmatch("([%w_:%-]+)%s*=%s*([\"'])(.-)%2") do
                    node.at[name] = value:find("&", 1, true) and value:gsub("&(%w+);", ENTITY) or value
                end
                local parent = open[#open]
                parent[#parent + 1] = node
                if inside:sub(-1) ~= "/" then open[#open + 1] = node end
            end
            i = z + 1
        end
    end
    return root
end

local NUMBERS = { M = 2, L = 2, H = 1, V = 1, C = 6, S = 4, Q = 4, T = 2, A = 7, Z = 0 }
-- An arc as cubic curves.
local function arc(out, x1, y1, rx, ry, turn, large, sweep, x2, y2)
    rx, ry = abs(rx), abs(ry)
    if rx < 1e-6 or ry < 1e-6 or x1 == x2 and y1 == y2 then out[#out + 1] = { x2, y2 } return end
    local c, s = cos(math.rad(turn)), sin(math.rad(turn))
    local dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
    local x, y = c * dx + s * dy, -s * dx + c * dy
    local big = x * x / (rx * rx) + y * y / (ry * ry)
    if big > 1 then rx, ry = rx * sqrt(big), ry * sqrt(big) end
    local k = sqrt(max(0, (rx * rx * ry * ry - rx * rx * y * y - ry * ry * x * x) / (rx * rx * y * y + ry * ry * x * x)))
    if (large ~= 0) == (sweep ~= 0) then k = -k end
    local mx, my = k * rx * y / ry, -k * ry * x / rx
    local cx, cy = c * mx - s * my + (x1 + x2) / 2, s * mx + c * my + (y1 + y2) / 2
    local a = math.atan2((y - my) / ry, (x - mx) / rx)
    local d = math.atan2((-y - my) / ry, (-x - mx) / rx) - a
    if sweep ~= 0 and d < 0 then d = d + 2 * pi elseif sweep == 0 and d > 0 then d = d - 2 * pi end
    local n = max(1, ceil(abs(d) / (pi / 2) - 1e-6))
    local h = 4 / 3 * tan(d / n / 4)
    local function at(ux, uy) return cx + rx * ux * c - ry * uy * s, cy + rx * ux * s + ry * uy * c end
    for i = 1, n do
        local a1, a2 = a + d * (i - 1) / n, a + d * i / n
        local p1, q1 = at(cos(a1) - h * sin(a1), sin(a1) + h * cos(a1))
        local p2, q2 = at(cos(a2) + h * sin(a2), sin(a2) - h * cos(a2))
        local p3, q3 = at(cos(a2), sin(a2))
        out[#out + 1] = { p3, q3, p1, q1, p2, q2 }
    end
end

local paths = setmetatable({}, { __mode = "v" })
-- A path's lines and curves: a list of runs { x, y, closed, { x, y } or { x, y, x1, y1, x2, y2 } ... }.
function V.path(d)
    local known = paths[d]
    if known then return known end
    local out, run = { d = d }, nil
    local x, y, sx, sy, px, py, last = 0, 0, 0, 0, 0, 0, ""
    for letter, rest in d:gmatch("([%a])([^%a]*[eE]?[^%a]*)") do
        local nums = {}
        if letter == "A" or letter == "a" then -- its two flags may stand without a space between
            rest = rest:gsub("([%d%.%-+]+[%s,]+[%d%.%-+]+[%s,]+[%d%.%-+]+[%s,]+)([01])[%s,]*([01])[%s,]*", "%1 %2 %3 ")
        end
        for n in rest:gmatch("[-+]?%d*%.?%d+[eE]?[-+]?%d*") do nums[#nums + 1] = tonumber(n) or tonumber(n:match("^[-+]?%d*%.?%d+")) end
        local kind, own = letter:upper(), letter:lower() == letter
        local need = NUMBERS[kind]
        if not need then break end
        local i = 1
        repeat
            local a, b, c, e, f, g, h = nums[i], nums[i + 1], nums[i + 2], nums[i + 3], nums[i + 4], nums[i + 5], nums[i + 6]
            if need > 0 and nums[i + need - 1] == nil then break end
            local bx, by = own and x or 0, own and y or 0
            if kind == "M" then
                x, y = a + bx, b + by
                sx, sy = x, y
                run = { x = x, y = y }
                out[#out + 1] = run
                kind, need = "L", 2
            elseif kind == "Z" then
                if run then run.closed = true end
                x, y = sx, sy
                run = nil
            else
                if not run then run = { x = x, y = y } out[#out + 1] = run end
                if kind == "L" or kind == "H" or kind == "V" then
                    if kind == "L" then x, y = a + bx, b + by elseif kind == "H" then x = a + bx else y = a + by end
                    run[#run + 1] = { x, y }
                elseif kind == "C" or kind == "S" then
                    local x1, y1, x2, y2, ex, ey
                    if kind == "C" then x1, y1, x2, y2, ex, ey = a + bx, b + by, c + bx, e + by, f + bx, g + by
                    else
                        x1, y1 = x, y
                        if last == "C" or last == "S" then x1, y1 = 2 * x - px, 2 * y - py end
                        x2, y2, ex, ey = a + bx, b + by, c + bx, e + by
                    end
                    run[#run + 1] = { ex, ey, x1, y1, x2, y2 }
                    px, py, x, y = x2, y2, ex, ey
                elseif kind == "Q" or kind == "T" then
                    local qx, qy, ex, ey
                    if kind == "Q" then qx, qy, ex, ey = a + bx, b + by, c + bx, e + by
                    else
                        qx, qy = x, y
                        if last == "Q" or last == "T" then qx, qy = 2 * x - px, 2 * y - py end
                        ex, ey = a + bx, b + by
                    end
                    run[#run + 1] = { ex, ey, x + (qx - x) * 2 / 3, y + (qy - y) * 2 / 3, ex + (qx - ex) * 2 / 3, ey + (qy - ey) * 2 / 3 }
                    px, py, x, y = qx, qy, ex, ey
                elseif kind == "A" then
                    arc(run, x, y, a, b, c, e, f, g + bx, h + by)
                    x, y = g + bx, h + by
                end
            end
            last = kind
            i = i + need
        until need == 0 or i > #nums
    end
    paths[d] = out
    return out
end

local ONE = { 1, 0, 0, 1, 0, 0 }
local function times(m, n)
    return { m[1] * n[1] + m[3] * n[2], m[2] * n[1] + m[4] * n[2], m[1] * n[3] + m[3] * n[4], m[2] * n[3] + m[4] * n[4],
        m[1] * n[5] + m[3] * n[6] + m[5], m[2] * n[5] + m[4] * n[6] + m[6] }
end
V.times = times
function V.transform(text)
    local m = ONE
    for name, inside in text:gmatch("(%a+)%s*%(([^)]*)%)") do
        local n = {}
        for v in inside:gmatch("[-+]?%d*%.?%d+[eE]?[-+]?%d*") do n[#n + 1] = tonumber(v) end
        local t
        if name == "translate" then t = { 1, 0, 0, 1, n[1] or 0, n[2] or 0 }
        elseif name == "scale" then t = { n[1] or 1, 0, 0, n[2] or n[1] or 1, 0, 0 }
        elseif name == "rotate" then
            local c, s = cos(math.rad(n[1] or 0)), sin(math.rad(n[1] or 0))
            t = { c, s, -s, c, 0, 0 }
            if n[3] then t = times(times({ 1, 0, 0, 1, n[2], n[3] }, t), { 1, 0, 0, 1, -n[2], -n[3] }) end
        elseif name == "matrix" and n[6] then t = n
        elseif name == "skewX" then t = { 1, 0, tan(math.rad(n[1] or 0)), 1, 0, 0 }
        elseif name == "skewY" then t = { 1, tan(math.rad(n[1] or 0)), 0, 1, 0, 0 } end
        if t then m = times(m, t) end
    end
    return m
end

local NAMED = { black = "000000", white = "ffffff", red = "ff0000", green = "008000", blue = "0000ff", yellow = "ffff00", gray = "808080", grey = "808080", brown = "a52a2a", orange = "ffa500" }
function V.color(text)
    if not text or text == "none" or text == "transparent" then return nil end
    local hex = text:match("^#(%x%x%x%x%x%x)$") or NAMED[text]
    if not hex then
        local r, g, b = text:match("^#(%x)(%x)(%x)$")
        if r then hex = r .. r .. g .. g .. b .. b end
    end
    if hex then return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 } end
    local r, g, b = text:match("^rgb%(%s*([%d.]+)[%s,]+([%d.]+)[%s,]+([%d.]+)")
    return r and { r / 255, g / 255, b / 255 } or nil
end

local function num(v, other) return tonumber(v and v:match("^%s*([-+]?[%d.]+[eE]?[-+]?%d*)")) or other end
local SHAPES = {
    path = function(at) return at.d end,
    rect = function(at)
        local x, y, w, h = num(at.x, 0), num(at.y, 0), num(at.width, 0), num(at.height, 0)
        local rx, ry = num(at.rx), num(at.ry)
        rx, ry = min(rx or ry or 0, w / 2), min(ry or rx or 0, h / 2)
        if rx <= 0 or ry <= 0 then return ("M%g %gh%gv%gh%gz"):format(x, y, w, h, -w) end
        return ("M%g %gH%gA%g %g 0 0 1 %g %gV%gA%g %g 0 0 1 %g %gH%gA%g %g 0 0 1 %g %gV%gA%g %g 0 0 1 %g %gZ"):format(x + rx, y, x + w - rx, rx, ry, x + w, y + ry,
            y + h - ry, rx, ry, x + w - rx, y + h, x + rx, rx, ry, x, y + h - ry, y + ry, rx, ry, x + rx, y)
    end,
    ellipse = function(at)
        local x, y, rx, ry = num(at.cx, 0), num(at.cy, 0), num(at.rx or at.r, 0), num(at.ry or at.r, 0)
        return ("M%g %gA%g %g 0 1 1 %g %gA%g %g 0 1 1 %g %gZ"):format(x - rx, y, rx, ry, x + rx, y, rx, ry, x - rx, y)
    end,
    line = function(at) return ("M%g %gL%g %g"):format(num(at.x1, 0), num(at.y1, 0), num(at.x2, 0), num(at.y2, 0)) end,
    polyline = function(at) return at.points and "M" .. at.points end,
    polygon = function(at) return at.points and "M" .. at.points .. "Z" end,
}
SHAPES.circle = SHAPES.ellipse
V.SHAPES = SHAPES
local QUIET = { defs = true, clipPath = true, linearGradient = true, radialGradient = true, filter = true, title = true, desc = true, metadata = true, style = true, svg = true, g = true, mask = true }

local compiled = setmetatable({}, { __mode = "v" })
-- A piece's drawing, ready to be drawn. Texts that are the same share one.
function V.piece(text)
    local known = compiled[text]
    if known then return known end
    local tree = V.tree(text)
    local ids, wrong, seen, alive, uses = {}, {}, {}, false, {}
    local function warn(what) if not seen[what] then seen[what] = true wrong[#wrong + 1] = what end end
    local function look(node, list)
        for _, kid in ipairs(node) do
            local at = kid.at
            if at.style then for name, value in at.style:gmatch("([%w%-]+)%s*:%s*([^;]+)") do at[name] = value:gsub("%s+$", "") end end
            if at.id then ids[at.id] = kid end
            local live
            for name, value in pairs(at) do
                local plain = name:match("^data%-(.+)$")
                if plain and value:find("{", 1, true) then live = live or {} live[plain] = value end
            end
            kid.live = live
            if live then alive = true end
            if SHAPES[kid.tag] then list[#list + 1] = kid
            elseif kid.tag == "image" then
                if not (at.href or at["xlink:href"] or ""):find("^data:image/%a+;base64,") then warn("a linked picture isn't drawn: put it inside the file") end
            elseif kid.tag == "use" then uses[#uses + 1] = kid
            elseif not QUIET[kid.tag] and not kid.tag:find("^fe") and not kid.tag:find(":") and kid.tag ~= "stop" then warn("<" .. kid.tag .. "> isn't drawn") end
            look(kid, list)
        end
    end
    local shapes = {}
    look(tree, shapes)
    -- <use href="#name">: what has that name, once more. An outline that is filled, lined and clipped to is written once.
    local function resolve(kid, deep)
        local of = ids[(kid.at.href or kid.at["xlink:href"] or ""):match("^#(.+)$") or ""]
        if of and of.tag == "use" and deep < 8 then resolve(of, deep + 1) end
        if not of or of.tag == "use" or not (SHAPES[of.tag] or of.tag == "g") then return warn("a <use> of something that isn't there") end
        local x, y = num(kid.at.x, 0), num(kid.at.y, 0)
        if x ~= 0 or y ~= 0 then kid.at.transform = (kid.at.transform or "") .. (" translate(%g %g)"):format(x, y) end
        kid.at.x, kid.at.y = nil, nil
        local t = of.at.transform
        if t then kid.at.transform = (kid.at.transform or "") .. " " .. t end
        for name, value in pairs(of.at) do if name ~= "id" and name ~= "transform" then kid.at[name] = value end end
        for name, value in pairs(of.live or {}) do kid.live = kid.live or {} kid.live[name] = value end
        for i, part in ipairs(of) do kid[i] = part end
        kid.tag, kid.of = of.tag, of
    end
    for _, kid in ipairs(uses) do if not kid.of then resolve(kid, 0) end end
    tree.ids, tree.wrong, tree.text, tree.alive = ids, wrong, text, alive
    compiled[text] = tree
    return tree
end

-- The file: its pieces by name with their text, where their joints lie, and what can't be read.
function V.read(text)
    local tree = V.tree(text)
    local out = { pieces = {}, order = {}, text = text, wrong = {} }
    local svg
    for _, node in ipairs(tree) do if node.tag == "svg" then svg = node end end
    if not svg then out.wrong[1] = "no <svg> in it" return out end
    out.at, out.svg = svg.at, svg
    local shared = {}
    for _, node in ipairs(svg) do
        if node.tag == "defs" then shared[#shared + 1] = text:sub(node.from, node.last) end
        local name = node.at.id
        if node.tag == "g" and name and node.last > node.to then
            local m = V.transform(node.at.transform or "")
            local close = text:sub(node.to + 1, node.last):match("^(.*)</[^<]*$") or ""
            out.pieces[name] = { name = name, text = close, x = m[5], y = m[6], at = node.at, from = node.to + 1, to = node.to + #close, node = node }
            out.order[#out.order + 1] = name
        end
    end
    -- what all pieces use from one <defs> goes with each of them
    out.shared = table.concat(shared)
    return out
end

-- ---------------------------------------------------------
-- Pixels
-- ---------------------------------------------------------
-- A picture to draw on: k pixels for a unit, its upper left corner at (x, y).
local function zeros(t, n) for i = 0, n - 1 do t[i] = 0 end return t end
function V.canvas(x, y, w, h, k)
    local W, H = max(1, ceil(w * k)), max(1, ceil(h * k))
    return { x = x, y = y, k = k, w = W, h = H, r = zeros({}, W * H), g = zeros({}, W * H), b = zeros({}, W * H), a = zeros({}, W * H) }
end
local spare = {} -- numbers that are used again
local function buffer(name, n)
    local t = spare[name]
    if not t then t = { size = 0, v = {} } spare[name] = t end
    if t.size < n then for i = t.size, n - 1 do t.v[i] = 0 end t.size = n end
    return t.v
end
function V.forget() spare = {} end

-- The lines of a path, close enough to its curves for k pixels a unit: lists of x, y, x, y ... through m, then through bend.
local function flatten(path, m, k, bend, coarse) -- coarse: it is going to be blurred
    local runs = {}
    local a, b, c, d, e, f = m[1], m[2], m[3], m[4], m[5], m[6]
    local step, least = bend and 1.2 * (coarse or 1) or 1e9, coarse and coarse > 1 and path.ready and 0.7 / k or 0
    for i = 1, #path do
        local run = path[i]
        local out, n = { closed = run.closed }, 2
        local x, y = a * run.x + c * run.y + e, b * run.x + d * run.y + f
        out[1], out[2] = x, y
        local function lineTo(ex, ey)
            local long = sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
            if long < least then return end
            local parts = max(1, ceil(long / step))
            for j = 1, parts do
                local t = j / parts
                out[n + 1], out[n + 2] = x + (ex - x) * t, y + (ey - y) * t
                n = n + 2
            end
            x, y = ex, ey
        end
        for j = 1, #run do
            local s = run[j]
            local ex, ey = a * s[1] + c * s[2] + e, b * s[1] + d * s[2] + f
            if s[3] then
                local x1, y1 = a * s[3] + c * s[4] + e, b * s[3] + d * s[4] + f
                local x2, y2 = a * s[5] + c * s[6] + e, b * s[5] + d * s[6] + f
                local off = max(abs(x - 2 * x1 + x2) + abs(y - 2 * y1 + y2), abs(x1 - 2 * x2 + ex) + abs(y1 - 2 * y2 + ey))
                local parts = max(1, min(40, ceil(sqrt(off * k * 1.6))))
                if bend then parts = max(parts, ceil((sqrt((x1 - x) ^ 2 + (y1 - y) ^ 2) + sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) + sqrt((ex - x2) ^ 2 + (ey - y2) ^ 2)) / step)) end
                for q = 1, parts do
                    local t = q / parts
                    local u = 1 - t
                    local p0, p1, p2, p3 = u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t
                    out[n + 1], out[n + 2] = p0 * x + p1 * x1 + p2 * x2 + p3 * ex, p0 * y + p1 * y1 + p2 * y2 + p3 * ey
                    n = n + 2
                end
                x, y = ex, ey
            else lineTo(ex, ey) end
        end
        if run.closed and (abs(x - out[1]) > 1e-6 or abs(y - out[2]) > 1e-6) then lineTo(out[1], out[2]) end
        if n >= 4 then runs[#runs + 1] = out end
    end
    return runs
end
V.flatten = flatten

local function dashed(runs, dash)
    local lengths, total = {}, 0
    for v in dash:gmatch("[%d.]+") do lengths[#lengths + 1] = tonumber(v) total = total + tonumber(v) end
    if total <= 0 then return runs end
    if #lengths % 2 == 1 then for i = 1, #lengths do lengths[#lengths + 1] = lengths[i] end end
    local out = {}
    for _, run in ipairs(runs) do
        local i, left, on = 1, lengths[1], true
        local x, y = run[1], run[2]
        local now = { x, y }
        for j = 3, #run, 2 do
            local ex, ey = run[j], run[j + 1]
            local long = sqrt((ex - x) ^ 2 + (ey - y) ^ 2)
            while long > left do
                local t = left / long
                x, y = x + (ex - x) * t, y + (ey - y) * t
                long = long - left
                if on then now[#now + 1], now[#now + 2] = x, y out[#out + 1] = now end
                on, now = not on, { x, y }
                i = i % #lengths + 1
                left = max(1e-3, lengths[i])
            end
            left = left - long
            x, y = ex, ey
            if on then now[#now + 1], now[#now + 2] = x, y end
        end
        if on and #now >= 4 then out[#out + 1] = now end
    end
    return out
end

local function dashes(runs, style, scale)
    local dash = style["stroke-dasharray"]
    if not dash or dash == "none" then return runs end
    return dashed(runs, (dash:gsub("[%d.]+", function(n) return ("%g"):format(n * scale) end)))
end

-- Pixels of the lines on canvas C, and the box they fill, `room` more on every side.
local function toPixels(C, runs, bend, room)
    local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
    local cx, cy, k = C.x, C.y, C.k
    for i = 1, #runs do
        local run = runs[i]
        for j = 1, #run, 2 do
            local x, y = run[j], run[j + 1]
            if bend then x, y = bend(x, y) end
            x, y = (x - cx) * k, (y - cy) * k
            run[j], run[j + 1] = x, y
            if x < x0 then x0 = x end
            if x > x1 then x1 = x end
            if y < y0 then y0 = y end
            if y > y1 then y1 = y end
        end
    end
    return { max(0, floor(x0 - room)), max(0, floor(y0 - room)), min(C.w, ceil(x1 + room) + 1), min(C.h, ceil(y1 + room) + 1) }
end

-- How much of each pixel the area inside the lines covers, into `into` (as large as the box).
local function cover(runs, box, into)
    local X0, Y0, w, h = box[1], box[2], box[3] - box[1], box[4] - box[2]
    local W = w + 2
    local acc = buffer("acc", W * h + 4)
    for i = 0, W * h + 3 do acc[i] = 0 end
    for i = 1, #runs do
        local run = runs[i]
        local n = #run
        local ax, ay = run[n - 1] - X0, run[n] - Y0
        for j = 1, n, 2 do
            local bx, by = run[j] - X0, run[j + 1] - Y0
            if ay ~= by then
                local dir, x, y, ex, ey = 1, ax, ay, bx, by
                if ay > by then dir, x, y, ex, ey = -1, bx, by, ax, ay end
                local slope = (ex - x) / (ey - y)
                if y < 0 then x, y = x - y * slope, 0 end
                if ey > h then ey = h end
                local row = floor(y)
                while y < ey do
                    local below = min(row + 1, ey)
                    local nx = x + slope * (below - y)
                    local d = (below - y) * dir
                    local l, r = x, nx
                    if l > r then l, r = r, l end
                    if l < 0 then l = 0 elseif l > w then l = w end
                    if r < 0 then r = 0 elseif r > w then r = w end
                    local at = row * W
                    local li = floor(l)
                    if r <= li + 1 then
                        local part = d * ((l + r) / 2 - li)
                        acc[at + li] = acc[at + li] + d - part
                        acc[at + li + 1] = acc[at + li + 1] + part
                    else
                        local s = 1 / (r - l)
                        local lf = l - li
                        local a0 = s * (1 - lf) * (1 - lf) / 2
                        local ri = ceil(r)
                        local rf = r - ri + 1
                        local am = s * rf * rf / 2
                        acc[at + li] = acc[at + li] + d * a0
                        if ri == li + 2 then
                            acc[at + li + 1] = acc[at + li + 1] + d * (1 - a0 - am)
                        else
                            local a1 = s * (1.5 - lf)
                            acc[at + li + 1] = acc[at + li + 1] + d * (a1 - a0)
                            for q = li + 2, ri - 2 do acc[at + q] = acc[at + q] + d * s end
                            local a2 = a1 + (ri - li - 3) * s
                            acc[at + ri - 1] = acc[at + ri - 1] + d * (1 - a2 - am)
                        end
                        acc[at + ri] = acc[at + ri] + d * am
                    end
                    x, y, row = nx, below, row + 1
                end
            end
            ax, ay = run[j] - X0, run[j + 1] - Y0
        end
    end
    for y = 0, h - 1 do
        local sum, at, to = 0, y * W, y * w
        for x = 0, w - 1 do
            sum = sum + acc[at + x]
            local v = sum < 0 and -sum or sum
            into[to + x] = v > 1 and 1 or v < 0.002 and 0 or v
        end
    end
end

-- The same for a line of half width `half` along them, its ends round, or cut when `butt`.
local function strokes(runs, box, half, into, butt)
    local X0, Y0, w, h = box[1], box[2], box[3] - box[1], box[4] - box[2]
    local far = half + 0.5
    for i = 0, w * h - 1 do into[i] = 1e9 end
    for i = 1, #runs do
        local run = runs[i]
        local n = #run
        for j = 1, n - 3, 2 do
            local ax, ay, bx, by = run[j] - X0 - 0.5, run[j + 1] - Y0 - 0.5, run[j + 2] - X0 - 0.5, run[j + 3] - Y0 - 0.5
            local dx, dy = bx - ax, by - ay
            local long = dx * dx + dy * dy
            local low, high = 0, 1
            if butt and not run.closed then
                if j == 1 then low = -1e9 end
                if j == n - 3 then high = 1e9 end
            end
            local inv = long > 1e-9 and 1 / long or 0
            for y = max(0, ceil(min(ay, by) - far)), min(h - 1, floor(max(ay, by) + far)) do
                local at = y * w
                for x = max(0, ceil(min(ax, bx) - far)), min(w - 1, floor(max(ax, bx) + far)) do
                    local px, py = x - ax, y - ay
                    local t = (px * dx + py * dy) * inv
                    if t < 0 then t = low < 0 and t < -0.5 * sqrt(inv) and 1e5 or 0 elseif t > 1 then t = high > 1 and t > 1 + 0.5 * sqrt(inv) and 1e5 or 1 end
                    px, py = px - dx * t, py - dy * t
                    local d = px * px + py * py
                    if d < into[at + x] then into[at + x] = d end
                end
            end
        end
    end
    local most = min(1, 2 * half)
    for i = 0, w * h - 1 do
        local d = into[i]
        if d >= far * far then into[i] = 0 else
            local v = far - sqrt(d)
            into[i] = v > most and most or v
        end
    end
end

local function blurRows(from, to, w, h, radius) -- one pass of a box, turned over so the next one goes the other way
    local inv = 1 / (2 * radius + 1)
    for y = 0, h - 1 do
        local at, sum = y * w, 0
        for x = 0, min(w - 1, radius) do sum = sum + from[at + x] end
        for x = 0, w - 1 do
            to[x * h + y] = sum * inv
            local a, b = x + radius + 1, x - radius
            if a < w then sum = sum + from[at + a] end
            if b >= 0 then sum = sum - from[at + b] end
        end
    end
end
local function gaussRows(from, to, w, h, weights, radius)
    for y = 0, h - 1 do
        local at = y * w
        for x = 0, w - 1 do
            local sum = weights[0] * from[at + x]
            for i = 1, radius do
                local a, b = x + i, x - i
                sum = sum + weights[i] * ((a < w and from[at + a] or 0) + (b >= 0 and from[at + b] or 0))
            end
            to[x * h + y] = sum
        end
    end
end
local kernels = {}
local function blur(v, w, h, sigma)
    if sigma < 0.15 then return end
    local other = buffer("blur", w * h)
    if sigma < 2 then
        local step = floor(sigma * 20 + 0.5)
        local weights = kernels[step]
        if not weights then
            local radius = ceil(step / 20 * 2.6)
            weights = { radius = radius }
            local sum = 0
            for i = 0, radius do weights[i] = exp(-i * i / (2 * (step / 20) ^ 2)) sum = sum + weights[i] * (i == 0 and 1 or 2) end
            for i = 0, radius do weights[i] = weights[i] / sum end
            kernels[step] = weights
        end
        gaussRows(v, other, w, h, weights, weights.radius)
        gaussRows(other, v, h, w, weights, weights.radius)
        return
    end
    -- three boxes come close to a bell
    local ideal = sqrt(4 * sigma * sigma + 1)
    local low = floor((ideal - 1) / 2)
    local wl = 2 * low + 1
    local many = floor((12 * sigma * sigma - 3 * wl * wl - 12 * wl - 9) / (-4 * wl - 4) + 0.5)
    for pass = 1, 3 do
        local radius = pass <= many and low or low + 1
        blurRows(v, other, w, h, radius)
        blurRows(other, v, h, w, radius)
    end
end

-- ---------------------------------------------------------
-- Drawing
-- ---------------------------------------------------------
local INHERIT = { "fill", "stroke", "stroke-width", "stroke-dasharray", "stroke-linecap" }
local START = { fill = "#000000", ["stroke-width"] = "1", ["stroke-linecap"] = "round" }

-- The colour at every pixel of the box, for a gradient; nil for one that can't be placed (a bent piece): its middle colour is used.
local function gradient(node, ids, C, box, m, bounds)
    local stops, from = {}, node
    for _ = 1, 4 do
        for _, s in ipairs(from) do
            if s.tag == "stop" then
                local o = num(s.at.offset, 0) / ((s.at.offset or ""):find("%%") and 100 or 1)
                stops[#stops + 1] = { o, V.color(s.at["stop-color"] or "#000000") or { 0, 0, 0 }, num(s.at["stop-opacity"], 1) }
            end
        end
        local link = from.at["xlink:href"] or from.at.href
        if #stops > 0 or not link then break end
        from = ids[link:sub(2)] or from
    end
    if #stops == 0 then return nil end
    local function at(t)
        t = max(0, min(1, t))
        local a, b = stops[1], stops[#stops]
        for i = 1, #stops do if stops[i][1] <= t then a = stops[i] end end
        for i = #stops, 1, -1 do if stops[i][1] >= t then b = stops[i] end end
        local s = b[1] > a[1] and (t - a[1]) / (b[1] - a[1]) or 0
        return a[2][1] + (b[2][1] - a[2][1]) * s, a[2][2] + (b[2][2] - a[2][2]) * s, a[2][3] + (b[2][3] - a[2][3]) * s, a[3] + (b[3] - a[3]) * s
    end
    local r, g, b, o = at(0.5)
    if not m then return nil, { r, g, b }, o end
    local g_ = node.at
    local t = V.transform(g_.gradientTransform or "")
    if g_.gradientUnits ~= "userSpaceOnUse" then t = times({ bounds[3] - bounds[1], 0, 0, bounds[4] - bounds[2], bounds[1], bounds[2] }, t) end
    t = times(m, t)
    local det = t[1] * t[4] - t[2] * t[3]
    if abs(det) < 1e-9 then return nil, { r, g, b }, o end
    local function v(name, other)
        local s = g_[name]
        return s and num(s, other) / (s:find("%%") and 100 or 1) or other
    end
    local round = node.tag == "radialGradient"
    local x1, y1, x2, y2 = v("x1", 0), v("y1", 0), v("x2", 1), v("y2", 0)
    local cx, cy, rad = v("cx", 0.5), v("cy", 0.5), v("r", 0.5)
    local long = max(1e-9, (x2 - x1) ^ 2 + (y2 - y1) ^ 2)
    return function(px, py)
        local x, y = px / C.k + C.x - t[5], py / C.k + C.y - t[6]
        x, y = (t[4] * x - t[3] * y) / det, (t[1] * y - t[2] * x) / det
        if round then return at(sqrt((x - cx) ^ 2 + (y - cy) ^ 2) / max(1e-9, rad)) end
        return at(((x - x1) * (x2 - x1) + (y - y1) * (y2 - y1)) / long)
    end, { r, g, b }, o
end

local function lay(C, box, v, color, strength, clip, shade)
    local w, h = box[3] - box[1], box[4] - box[2]
    local R, G, B, A, W = C.r, C.g, C.b, C.a, C.w
    local cr, cg, cb = color[1], color[2], color[3]
    local cv, cx, cy, cw = clip and clip.v, clip and clip[1], clip and clip[2], clip and clip[3] - clip[1]
    for y = 0, h - 1 do
        local at, to = y * w, (box[2] + y) * W + box[1]
        local ct = clip and (box[2] + y - cy) * cw + box[1] - cx or 0
        for x = 0, w - 1 do
            local a = v[at + x]
            if a > 0 then
                a = a * strength
                if cv then a = a * cv[ct + x] end
                if a > 0 then
                    if shade then
                        local o
                        cr, cg, cb, o = shade(box[1] + x + 0.5, box[2] + y + 0.5)
                        a = a * o
                    end
                    local i, u = to + x, 1 - a
                    R[i], G[i], B[i], A[i] = cr * a + R[i] * u, cg * a + G[i] * u, cb * a + B[i] * u, a + A[i] * u
                end
            end
        end
    end
end

-- A picture inside the drawing, made smaller by halves until it is less than twice too fine.
local pictures = setmetatable({}, { __mode = "k" })
local function pictureOf(node, fine)
    local levels = pictures[node]
    if levels == nil then
        levels = false
        local code = (node.at.href or node.at["xlink:href"] or ""):match("^data:image/%a+;base64,(.+)$")
        local ok, data = false, nil
        if code then
            ok, data = pcall(function() return love.image.newImageData(love.filesystem.newFileData(love.data.decode("string", "base64", (code:gsub("%s+", ""))), "picture.png")) end)
        end
        if ok then
            local w, h = data:getDimensions()
            local one = { w = w, h = h, r = {}, g = {}, b = {}, a = {} }
            for i = 0, w * h - 1 do
                local r, g, b, a = data:getPixel(i % w, floor(i / w))
                one.r[i], one.g[i], one.b[i], one.a[i] = r * a, g * a, b * a, a
            end
            levels = { one }
        end
        pictures[node] = levels
    end
    if not levels then return nil end
    local level = 1
    while fine >= 2 and levels[level].w > 3 and levels[level].h > 3 do
        local from = levels[level]
        if not levels[level + 1] then
            local w, h = floor(from.w / 2), floor(from.h / 2)
            local to = { w = w, h = h }
            for _, c in ipairs({ "r", "g", "b", "a" }) do
                local a, b = from[c], {}
                for y = 0, h - 1 do for x = 0, w - 1 do
                    local i = y * 2 * from.w + x * 2
                    b[y * w + x] = (a[i] + a[i + 1] + a[i + from.w] + a[i + from.w + 1]) / 4
                end end
                to[c] = b
            end
            levels[level + 1] = to
        end
        level, fine = level + 1, fine / 2
    end
    return levels[level]
end

local function meet(a, b)
    if not b then return a end
    return { max(a[1], b[1]), max(a[2], b[2]), min(a[3], b[3]), min(a[4], b[4]) }
end

local function value(node, name) -- its attribute, with what is live in it worked out
    local live = node.live and node.live[name]
    if live then return (fill(live)) end
    return node.at[name]
end

-- Draws a piece's tree on C.
--   m      its place: a transform into the canvas's units
--   o.bend(x, y)   where a point goes after m (a limb's joint); o.unbend(x, y) where it came from
--   o.swap         { [d] = path }: paths drawn in place of others (a limb's outline)
--   o.clip         { x0, y0, x1, y1, v = coverage }: what of it shows
--   o.skip(node)   leaves an element out
--   o.flat         { r, g, b }: everything in one colour, to tell the pieces of a man apart
function V.draw(C, tree, m, o)
    o = o or {}
    local ids, bend = tree.ids, o.bend
    local k = C.k
    tree.paths = tree.paths or {}

    local last = o.last or {} -- the area drawn last: a lit body fills, clips to and shades the same one
    local function area(path, mat)
        if last.path == path and last.a == mat[1] and last.b == mat[2] and last.c == mat[3] and last.e == mat[5] and last.f == mat[6] then return last.box, last.v end
        local runs = flatten(path, mat, k, not path.ready and bend)
        local box = toPixels(C, runs, not path.ready and bend or nil, 1)
        if box[3] <= box[1] or box[4] <= box[2] then return nil end
        local v = {}
        cover(runs, box, v)
        last.path, last.a, last.b, last.c, last.e, last.f, last.box, last.v = path, mat[1], mat[2], mat[3], mat[5], mat[6], box, v
        return box, v
    end
    local function path_(d, mat, live) -- a swapped one lies where it is, on the canvas
        local other = o.swap and o.swap[d]
        if other then return other, ONE end
        if live then return V.path(d), mat end
        local path = tree.paths[d]
        if not path then path = V.path(d) tree.paths[d] = path end
        return path, mat
    end

    local function clipped(id, mat, clip)
        local node = ids[id]
        if not node then return clip end
        local out
        for _, kid in ipairs(node) do
            local shape = SHAPES[kid.tag]
            local d = shape and (kid.live and kid.live.d and fill(kid.live.d) or shape(kid.at))
            if d then
                local path, own = path_(d, kid.at.transform and times(mat, V.transform(value(kid, "transform"))) or mat, kid.live)
                local box, v = area(path, own)
                if box then
                    if not out then out = { box[1], box[2], box[3], box[4], v = v }
                    else -- more than one shape: all of them together
                        local all = { min(out[1], box[1]), min(out[2], box[2]), max(out[3], box[3]), max(out[4], box[4]), v = {} }
                        local w = all[3] - all[1]
                        zeros(all.v, w * (all[4] - all[2]))
                        for _, part in ipairs({ out, { box[1], box[2], box[3], box[4], v = v } }) do
                            local pw = part[3] - part[1]
                            for y = part[2], part[4] - 1 do for x = part[1], part[3] - 1 do
                                local i = (y - all[2]) * w + x - all[1]
                                all.v[i] = max(all.v[i], part.v[(y - part[2]) * pw + x - part[1]])
                            end end
                        end
                        out = all
                    end
                end
            end
        end
        if not out then return { 0, 0, 0, 0, v = {} } end
        if not clip then return out end
        local both = meet(out, clip)
        both.v = {}
        local w, ow, cw = both[3] - both[1], out[3] - out[1], clip[3] - clip[1]
        for y = both[2], both[4] - 1 do
            local at, ot, ct = (y - both[2]) * w - both[1], (y - out[2]) * ow - out[1], (y - clip[2]) * cw - clip[1]
            for x = both[1], both[3] - 1 do both.v[at + x] = out.v[ot + x] * clip.v[ct + x] end
        end
        return both
    end

    local function paint(text, box, mat, path)
        if o.flat then return o.flat, 1, nil end
        local id = text and text:match("^url%(#([^)]+)%)")
        if not id then return V.color(text), 1, nil end
        local node = ids[id]
        if not node then return nil end
        local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
        for _, run in ipairs(flatten(path, ONE, 1)) do
            for j = 1, #run, 2 do x0, y0, x1, y1 = min(x0, run[j]), min(y0, run[j + 1]), max(x1, run[j]), max(y1, run[j + 1]) end
        end
        local shade, middle, strong = gradient(node, ids, C, box, not bend and mat or nil, { x0, y0, x1, y1 })
        return middle, shade and 1 or strong, shade
    end

    -- A shape with a blur over it, its fill under its line and both blurred together. Nothing fine is left of it, so it is
    -- worked out on a half or a quarter of the pixels and spread over all of them when it is laid down.
    local function soft(path, own, style, scale, half, sigma, strength, clip)
        local f = sigma >= 7 and 4 or sigma >= 2.6 and 2 or 1
        local D = { x = C.x, y = C.y, k = k / f, w = ceil(C.w / f), h = ceil(C.h / f) }
        local bending = not path.ready and bend or nil
        local fills = style.fill and style.fill ~= "none" and #path > 0
        local reach = ceil(sigma / f * 2.6)
        local runs = flatten(path, own, k / f, bending, f)
        local box = toPixels(D, runs, bending, ceil(half / f) + reach + 1)
        if clip then -- a blur needs what lies round it
            box = meet(box, { floor(clip[1] / f) - reach, floor(clip[2] / f) - reach, ceil(clip[3] / f) + reach, ceil(clip[4] / f) + reach })
        end
        local w, h = box[3] - box[1], box[4] - box[2]
        if w <= 0 or h <= 0 then return end
        local fillColor = fills and paint(style.fill, box, own, path)
        local lineColor = half > 0 and paint(style.stroke, box, own, path)
        local inner, line = buffer("inner", w * h), buffer("stroke", w * h)
        if fillColor then cover(runs, box, inner) end
        if lineColor then
            strokes(dashes(runs, style, scale * k / f), box, half / f, line, style["stroke-linecap"] == "butt")
            if fillColor then for i = 0, w * h - 1 do inner[i] = inner[i] * (1 - line[i]) end end
            blur(line, w, h, sigma / f)
        end
        if fillColor then blur(inner, w, h, sigma / f) end
        if not (fillColor or lineColor) then return end
        local seen = { box[1] * f, box[2] * f, min(C.w, box[3] * f), min(C.h, box[4] * f) }
        if clip then seen = meet(seen, clip) end
        local fr, fg, fb, lr, lg, lb = 0, 0, 0, 0, 0, 0
        if fillColor then fr, fg, fb = fillColor[1], fillColor[2], fillColor[3] end
        if lineColor then lr, lg, lb = lineColor[1], lineColor[2], lineColor[3] end
        local fs, ls = fillColor and strength * num(style["fill-opacity"], 1) or 0, lineColor and strength * num(style["stroke-opacity"], 1) or 0
        local R, G, B, A = C.r, C.g, C.b, C.a
        local rowF, rowL = buffer("rowF", w + 1), buffer("rowL", w + 1)
        local cv, cw = clip and clip.v, clip and clip[3] - clip[1]
        for py = seen[2], seen[4] - 1 do
            local y = max(0, min(h - 1, (py + 0.5) / f - 0.5 - box[2]))
            local y0 = floor(y)
            local up, down = y0 * w, min(h - 1, y0 + 1) * w
            y = y - y0
            for x = 0, w - 1 do
                rowF[x] = fs > 0 and inner[up + x] * (1 - y) + inner[down + x] * y or 0
                rowL[x] = ls > 0 and line[up + x] * (1 - y) + line[down + x] * y or 0
            end
            rowF[w], rowL[w] = rowF[w - 1], rowL[w - 1]
            local ct = cv and (py - clip[2]) * cw - clip[1]
            for px = seen[1], seen[3] - 1 do
                local c = cv and cv[ct + px] or 1
                if c > 0 then
                    local x = max(0, min(w - 1, (px + 0.5) / f - 0.5 - box[1]))
                    local x0 = floor(x)
                    x = x - x0
                    local fa, la = (rowF[x0] * (1 - x) + rowF[x0 + 1] * x) * fs * c, (rowL[x0] * (1 - x) + rowL[x0 + 1] * x) * ls * c
                    local a = fa + la
                    if a > 0 then
                        if a > 1 then fa, la, a = fa / a, la / a, 1 end
                        local at, u = py * C.w + px, 1 - a
                        R[at], G[at], B[at], A[at] = fr * fa + lr * la + R[at] * u, fg * fa + lg * la + G[at] * u, fb * fa + lb * la + B[at] * u, a + A[at] * u
                    end
                end
            end
        end
    end

    local function shape(node, d, mat, style, strength, clip)
        local path, own = path_(d, mat, node.live)
        local scale = sqrt(abs(mat[1] * mat[4] - mat[2] * mat[3]))
        local sigma = 0
        local filter = value(node, "filter")
        local id = filter and filter:match("^url%(#([^)]+)%)")
        if id and ids[id] then
            for _, kid in ipairs(ids[id]) do if kid.tag == "feGaussianBlur" then sigma = num(kid.at.stdDeviation, 0) * scale * k end end
        end
        local half = style.stroke and style.stroke ~= "none" and num(style["stroke-width"], 1) * scale * k / 2 or 0
        if sigma >= 0.15 then return soft(path, own, style, scale, half, sigma, strength, clip) end
        -- what of the box `box` shows through the clip, with v's numbers for it
        local function through(box, v)
            local seen = meet(box, clip)
            if seen[3] <= seen[1] or seen[4] <= seen[2] then return nil end
            if not clip or seen[1] == box[1] and seen[2] == box[2] and seen[3] == box[3] and seen[4] == box[4] then return box, v end
            local w, bw = seen[3] - seen[1], box[3] - box[1]
            local part = buffer("part", w * (seen[4] - seen[2]))
            for y = seen[2], seen[4] - 1 do
                local at, bt = (y - seen[2]) * w - seen[1], (y - box[2]) * bw - box[1]
                for x = seen[1], seen[3] - 1 do part[at + x] = v[bt + x] end
            end
            return seen, part
        end
        if style.fill and style.fill ~= "none" and #path > 0 then
            local box, v = area(path, own)
            local seen, part
            if box then seen, part = through(box, v) end
            if seen then
                local color, strong, shade = paint(style.fill, box, own, path)
                if color then lay(C, seen, part, color, strength * num(style["fill-opacity"], 1) * strong, clip, shade) end
            end
        end
        if half > 0 then
            local bending = not path.ready and bend or nil
            local runs = flatten(path, own, k, bending)
            local box = toPixels(C, runs, bending, ceil(half) + 1)
            if clip then box = meet(box, clip) end
            if box[3] <= box[1] or box[4] <= box[2] then return end
            local color = paint(style.stroke, box, own, path)
            if color then
                local v = buffer("stroke", (box[3] - box[1]) * (box[4] - box[2]))
                strokes(dashes(runs, style, scale * k), box, half, v, style["stroke-linecap"] == "butt")
                lay(C, box, v, color, strength * num(style["stroke-opacity"], 1), clip)
            end
        end
    end

    local function picture(node, mat, strength, clip)
        local at = node.at
        local x, y, w, h = num(at.x, 0), num(at.y, 0), num(at.width, 0), num(at.height, 0)
        local det = mat[1] * mat[4] - mat[2] * mat[3]
        if w <= 0 or h <= 0 or abs(det) < 1e-9 then return end
        local full = pictureOf(node, 1)
        if not full then return end
        local p = pictureOf(node, full.w / w / (sqrt(abs(det)) * k))
        local box = toPixels(C, flatten(V.path(("M%g %gh%gv%gh%gz"):format(x, y, w, h, -w)), mat, k, bend), bend, 1)
        if clip then box = meet(box, clip) end
        local R, G, B, A, pr, pg, pb, pa, pw, ph = C.r, C.g, C.b, C.a, p.r, p.g, p.b, p.a, p.w, p.h
        local cw, back = clip and clip[3] - clip[1], o.unbend
        for py = box[2], box[4] - 1 do
            for px = box[1], box[3] - 1 do
                local ux, uy = (px + 0.5) / k + C.x, (py + 0.5) / k + C.y
                if bend then ux, uy = back(ux, uy) end
                ux, uy = ux - mat[5], uy - mat[6]
                ux, uy = (mat[4] * ux - mat[3] * uy) / det, (mat[1] * uy - mat[2] * ux) / det
                ux, uy = (ux - x) / w * pw - 0.5, (uy - y) / h * ph - 0.5
                if ux > -1 and uy > -1 and ux < pw and uy < ph then
                    local ix, iy = floor(ux), floor(uy)
                    local fx, fy = ux - ix, uy - iy
                    local r, g, b, a = 0, 0, 0, 0
                    for q = 0, 3 do
                        local qx, qy = ix + q % 2, iy + (q > 1 and 1 or 0)
                        if qx >= 0 and qy >= 0 and qx < pw and qy < ph then
                            local s, i = (q % 2 == 1 and fx or 1 - fx) * (q > 1 and fy or 1 - fy), qy * pw + qx
                            r, g, b, a = r + pr[i] * s, g + pg[i] * s, b + pb[i] * s, a + pa[i] * s
                        end
                    end
                    if a > 0 then
                        local s = strength
                        if clip then s = s * clip.v[(py - clip[2]) * cw + px - clip[1]] end
                        local i, u = py * C.w + px, 1 - a * s
                        if o.flat then r, g, b = o.flat[1] * a, o.flat[2] * a, o.flat[3] * a end
                        R[i], G[i], B[i], A[i] = r * s + R[i] * u, g * s + G[i] * u, b * s + B[i] * u, a * s + A[i] * u
                    end
                end
            end
        end
    end

    local function walk(node, mat, style, strength, clip)
        for i = 1, #node do
            local kid = node[i]
            local at = kid.at
            local makes = SHAPES[kid.tag]
            if (makes or kid.tag == "g" or kid.tag == "svg" or kid.tag == "image") and at.display ~= "none" and not (o.skip and o.skip(kid)) then
                local own = strength * num(value(kid, "opacity"), 1)
                if own > 0.001 then
                    local t = value(kid, "transform")
                    local now = t and times(mat, V.transform(t)) or mat
                    local looks = style
                    for q = 1, #INHERIT do
                        local name = INHERIT[q]
                        if at[name] or kid.live and kid.live[name] then
                            if looks == style then looks = {} for n, v in pairs(style) do looks[n] = v end end
                            looks[name] = value(kid, name)
                        end
                    end
                    if at["fill-opacity"] or at["stroke-opacity"] then
                        if looks == style then looks = {} for n, v in pairs(style) do looks[n] = v end end
                        looks["fill-opacity"], looks["stroke-opacity"] = at["fill-opacity"] or looks["fill-opacity"], at["stroke-opacity"] or looks["stroke-opacity"]
                    end
                    local inside = clip
                    local id = at["clip-path"] and at["clip-path"]:match("^url%(#([^)]+)%)")
                    if id then inside = clipped(id, now, clip) end
                    if not (inside and inside[3] <= inside[1]) then
                        if kid.tag == "image" then picture(kid, now, own, inside)
                        elseif makes then
                            local d = kid.live and kid.live.d and fill(kid.live.d) or makes(at)
                            if d then shape(kid, d, now, looks, own, inside) end
                        else walk(kid, now, looks, own, inside) end
                    end
                end
            end
        end
    end
    walk(tree, m or ONE, START, 1, o.clip)
end

-- What of a tree lies where: calls see(path, m, half, node) for every shape that is drawn, half: half its line and its blur.
-- live: as it is with the values of the moment, not as its plain attributes have it.
function V.walk(tree, see, live)
    local function go(node, m, line, wide)
        for _, kid in ipairs(node) do
            local at = kid.at
            local makes = SHAPES[kid.tag]
            if (makes or kid.tag == "g" or kid.tag == "image") and at.display ~= "none" then
                local t = live and value(kid, "transform") or at.transform
                local now = t and times(m, V.transform(t)) or m
                local l, w = at.stroke or line, num(at["stroke-width"], wide)
                if kid.tag == "g" then go(kid, now, l, w)
                else
                    local d = live and kid.live and kid.live.d and fill(kid.live.d) or makes and makes(at) or not makes and SHAPES.rect(at)
                    if d then see(V.path(d), now, (l and l ~= "none" and w / 2 or 0) * sqrt(abs(now[1] * now[4] - now[2] * now[3])), kid, d) end
                end
            end
        end
    end
    go(tree, ONE, nil, 1)
end

-- The box round everything a piece draws: x0, y0, x1, y1. With the values of the moment (V.live), so set those first.
function V.bounds(tree)
    if tree.box then return unpack(tree.box) end
    local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
    V.walk(tree, function(path, m, half)
        for _, run in ipairs(flatten(path, m, 1)) do
            for i = 1, #run, 2 do
                x0, y0, x1, y1 = min(x0, run[i] - half), min(y0, run[i + 1] - half), max(x1, run[i] + half), max(y1, run[i + 1] + half)
            end
        end
    end, tree.alive)
    if x1 < x0 then x0, y0, x1, y1 = 0, 0, 0, 0 end
    local box = { x0 - 0.5, y0 - 0.5, x1 + 0.5, y1 + 0.5 }
    if not tree.alive then tree.box = box end
    return unpack(box)
end

-- The canvas as pixels, their colours not multiplied by alpha, as PNG files have them.
function V.pixels(C)
    local data = love.image.newImageData(C.w, C.h)
    local R, G, B, A, W = C.r, C.g, C.b, C.a, C.w
    data:mapPixel(function(x, y)
        local i = y * W + x
        local a = A[i]
        if a <= 0 then return 0, 0, 0, 0 end
        return R[i] / a, G[i] / a, B[i] / a, a
    end)
    return data
end

return V
