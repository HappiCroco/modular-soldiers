-- =============================================================================
-- CHANGING SVG TEXT: what the soldier editor's Drawing view does to parts.svg. Every change
-- is made in the text itself, so what nobody touched stays as it was written.
--   E.open(text)     its elements, as script_svg.lua reads them, each with its parent and number
--   E.things(root)   what can be picked: named groups (a pouch, a fold), and shapes that lie alone
--   E.own(thing)     the shapes a thing is made of, without the things that lie on it
-- An edit is { from, to, new }; E.apply(text, edits) makes several at once.
-- =============================================================================
local E = {}
local V -- script_svg.lua
local function S() V = soldierSvg return V end

local HOLDERS = { defs = true, clipPath = true, filter = true, linearGradient = true, radialGradient = true, title = true, desc = true, metadata = true, style = true, mask = true }

function E.open(text)
    local root = S().tree(text)
    root.text, root.nodes = text, {}
    local function go(node)
        for i, kid in ipairs(node) do
            kid.parent, kid.index = node, i
            root.nodes[#root.nodes + 1] = kid
            kid.number = #root.nodes
            go(kid)
        end
    end
    go(root)
    return root
end

local function hidden(node) -- inside of defs and the like
    local up = node
    while up do if HOLDERS[up.tag] then return true end up = up.parent end
    return false
end
local function drawn(node) return V.SHAPES[node.tag] or node.tag == "image" or node.tag == "use" end
local function alive(node) for name, value in pairs(node.at) do if name:find("^data%-") and value:find("{", 1, true) then return true end end return false end
E.alive = alive

-- { node, depth }, from the bottom to the top
function E.things(root)
    local out = {}
    local function go(node, depth, inNamed)
        for _, kid in ipairs(node) do
            if not HOLDERS[kid.tag] then
                local name = kid.at["data-name"]
                if #kid > 0 or kid.tag == "g" then
                    if name or alive(kid) then
                        out[#out + 1] = { node = kid, depth = depth }
                        go(kid, depth + 1, name ~= nil)
                    else go(kid, depth, inNamed) end
                elseif drawn(kid) and (name or not inNamed) then out[#out + 1] = { node = kid, depth = depth } end
            end
        end
    end
    go(root, 0, false)
    return out
end
-- The thing a shape belongs to
function E.thing(node)
    local best = nil
    local up = node
    while up and up.parent do
        if up.at["data-name"] then return up end
        if alive(up) and not best then best = up end
        up = up.parent
    end
    return best or node
end

-- The shapes a thing has itself. An outline in its <defs> that others <use> is one of them, and stands for those.
function E.own(thing)
    local out = {}
    if V.SHAPES[thing.tag] or thing.tag == "image" then return { thing } end
    local function go(node, defs)
        for _, kid in ipairs(node) do
            if kid.at["data-name"] and not defs then -- a thing of its own
            elseif kid.tag == "defs" then go(kid, true)
            elseif V.SHAPES[kid.tag] or kid.tag == "image" then out[#out + 1] = kid
            elseif not HOLDERS[kid.tag] then go(kid, defs) end
        end
    end
    go(thing, false)
    return out
end

-- ------------------------------------------------------------------ the text
function E.apply(text, edits)
    table.sort(edits, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
    local out, at = {}, 1
    for _, e in ipairs(edits) do
        if e[1] >= at then
            out[#out + 1] = text:sub(at, e[1] - 1)
            out[#out + 1] = e[3]
            at = e[2] + 1
        end
    end
    out[#out + 1] = text:sub(at)
    return table.concat(out)
end
local function safe(value) return (value:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
-- A start tag with an attribute changed, added, or (value nil) taken out
function E.tag(tag, name, value)
    local look = "(%s)" .. name:gsub("%-", "%%-") .. "%s*=%s*([\"'])(.-)%2"
    local a, b, space = tag:find(look)
    if a then return tag:sub(1, a - 1) .. (value and space .. name .. '="' .. safe(value) .. '"' or "") .. tag:sub(b + 1) end
    if not value then return tag end
    return (tag:gsub("%s*(/?>)$", function(close) return " " .. name .. '="' .. safe(value) .. '"' .. close end))
end
function E.set(text, node, values) -- values: { name = value or false }
    local tag = text:sub(node.from, node.to)
    for name, value in pairs(values) do tag = E.tag(tag, name, value or nil) end
    return { node.from, node.to, tag }
end

-- ------------------------------------------------------------------ paths
local NEED = { M = 2, L = 2, H = 1, V = 1, C = 6, S = 4, Q = 4, T = 2, A = 7, Z = 0 }
-- A path as commands with places from the origin: M L C Q A Z only.
function E.path(d)
    local out = {}
    local x, y, sx, sy, px, py, last = 0, 0, 0, 0, nil, nil, ""
    for letter, rest in d:gmatch("([%a])([^%a]*[eE]?[^%a]*)") do
        if letter == "A" or letter == "a" then
            rest = rest:gsub("([%d%.%-+]+[%s,]+[%d%.%-+]+[%s,]+[%d%.%-+]+[%s,]+)([01])[%s,]*([01])[%s,]*", "%1 %2 %3 ")
        end
        local n, i = {}, 1
        for v in rest:gmatch("[-+]?%d*%.?%d+[eE]?[-+]?%d*") do n[#n + 1] = tonumber(v) or tonumber(v:match("^[-+]?%d*%.?%d+")) end
        local kind, own = letter:upper(), letter:lower() == letter
        local need = NEED[kind]
        if not need then break end
        repeat
            if need > 0 and not n[i + need - 1] then break end
            local bx, by = own and x or 0, own and y or 0
            local c
            if kind == "Z" then c = { "Z" } x, y = sx, sy
            elseif kind == "H" then c = { "L", n[i] + bx, y }
            elseif kind == "V" then c = { "L", x, n[i] + by }
            elseif kind == "A" then c = { "A", n[i + 5] + bx, n[i + 6] + by, rx = n[i], ry = n[i + 1], turn = n[i + 2], large = n[i + 3], sweep = n[i + 4] }
            elseif kind == "S" then
                local fx, fy = x, y
                if last == "C" or last == "S" then fx, fy = 2 * x - px, 2 * y - py end
                c = { "C", fx, fy, n[i] + bx, n[i + 1] + by, n[i + 2] + bx, n[i + 3] + by }
            elseif kind == "T" then
                local fx, fy = x, y
                if last == "Q" or last == "T" then fx, fy = 2 * x - px, 2 * y - py end
                c = { "Q", fx, fy, n[i] + bx, n[i + 1] + by }
            else
                c = { kind }
                for j = 0, need - 1, 2 do c[#c + 1], c[#c + 2] = n[i + j] + bx, n[i + j + 1] + by end
            end
            if kind ~= "Z" then
                x, y = c[#c - 1], c[#c]
                if #c >= 5 then px, py = c[#c - 3], c[#c - 2] end
            end
            if kind == "M" then sx, sy = x, y end
            out[#out + 1] = c
            last = kind
            if kind == "M" then kind = "L" end
            i = i + need
        until need == 0 or i > #n
    end
    return out
end
local function n2(v)
    local s = ("%.2f"):format(v):gsub("0+$", ""):gsub("%.$", "")
    return s == "-0" and "0" or s
end
E.number = n2
function E.text(path)
    local out = {}
    for _, c in ipairs(path) do
        local n = {}
        if c[1] == "A" then n = { n2(c.rx), n2(c.ry), n2(c.turn), n2(c.large), n2(c.sweep) } end
        for i = 2, #c do n[#n + 1] = n2(c[i]) end
        out[#out + 1] = c[1] .. table.concat(n, " ")
    end
    return table.concat(out)
end
-- Its points: { c = command, i = where in it, x, y, on = lies on the line, of = the point on the line it pulls at }
function E.points(path)
    local out, last, first = {}, nil, nil
    for at, c in ipairs(path) do
        local n = #c
        if n > 1 then
            local on = { c = at, i = n - 1, x = c[n - 1], y = c[n], on = true }
            if c[1] == "M" then first = on end
            if c[1] == "C" then
                out[#out + 1] = { c = at, i = 2, x = c[2], y = c[3], of = last }
                out[#out + 1] = { c = at, i = 4, x = c[4], y = c[5], of = on }
            elseif c[1] == "Q" then out[#out + 1] = { c = at, i = 2, x = c[2], y = c[3], of = last, to = on } end
            out[#out + 1] = on
            last = on
        elseif last and first and last ~= first and math.abs(last.x - first.x) + math.abs(last.y - first.y) < 0.02 then
            last.twin, first.twin = first, last -- a closed line that ends where it began: one point
        end
    end
    return out
end
-- Pulls the point at (x, y) by (dx, dy), and those within `reach` along, the nearer the more; every curve keeps its bend.
-- control: it is a handle of a curve, which moves alone.
function E.pull(d, x, y, dx, dy, reach, control)
    local path, share = E.path(d), {}
    local points = E.points(path)
    for i, p in ipairs(points) do
        local far = math.sqrt((p.x - x) ^ 2 + (p.y - y) ^ 2)
        if far < 0.03 then share[p] = (p.on or false) == not control and 1 or 0
        elseif control or not p.on or reach <= 0 or far >= reach then share[p] = 0
        else local u = 1 - far / reach share[p] = u * u * (3 - 2 * u) end
    end
    for _, p in ipairs(points) do
        local k = share[p]
        if not p.on and not control then
            k = p.of and share[p.of] or 0
            if p.to then k = (k + share[p.to]) / 2 end
        end
        local c = path[p.c]
        c[p.i], c[p.i + 1] = c[p.i] + dx * k, c[p.i + 1] + dy * k
    end
    return E.text(path)
end
-- A fold is two thin leaves with the same ends: { ax, ay, middle x, y, bx, by } of one of them, and pulling at "a", "b" or "middle".
function E.leaf(d)
    local a, c, b
    for _, p in ipairs(E.points(E.path(d))) do if not a then a = p elseif not p.on then c = c or p elseif not b then b = p end end
    if not (a and b and c) or #E.path(d) > 4 then return nil end
    return { a.x, a.y, (a.x + 2 * c.x + b.x) / 4, (a.y + 2 * c.y + b.y) / 4, b.x, b.y }
end
function E.bendLeaf(d, what, dx, dy)
    local path, leaf = E.path(d), E.leaf(d)
    for _, p in ipairs(E.points(path)) do
        local k
        if p.on then
            local nearA = (p.x - leaf[1]) ^ 2 + (p.y - leaf[2]) ^ 2 < (p.x - leaf[5]) ^ 2 + (p.y - leaf[6]) ^ 2
            k = what == (nearA and "a" or "b") and 1 or 0
        else k = what == "middle" and 2 or 0.5 end
        path[p.c][p.i], path[p.c][p.i + 1] = path[p.c][p.i] + dx * k, path[p.c][p.i + 1] + dy * k
    end
    return E.text(path)
end
-- One more point on the line, in the middle of the stretch next to (x, y). nil when it has none near.
function E.divide(d, x, y, near)
    local path = E.path(d)
    local best, far, at = nil, near, nil
    local px, py, sx, sy = 0, 0, 0, 0
    local function curve(c, t)
        local u = 1 - t
        if c[1] == "C" then return u ^ 3 * px + 3 * u * u * t * c[2] + 3 * u * t * t * c[4] + t ^ 3 * c[6], u ^ 3 * py + 3 * u * u * t * c[3] + 3 * u * t * t * c[5] + t ^ 3 * c[7] end
        if c[1] == "Q" then return u * u * px + 2 * u * t * c[2] + t * t * c[4], u * u * py + 2 * u * t * c[3] + t * t * c[5] end
        local ex, ey = c[2] or sx, c[3] or sy
        return px + (ex - px) * t, py + (ey - py) * t
    end
    for i, c in ipairs(path) do
        if c[1] == "M" then sx, sy = c[2], c[3]
        elseif c[1] ~= "A" then
            for j = 1, 15 do
                local cx, cy = curve(c, j / 16)
                local off = math.sqrt((cx - x) ^ 2 + (cy - y) ^ 2)
                if off < far then best, far, at = { i, j / 16, px, py, sx, sy }, off, c end
            end
        end
        if #c > 1 then px, py = c[#c - 1], c[#c] else px, py = sx, sy end
    end
    if not best then return nil end
    local i, t = best[1], best[2]
    px, py, sx, sy = best[3], best[4], best[5], best[6]
    local function mix(ax, ay, bx, by) return ax + (bx - ax) * t, ay + (by - ay) * t end
    local c = at
    if c[1] == "C" then
        local ax, ay = mix(px, py, c[2], c[3])
        local bx, by = mix(c[2], c[3], c[4], c[5])
        local ex, ey = mix(c[4], c[5], c[6], c[7])
        local fx, fy = mix(ax, ay, bx, by)
        local gx, gy = mix(bx, by, ex, ey)
        local mx, my = mix(fx, fy, gx, gy)
        path[i] = { "C", ax, ay, fx, fy, mx, my }
        table.insert(path, i + 1, { "C", gx, gy, ex, ey, c[6], c[7] })
    elseif c[1] == "Q" then
        local ax, ay = mix(px, py, c[2], c[3])
        local bx, by = mix(c[2], c[3], c[4], c[5])
        local mx, my = mix(ax, ay, bx, by)
        path[i] = { "Q", ax, ay, mx, my }
        table.insert(path, i + 1, { "Q", bx, by, c[4], c[5] })
    else
        local mx, my = curve(c, t)
        table.insert(path, i, { "L", mx, my })
    end
    return E.text(path)
end
-- Takes the point on the line at (x, y) out. nil when too few would be left.
function E.without(d, x, y)
    local path = E.path(d)
    local count, at = 0, nil
    for i, c in ipairs(path) do
        if #c > 1 then
            count = count + 1
            if not at and i > 1 and math.abs(c[#c - 1] - x) + math.abs(c[#c] - y) < 0.05 then at = i end
        end
    end
    if not at or count <= 3 then return nil end
    local c, after = path[at], path[at + 1]
    if after and after[1] == "C" and c[1] == "C" then after[2], after[3] = c[2], c[3] end
    if not (after and #after > 1) then -- the last one: the line ends, or closes, at the one before
        local first = path[1]
        if after and math.abs(first[2] - x) + math.abs(first[3] - y) < 0.05 then return nil end
    end
    table.remove(path, at)
    return E.text(path)
end

-- ------------------------------------------------------------------ places
local ONE = { 1, 0, 0, 1, 0, 0 }
-- From a node's own numbers to the piece's
function E.matrix(node)
    local m, chain, up = ONE, {}, node
    while up and up.parent do chain[#chain + 1] = up up = up.parent end
    for i = #chain, 1, -1 do local t = chain[i].at.transform if t then m = V.times(m, V.transform(t)) end end
    return m
end
function E.into(m, x, y) return m[1] * x + m[3] * y + m[5], m[2] * x + m[4] * y + m[6] end
function E.back(m, x, y, only) -- only: a direction
    if not only then x, y = x - m[5], y - m[6] end
    local det = m[1] * m[4] - m[2] * m[3]
    return (m[4] * x - m[3] * y) / det, (m[1] * y - m[2] * x) / det
end

local function num(v, other) return tonumber(v and v:match("^%s*([-+]?[%d.]+[eE]?[-+]?%d*)")) or other or 0 end
local PLACES = { rect = { "x", "y" }, image = { "x", "y" }, circle = { "cx", "cy" }, ellipse = { "cx", "cy" }, line = { "x1", "y1", "x2", "y2" } }
local function each(points, fn) return (points:gsub("([-+]?[%d.]+[eE]?[-+]?%d*)[%s,]+([-+]?[%d.]+[eE]?[-+]?%d*)", function(x, y) local a, b = fn(tonumber(x), tonumber(y)) return n2(a) .. " " .. n2(b) end)) end

-- Moves a thing and all that lies on it by (dx, dy) of the piece. Returns the edits.
function E.shift(text, thing, dx, dy)
    local edits = {}
    local function go(node, x, y)
        local t, live = node.at.transform, node.at["data-transform"]
        local function further(t)
            local a, b, rest = t:match("^%s*translate%(%s*([-+%d.eE]+)[%s,]+([-+%d.eE]+)%s*%)(.*)$")
            if a then return ("translate(%s %s)%s"):format(n2(tonumber(a) + x), n2(tonumber(b) + y), rest) end
            return ("translate(%s %s) %s"):format(n2(x), n2(y), t)
        end
        if t or live or node.at["data-d"] then edits[#edits + 1] = E.set(text, node, { transform = further(t or ""), ["data-transform"] = live and further(live) })
        elseif node.tag == "path" then edits[#edits + 1] = E.set(text, node, { d = E.moved(node.at.d or "", x, y) })
        elseif PLACES[node.tag] then
            local new = {}
            for i, name in ipairs(PLACES[node.tag]) do new[name] = n2(num(node.at[name]) + (i % 2 == 1 and x or y)) end
            edits[#edits + 1] = E.set(text, node, new)
        elseif node.at.points then edits[#edits + 1] = E.set(text, node, { points = each(node.at.points, function(a, b) return a + x, b + y end) })
        elseif node.tag ~= "use" and node.tag ~= "filter" then for _, kid in ipairs(node) do go(kid, x, y) end end
    end
    local x, y = E.back(E.matrix(thing.parent), dx, dy, true)
    go(thing, x, y)
    return edits
end
function E.moved(d, x, y)
    local path = E.path(d)
    for _, c in ipairs(path) do for i = 2, #c do c[i] = c[i] + (i % 2 == 0 and x or y) end end
    return E.text(path)
end

-- What is worked out for each pose, as it is in the usual one, goes into the plain attributes too: other programs show those, and
-- the mouse finds things by them.
function E.plain(text, own)
    local root, edits = E.open(text), {}
    V.live(nil, own)
    for _, node in ipairs(root.nodes) do
        local new = {}
        for _, name in ipairs({ "d", "transform" }) do
            local live = node.at["data-" .. name]
            local now, wrong
            if live then now, wrong = V.fill(live) end
            if now and not wrong then new[name] = now end
        end
        if next(new) then edits[#edits + 1] = E.set(text, node, new) end
    end
    V.live()
    return E.apply(text, edits)
end

-- The same drawing seen in a mirror (x becomes -x), with names of its own.
function E.mirror(text, from, to)
    local root, edits = E.open(text), {}
    local function go(node)
        local at, new = node.at, {}
        if at.transform then
            local m = V.transform(at.transform)
            new.transform = ("matrix(%s)"):format(table.concat({ n2(m[1]), n2(-m[2]), n2(-m[3]), n2(m[4]), n2(-m[5]), n2(m[6]) }, " "))
        end
        if node.tag == "path" and at.d then
            local path = E.path(at.d)
            for _, c in ipairs(path) do
                for i = 2, #c, 2 do c[i] = -c[i] end
                if c[1] == "A" then c.sweep, c.turn = 1 - c.sweep, -c.turn end
            end
            new.d = E.text(path)
        elseif node.tag == "rect" then new.x = n2(-num(at.x) - num(at.width))
        elseif node.tag == "image" then new.transform = (new.transform and new.transform .. " " or "") .. "scale(-1 1)"
        elseif node.tag == "circle" or node.tag == "ellipse" then new.cx = n2(-num(at.cx))
        elseif node.tag == "line" then new.x1, new.x2 = n2(-num(at.x1)), n2(-num(at.x2))
        elseif at.points then new.points = each(at.points, function(x, y) return -x, y end) end
        if next(new) then edits[#edits + 1] = E.set(text, node, new) end
        for _, kid in ipairs(node) do go(kid) end
    end
    for _, kid in ipairs(root) do go(kid) end
    return E.rename(E.apply(text, edits), from, to)
end
-- Every id in a text gets another name, so that two copies of a drawing keep to their own outlines.
function E.rename(text, from, to)
    local names = {}
    for id in text:gmatch("%sid%s*=%s*\"([^\"]+)\"") do
        local new = from and id:find(from, 1, true) and id:gsub(from:gsub("%p", "%%%0"), (to:gsub("%%", "%%%%")), 1) or (to or "n") .. "_" .. id
        names[id] = new
    end
    text = text:gsub("(%sid%s*=%s*\")([^\"]+)", function(a, id) return a .. (names[id] or id) end)
    text = text:gsub("(url%(#)([^)]+)", function(a, id) return a .. (names[id] or id) end)
    return (text:gsub("(href%s*=%s*\"#)([^\"]+)", function(a, id) return a .. (names[id] or id) end))
end
function E.free(text, stem) -- a beginning for ids that nothing in the text has
    local n = 1
    while text:find(stem .. "x" .. n .. "_", 1, true) do n = n + 1 end
    return stem .. "x" .. n .. "_"
end

-- Whether every element of a text is closed, and nothing is closed that wasn't opened
function E.sound(text)
    local open = {}
    for close, tag, rest in text:gsub("<!%-%-.-%-%->", ""):gmatch("<(/?)([%a][%w:%-]*)([^<>]*)>") do
        if close == "/" then if table.remove(open) ~= tag then return false end
        elseif rest:sub(-1) ~= "/" then open[#open + 1] = tag end
    end
    return #open == 0 and select(2, text:gsub("<", "")) == select(2, text:gsub(">", ""))
end
-- Where something new goes in: on the lit body of a solid, inside its outline; else behind the thing.
function E.place(text, thing)
    for i = #thing, 1, -1 do
        local kid = thing[i]
        if kid.tag == "g" and kid.at["clip-path"] then return kid.last - #text:sub(kid.to + 1, kid.last):match("</[^<]*$") + 1, kid end
    end
    return thing.last + 1, thing.parent
end

-- A shape that isn't a path as one, so that its points can be dragged
function E.asPath(text, node)
    local make = V.SHAPES[node.tag]
    if not make or node.tag == "path" then return nil end
    local tag = text:sub(node.from, node.to):gsub("^<" .. node.tag, "<path", 1)
    for _, name in ipairs({ "x", "y", "width", "height", "rx", "ry", "cx", "cy", "r", "x1", "y1", "x2", "y2", "points" }) do tag = E.tag(tag, name, nil) end
    tag = E.tag(tag, "d", E.text(E.path(make(node.at))))
    local rest = text:sub(node.to + 1, node.last):gsub("</" .. node.tag .. "%s*>$", "</path>")
    return { node.from, node.last, tag .. rest }
end

-- ------------------------------------------------------------------ colours
local function rgb(hex) return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 } end
local function hex(c) return ("%02x%02x%02x"):format(math.max(0, math.min(255, c[1] * 255 + 0.5)), math.max(0, math.min(255, c[2] * 255 + 0.5)), math.max(0, math.min(255, c[3] * 255 + 0.5))) end
local function light(c) return c[1] * 0.3 + c[2] * 0.59 + c[3] * 0.11 end
-- The shade `c` of cloth `was`, when that cloth is `now`: as much darker or lighter as before
function E.shade(c, was, now)
    local a, x, y, out = rgb(c), rgb(was), rgb(now), {}
    for i = 1, 3 do
        if a[i] <= x[i] then out[i] = y[i] * a[i] / math.max(0.004, x[i]) else out[i] = 1 - (1 - a[i]) * (1 - y[i]) / math.max(0.004, 1 - x[i]) end
    end
    return hex(out)
end
local INKY = 0.12 -- darker than this is a line, no shade of a cloth
-- The colour of a thing: its lowest fill that isn't the dark line round it, else its line
function E.color(thing)
    local line
    if thing.at["data-name"] == "fold" and thing[#thing] and thing[#thing].at.fill then return thing[#thing].at.fill:match("^#(%x%x%x%x%x%x)$") end -- its dark side
    local function look(node)
        for _, kid in ipairs(node) do
            if not HOLDERS[kid.tag] and not (kid.at["data-name"]) then
                for _, name in ipairs({ "fill", "stroke" }) do
                    local c = (kid.at[name] or ""):match("^#(%x%x%x%x%x%x)$")
                    if c then
                        if name == "fill" and light(rgb(c)) > INKY then return c:lower() end
                        if not line or name == "stroke" and light(rgb(line)) <= INKY then line = c:lower() end
                    end
                end
                local found = look(kid)
                if found then return found end
            end
        end
    end
    local at = thing.at
    return look(thing) or (at.fill or ""):match("^#(%x%x%x%x%x%x)$") or (at.stroke or ""):match("^#(%x%x%x%x%x%x)$") or line
end
-- A thing in another colour. shades: its rim, light, folds and seams follow.
function E.recolor(text, thing, was, now, shades)
    local edits = {}
    local WITH = { fold = true, seam = true, light = true, stitching = true }
    local dark = light(rgb(was)) <= INKY
    local function go(node, mine)
        local name = node.at["data-name"]
        if node ~= thing and name and not (shades and WITH[name]) then return end
        local new = {}
        for _, what in ipairs({ "fill", "stroke", "stop-color" }) do
            local c = (node.at[what] or ""):match("^#(%x%x%x%x%x%x)$")
            if c then
                c = c:lower()
                if c == was then new[what] = "#" .. now
                elseif shades and (dark or light(rgb(c)) > INKY or not (node.tag == "use" and node.at.stroke == node.at.fill)) then new[what] = "#" .. E.shade(c, was, now) end
            end
        end
        if next(new) then edits[#edits + 1] = E.set(text, node, new) end
        for _, kid in ipairs(node) do go(kid) end
    end
    go(thing)
    return edits
end

-- ------------------------------------------------------------------ new things
local function mixed(a, b, t) local x, y = rgb(a), rgb(b) return hex({ x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t, x[3] + (y[3] - x[3]) * t }) end
local INK = "14151a"
-- A lit body, as paintkit.py's solid() draws one
function E.solid(id, name, d, color, line, rim, soft)
    local it = ('<use href="#%so"'):format(id)
    local function blur(what, by) return ('<filter id="%s%s" x="-60%%" y="-60%%" width="220%%" height="220%%"><feGaussianBlur stdDeviation="%s"/></filter>'):format(id, what, n2(by)) end
    return ('\n<g data-name="%s"><defs><path id="%so" d="%s"/><clipPath id="%sc">%s/></clipPath>%s%s</defs>'):format(name, id, d, id, it, blur("r", soft), blur("g", soft * 1.5))
        .. (line > 0 and ('%s fill="#%s" stroke="#%s" stroke-width="%s"/>'):format(it, INK, INK, n2(line * 2)) or "")
        .. ('%s fill="#%s"/><g clip-path="url(#%sc)">'):format(it, color, id)
        .. ('%s fill="#%s" stroke="#%s" stroke-width="%s" filter="url(#%sg)" opacity=".85"/>'):format(it, mixed(color, "fff3d8", 0.4), color, n2(rim * 2.3), id)
        .. ('%s fill="none" stroke="#%s" stroke-width="%s" filter="url(#%sr)"/></g></g>'):format(it, mixed(color, "0b0d18", 0.46), n2(rim), id)
end
function E.oval(x, y, rx, ry) -- in four curves, so that it has points to drag
    local k = 0.5523
    return E.text({ { "M", x - rx, y }, { "C", x - rx, y - ry * k, x - rx * k, y - ry, x, y - ry }, { "C", x + rx * k, y - ry, x + rx, y - ry * k, x + rx, y },
        { "C", x + rx, y + ry * k, x + rx * k, y + ry, x, y + ry }, { "C", x - rx * k, y + ry, x - rx, y + ry * k, x - rx, y }, { "Z" } })
end
function E.fold(x, y, long, color)
    local w, x1, y1, x2, y2 = 1.1, x - long / 2, y - 1, x + long / 2, y + 1
    return ('\n<g data-name="fold"><path d="M%s %sQ%s %s %s %sQ%s %s %s %sZ" fill="#%s" opacity="0.64"/><path d="M%s %sQ%s %s %s %sQ%s %s %s %sZ" fill="#%s" opacity="0.85"/></g>'):format(
        n2(x1), n2(y1 + w * 0.9), n2(x), n2(y + w * 2.6 + 1), n2(x2), n2(y2 + w * 0.9), n2(x), n2(y + w * 0.6 + 1), n2(x1), n2(y1 + w * 0.9), mixed(color, "fff3d8", 0.6),
        n2(x1), n2(y1), n2(x), n2(y + w + 1), n2(x2), n2(y2), n2(x), n2(y - w + 1), n2(x1), n2(y1), mixed(color, "0b0d18", 0.5))
end
function E.line(d, color, width) return ('\n<path data-name="line" d="%s" fill="none" stroke="#%s" stroke-width="%s"/>'):format(d, color, n2(width)) end

return E
