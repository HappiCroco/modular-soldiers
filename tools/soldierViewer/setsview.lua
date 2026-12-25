-- =============================================================================
-- SETS: which frames each state of the game is drawn with, played at the game's pace.
-- A state can have one frame, a chain of them, or a chain that goes round; reload,
-- throwing and the like can have one chain for all of their states.
-- =============================================================================
local U, V, motion = require("ui"), nil, require("motion")
local lg = love.graphics
local M = { id = "sets", name = "Sets" }

-- live: he moves from frame to frame without a stop, and when it is paused t says where he is
local s = { id = "reload", i = 1, play = true, speed = 100, t = 0, live = false }
M.state = s
local cam = U.camera(0.5, 24)
local doc, S, drag, posing
local strip, clip = {}, nil

local GROUP = { reload = "Reloading", throw = "Throwing a grenade", strike = "Striking with the rifle", flare = "Firing a flare", mortar = "Mortar", rocket = "Bazooka", faust = "Panzerfaust", unjam = "Clearing a jam", smoke = "Smoking" }
local MOVE = { walk = "Walking", crawl = "Crawling" }

function M.use(viewer, posing_) V, posing = viewer, posing_ V.state = M.state_of end
function M.open(d) doc, S, drag, cam.free, s.i, s.t = d, modularSoldiers.sets, nil, false, 1, 0 end
local function group(id) for _, g in ipairs(S.GROUPS) do if g.id == id then return g end end end
M.group = group

-- What a state is drawn with now: the frames, their shares, the seconds they take, and where that comes from:
-- "own" (its list), "chain" (its group's), "game" (the frames the game plays).
local function frames(id)
    local g, place, set = group(id), S.STATE[id], doc.data.sets[id]
    if set == nil and place and doc.data.sets[place.group.id] then set = nil end
    if type(set) == "string" then return { set }, { 1 }, g and g.total or place and place.time or 1, "own" end
    if type(set) == "table" and set[1] then
        local times = {}
        for i = 1, #set do times[i] = set.times and set.times[i] or 1 end
        return set, times, set.every and set.every * #set or g and g.total or place and place.time or #set, "own", set.every
    end
    if g then return g.states, g.times, g.total, "game" end
    for _, state in ipairs({ "idle", "proneAim" }) do if S.MOVING[state] == id then return { state }, { 1 }, 1, "game" end end
    return { id }, { 1 }, place and place.time or 1, "game"
end
M.frames = frames
local function edit(fn, run) doc:edit(function(d)
    fn(d)
    local set = d.sets[s.id]
    if type(set) == "table" then
        if set.times then
            local even = true
            for i = 1, #set do set.times[i] = set.times[i] or 1 even = even and set.times[i] == 1 end
            for i = #set.times, #set + 1, -1 do set.times[i] = nil end
            if even then set.times = nil end
        end
        if #set == 0 then d.sets[s.id] = nil end
    end
end, run and run .. s.id) end
-- The chain as a list of its own, to change.
local function own(d)
    local set = d.sets[s.id]
    if type(set) == "table" then return set end
    local list, times, _, from = frames(s.id)
    local new = {}
    for i, n in ipairs(list) do new[i] = n end
    if from == "game" and #list > 1 then new.times = {} for i, t in ipairs(times) do new.times[i] = t end end
    if not (group(s.id) or S.STATE[s.id]) then new.every = 0.3 end
    d.sets[s.id] = new
    return new
end
local function add(name, at)
    edit(function(d)
        local set = own(d)
        if set.times then for i = 1, #set do set.times[i] = set.times[i] or 1 end table.insert(set.times, at, set.times[at - 1] or 1) end
        table.insert(set, at, name)
    end)
    s.i = at
end
local function drop(at)
    edit(function(d)
        local set = own(d)
        table.remove(set, at)
        if set.times then table.remove(set.times, at) end
    end)
    s.i = math.max(1, math.min(s.i, #frames(s.id)))
end
local function shift(from, to)
    if from == to then return end
    edit(function(d)
        local set = own(d)
        table.insert(set, to, table.remove(set, from))
        if set.times then for i = 1, #set do set.times[i] = set.times[i] or 1 end table.insert(set.times, to, table.remove(set.times, from)) end
    end)
    s.i = to
end
M.add, M.drop, M.shift, M.own = add, drop, shift, own

function M.pick(id)
    if id ~= s.id then s.id, s.i, s.t = id, 1, 0 end
end
local function isOn() return not (doc.locked or doc.engine) end

-- ------------------------------------------------------------------ drawing
-- When frame i begins, as a part of the whole.
local function start(i, id)
    local list, times = frames(id or s.id)
    local all, before = 0, 0
    for k = 1, #list do all = all + times[k] if k < i then before = before + times[k] end end
    return before / all, times[i] / all
end
local function now() -- the frame that shows, by the clock or as it was picked
    local list, times, total = frames(s.id)
    if s.play or s.live then
        local part = s.t % total / total
        local name, i = S.at({ times = times, unpack(list) }, part)
        return name, i, part
    end
    local i = math.max(1, math.min(s.i, #list))
    local all, before = 0, 0
    for k = 1, #list do all = all + times[k] if k < i then before = before + times[k] end end
    return list[i], i, before / all
end
-- The state the game is in then, which is what places his weapon.
local function state(part, id)
    id = id or s.id
    local g = group(id)
    if not g then for from, to in pairs(S.MOVING) do if to == id then return from end end return id end
    local left = part * g.total
    for i, t in ipairs(g.times) do left = left - t if left < 0 then return g.states[i] end end
    return g.states[#g.states]
end
-- The state the game is in when it shows a pose: his own ones by the first set they are in, else by what they start from.
function M.state_of(name)
    for _ = 1, 20 do
        if not doc or soldierPoses.get(name, doc.poseKit) then return name end
        for _, id in ipairs(doc.sorted(doc.data.sets)) do
            local set = doc.data.sets[id]
            if set == name then return state(0, id) end
            for i, n in ipairs(type(set) == "table" and set or {}) do if n == name then return state((start(i, id)), id) end end
        end
        local own = doc.data.own[name]
        if not (own and own.from) then return name end
        name = own.from
    end
    return name
end

-- Live mode: { from, to, u, pose, gun } for where he is now, or nil and why he can't move there. A chain that plays once
-- ends with its last frame.
local function live()
    local list, _, _, _, every = frames(s.id)
    local name, i, part = now()
    if #list < 2 then return nil, "There is only one frame here, so nothing lies between." end
    local goes = every or MOVE[s.id]
    local next_ = list[i + 1] and i + 1 or goes and 1 or nil
    local from, wide = start(i)
    if not next_ then return nil, nil, name, i, part end
    local a, b = doc:pose(name), doc:pose(list[next_])
    for _, n in ipairs({ name, list[next_] }) do
        if doc.items["frame " .. n] or doc.look.only and not doc.data.own[n] then return nil, n .. " is a finished picture, and those can't move.", name, i, part end
    end
    if not (a and b) then return nil, "Nothing has this name yet.", name, i, part end
    local u = math.max(0, math.min(1, (part - from) / wide))
    return { from = i, to = next_, u = u, part = part, name = name, pose = motion.pose(doc.kit, a, b, u),
        gun = motion.gun(V.gun(state(from)), V.gun(state(next_ == 1 and 0 or (start(next_)))), u) }
end
M.live = live

-- Where he is becomes a pose of his own, between the two frames he lies between. The chain takes as long as before.
local keeps = 0
function M.keep(plugin)
    if not isOn() then return qm.say("One of the game's soldiers can't be changed. Make a soldier for it first.") end
    if not s.live then return qm.say("Turn Live on and stop him between two frames first.") end
    s.play = false
    local at, why = live()
    if not at or at.u < 0.03 or at.u > 0.97 then return qm.say(why or "This is a frame itself. Stop him on the way to the next one.") end
    local list = frames(s.id)
    local n, near = #list, at.u < 0.5 and list[at.from] or list[at.to]
    local pose = at.pose
    local base = V.gun(state(at.part))
    local image = base and V.weaponImage(base.sprite .. "_" .. V.weapon())
    if image and at.gun then
        local gun = motion.moved(pose.gun or {}, at.gun, base, image:getDimensions())
        for _, k in ipairs({ "x", "y", "angle" }) do if gun[k] and math.abs(gun[k]) < 0.05 then gun[k] = nil end end
        pose.gun = next(gun) and gun or nil
    end
    motion.rounded(pose)
    local new = posing.free(({ reload = "load", throw = "throw", strike = "strike", walk = "walk", crawl = "crawl" })[s.id] or s.id)
    keeps = keeps + 1
    local run = "drag keep " .. keeps -- both changes are one step to undo
    doc:edit(function(d)
        d.own[new] = { from = near }
        local set = own(d)
        set.times = set.times or {}
        for k = 1, #set do set.times[k] = set.times[k] or 1 end
        local time = set.times[at.from]
        local first = math.max(0.001, math.floor(time * at.u * 1000 + 0.5) / 1000)
        set.times[at.from] = first
        table.insert(set.times, at.from + 1, math.max(0.001, math.floor((time - first) * 1000 + 0.5) / 1000))
        table.insert(set, at.from + 1, new)
        if set.every then set.every = math.floor(set.every * n / (n + 1) * 1000 + 0.5) / 1000 end
    end, run)
    doc:setPose(new, function(_, p)
        for k in pairs(p) do p[k] = nil end
        for k, v in pairs(pose) do p[k] = v end
    end, run)
    s.i = at.from + 1
    posing.state.onion = true
    plugin.go("poses", new)
    qm.say(("%s is new, %d%% of the way from %s to %s. Move his joints as you like."):format(new, at.u * 100 + 0.5, list[at.from], list[at.to]))
end

local rects, shown = {}, {}
function M.draw(w, h)
    local cell = U.px(96)
    local high = cell + U.px(34)
    rects = { man = { x = 0, y = 0, w = w, h = h - high }, strip = { x = 0, y = h - high, w = w, h = high } }
    cam.r = rects.man
    if not cam.free then cam:show(-50, -50, 100, 100, 1) end
    U.ground(rects.man)
    local name, i, part = now()
    local list_ = frames(s.id)
    lg.setScissor(0, 0, w, h - high)
    lg.push()
    lg.translate(cam:to(0, 0))
    lg.scale(cam.z * 2)
    local image = name and doc:shown(name)
    local at, why
    if s.live then at, why = live() end
    -- one of him takes 10 ms to draw: while he stands still, once
    local key = at and table.concat({ s.id, at.from, at.u, doc.version or 0, tostring(doc.kit) }, " ")
    if key ~= shown.key then shown = { key = key, image = at and motion.picture(doc.kit, at.pose) } end
    local moving = shown.image
    if moving then V.soldier(moving, state(part), V.weapon(), at.pose, at.gun)
    elseif image then V.soldier(image, state(part), V.weapon(), doc:pose(name) or {}) end
    lg.pop()
    U.label(at and at.u > 0 and ("%s to %s, %d%%"):format(name, list_[at.to], at.u * 100) or name or "", U.px(6), U.px(6))
    if s.live then U.label(why or "Live (cursed)", U.px(6), U.px(28), 11, why and "warn" or "info") end
    if name and not image and not doc.stale[name] then U.label("Nothing has this name yet, so the game's own frame shows.", U.px(6), U.px(28), 11, "warn") end
    lg.setScissor()
    -- the clock; in Live mode it can be dragged
    rects.clock = s.live and { x = 0, y = h - high - U.px(12), w = w, h = U.px(12) } or nil
    U.color("info")
    lg.rectangle("fill", 0, h - high - 3, w * part, 3)
    if s.live then
        for k = 2, #list_ do lg.rectangle("fill", math.floor(w * (start(k))), h - high - U.px(7), 1, U.px(7)) end
        lg.circle("fill", math.max(U.px(5), w * part), h - high - U.px(5), U.px(5))
    end

    local list, times, total = frames(s.id)
    local all = 0
    for k = 1, #list do all = all + times[k] end
    U.color("canvas")
    lg.rectangle("fill", 0, h - high, w, high)
    local n = #list + (isOn() and 1 or 0)
    strip.cell, strip.n = cell, n
    strip.x = math.max(0, math.min(strip.x or 0, n * cell - w))
    strip.names = list
    lg.setScissor(0, h - high, w, high)
    for k = 1, n do
        local x, y = (k - 1) * cell - strip.x, h - high
        if x < w and x + cell > 0 then
            local on = k == i
            U.color(on and "raised" or "panel")
            lg.rectangle("fill", x + 1, y + 1, cell - 2, high - 2)
            local font = U.font(11)
            if list[k] then
                U.ground({ x = x + 2, y = y + 2, w = cell - 4, h = cell - 4 })
                lg.setScissor(math.max(0, x + 2), y + 2, cell - 4, cell - 4)
                U.picture(doc:shown(list[k]), x + cell / 2, y + cell / 2, cell * 1.1)
                lg.setScissor(0, h - high, w, high)
                U.color(on and "text" or "dim")
                local text = list[k]
                while #text > 3 and font:getWidth(text) > cell - 6 do text = text:sub(1, -4) .. ".." end
                lg.print(text, math.floor(x + (cell - font:getWidth(text)) / 2), y + cell - 1)
                local time = ("%.2g s"):format(times[k] / all * total)
                lg.print(time, math.floor(x + (cell - font:getWidth(time)) / 2), y + cell + U.px(13))
                if k == s.i then U.color("info") lg.rectangle("line", x + 1.5, y + 1.5, cell - 3, high - 3) end
            else
                U.color("dim")
                lg.setLineWidth(2)
                local cx, cy = x + cell / 2, y + cell / 2
                lg.line(cx - 8, cy, cx + 8, cy) lg.line(cx, cy - 8, cx, cy + 8)
                lg.setLineWidth(1)
                lg.print("Add", math.floor(cx - font:getWidth("Add") / 2), y + cell - 1)
            end
        end
    end
    if drag and drag.k and drag.on then
        local at = math.max(0, math.min(#list, math.floor((drag.x + strip.x) / cell + 0.5)))
        U.color("info")
        lg.rectangle("fill", at * cell - strip.x - 2, h - high, 4, high)
        U.picture(doc:shown(list[drag.k]), drag.x, drag.y, cell * 0.8)
    end
    lg.setScissor()
end
function M.first() return (now()) end
function M.update(dt) if s.play then s.t = s.t + dt * s.speed / 100 end end

-- ------------------------------------------------------------------ mouse and keys
local clicked = { t = 0 }
function M.mousepressed(x, y, button, plugin)
    if U.inside(rects.strip, x, y) then
        local k = math.floor((x + strip.x) / strip.cell) + 1
        if k > strip.n then return end
        if not strip.names[k] then return add(strip.names[#strip.names], k) end
        local t = love.timer.getTime()
        if clicked.k == k and t - clicked.t < 0.35 then clicked.t = 0 return plugin.go(doc.items["frame " .. strip.names[k]] and "parts" or "poses", strip.names[k]) end
        clicked = { k = k, t = t }
        s.i, s.play = k, false
        if s.live then s.t = start(k) * select(3, frames(s.id)) end
        if isOn() and button == 1 then drag = { k = k, x = x, y = y, sx = x } end
        return
    end
    if U.inside(rects.clock, x, y) and button == 1 then
        drag = { clock = true }
        return M.mousemoved(x, y, 0, 0)
    end
    drag = { pan = true }
end
function M.mousemoved(x, y, dx, dy)
    if not drag then return end
    if drag.clock then
        s.play, s.t = false, math.max(0, math.min(0.9999, x / rects.man.w)) * select(3, frames(s.id))
        s.i = select(2, now())
        return
    end
    if drag.pan then return cam:pan(dx, dy) end
    drag.x, drag.y = x, y
    drag.on = drag.on or math.abs(x - drag.sx) > 6
end
function M.mousereleased()
    if drag and drag.k and drag.on then
        local at = math.max(0, math.min(#strip.names, math.floor((drag.x + strip.x) / strip.cell + 0.5)))
        shift(drag.k, at >= drag.k and math.max(1, at) or at + 1)
    end
    drag = nil
end
function M.wheelmoved(dy, x, y)
    if U.inside(rects.strip, x, y) then strip.x = (strip.x or 0) - dy * strip.cell else cam:wheel(x, y, dy) end
end
function M.keypressed(key, plugin)
    local n = #frames(s.id)
    if key == "space" then s.play = not s.play if not s.play then s.i = select(2, now()) end return true end
    if key == "l" then
        if s.live then s.i = select(2, now()) elseif not s.play then s.t = start(s.i) * select(3, frames(s.id)) end
        s.live = not s.live
        return true
    end
    if key == "k" then M.keep(plugin) return true end
    if key == "left" or key == "right" then
        s.play = false
        s.i = (s.i - 1 + (key == "left" and -1 or 1)) % n + 1
        if s.live then s.t = start(s.i) * select(3, frames(s.id)) end
        return true
    end
    if key == "home" or key == "0" then cam.free = false return true end
    if key == "c" and U.held("ctrl") then clip = frames(s.id)[s.i] return true end
    if not isOn() then return end
    if key == "v" and U.held("ctrl") and clip then add(clip, s.i + 1) return true end
    if key == "delete" then drop(s.i) return true end
    if key == "insert" then add(frames(s.id)[s.i], s.i + 1) return true end
end

-- ------------------------------------------------------------------ panels
function M.top(p, plugin)
    p:buttons({ { "play", s.play and "Pause" or "Play", function() M.keypressed("space") end, tip = "Space" } })
    p:number("speed", "Speed", s.speed, function(v) s.speed = v end, { step = 10, low = 5, high = 400, unit = "%", tip = "100 % is the game's" })
    p:check("live", "Live (cursed)", s.live, function(v) if v ~= s.live then M.keypressed("l") end end, "He moves from frame to frame without a stop (L). The game itself still jumps")
    if s.live then p:buttons({ { "keep", "Keep as a frame", function() M.keep(plugin) end, off = not isOn(), tip = "Where he is now becomes a pose between the two frames, to be changed like any other (K)" } }) end
end

local function right(id)
    local set = doc.data.sets[id]
    if type(set) == "string" then return set end
    if type(set) == "table" then return #set .. (#set == 1 and " frame" or " frames") .. (set.every and ", round" or "") end
    if doc.items["frame " .. id] then return "picture" end
    if doc.data.own[id] then return "own pose" end
end
function M.side(p)
    p:head("Chains")
    local place = S.STATE[s.id]
    for _, g in ipairs(S.GROUPS) do
        local made = right(g.id)
        local some = false
        for _, state in ipairs(g.states) do some = some or right(state) ~= nil end
        p:item("set " .. g.id, GROUP[g.id], s.id == g.id, function() M.pick(g.id) end, { right = made or some and "in part" or nil, dim = not (made or some) })
        if s.id == g.id or place and place.group == g then
            for i, state in ipairs(g.states) do p:item("set " .. state, state, s.id == state, function() M.pick(state) end, { deep = 1, right = right(state) or ("%g s"):format(g.times[i]), dim = not right(state) }) end
        end
    end
    p:head("On the move")
    for _, id in ipairs({ "walk", "crawl" }) do p:item("set " .. id, MOVE[id], s.id == id, function() M.pick(id) end, { right = right(id) or "stands still", dim = not right(id) }) end
    p:head("Single states")
    for _, state in ipairs(soldierPoses.ORDER) do
        if not S.STATE[state] and soldierPoses.get(state, doc.poseKit) then p:item("set " .. state, state, s.id == state, function() M.pick(state) end, { right = right(state), dim = not right(state) }) end
    end
end

function M.inspector(p, plugin)
    local list, times, total, from, every = frames(s.id)
    local g, place = group(s.id), S.STATE[s.id]
    p:title(g and GROUP[g.id] or MOVE[s.id] or s.id)
    if g then p:text(("The game takes %g seconds for it, in %d states."):format(math.floor(g.total * 10 + 0.5) / 10, #g.states))
    elseif place then p:text(("A state of %s, for %g seconds."):format(GROUP[place.group.id]:lower(), place.time))
    elseif MOVE[s.id] then p:text(s.id == "walk" and "Shown in place of idle while he moves." or "Shown in place of proneAim while he moves.") end
    if place and doc.data.sets[place.group.id] and from ~= "own" then p:text(GROUP[place.group.id] .. " has a chain of his own, which covers this state too.", "set") end
    if doc.locked or doc.engine then
        p:text(doc.engine and "Sets belong to the soldiers of a mod." or "One of the game's soldiers. A soldier of this mod can have sets of his own.")
        if not doc.engine then p:buttons({ { "own", "Make a soldier for it", plugin.new } }) end
        return
    end
    if from == "game" then
        p:buttons({ { "make", g and "Make this chain his own" or "Give it a chain", function() edit(own) end, tip = "Starts with the frames it has now" } })
        if not g then p:buttons({ { "pose", "Change its pose", function() plugin.go("poses", list[1]) end } }) end
    else
        p:buttons({ { "back", "Put back the game's", function() edit(function(d) d.sets[s.id] = nil end) s.i = 1 end } })
    end
    if from == "own" and type(doc.data.sets[s.id]) == "table" then
        p:head("Pace")
        local once = g or place
        p:choice("pace", "Played", every and "round" or once and "once" or "round", once and { { "once", "Once, in the game's time" }, { "round", "Round and round" } } or { { "round", "Round and round" } }, function(v)
            edit(function(d) own(d).every = v == "round" and (every or 0.3) or nil end)
        end)
        if every or not once then p:number("every", "A frame lasts", every or 1, function(v) edit(function(d) own(d).every = v end, "every") end, { step = 0.05, low = 0.03, high = 60, unit = "s" }) end
    end

    local i = math.max(1, math.min(s.i, #list))
    local name = list[i]
    p:head(("Frame %d of %d"):format(i, #list))
    local names = doc:names()
    local options, known = {}, false
    local custom, rest = {}, {}
    for _, n in ipairs(names) do
        known = known or n == name
        local t = (doc.data.own[n] or doc.items["frame " .. n]) and not soldierPoses.get(n, doc.poseKit) and custom or rest
        t[#t + 1] = { n, n .. (t == custom and " (his own)" or "") }
    end
    if not known then options[1] = { name, name .. " (missing)" } end
    for _, t in ipairs({ custom, rest }) do for _, n in ipairs(t) do options[#options + 1] = n end end
    p:choice("frame", "Shows", name, options, function(v)
        edit(function(d) if #list == 1 and from ~= "own" and not g then d.sets[s.id] = v ~= s.id and v or nil else own(d)[i] = v end end)
    end)
    if from == "own" and #list > 1 then p:number("share", "Share of the time", times[i], function(v)
        edit(function(d) local set = own(d) set.times = set.times or {} for k = 1, #set do set.times[k] = set.times[k] or 1 end set.times[i] = v end, "share" .. i)
    end, { step = 0.1, low = 0.01, high = 100, tip = "Next to the other frames': 2 lasts twice as long as 1" }) end
    p:buttons({ { "earlier", "Earlier", function() shift(i, i - 1) end, off = i == 1 }, { "later", "Later", function() shift(i, i + 1) end, off = i == #list },
        { "twice", "Duplicate", function() add(name, i + 1) end, tip = "Insert" }, { "drop", "Take out", function() drop(i) end, off = #list == 1, tip = "Delete" } })
    local pic = doc.items["frame " .. name]
    p:head("What it shows")
    if pic then
        p:text("A finished picture.")
        p:buttons({ { "paint", "Paint it", function() plugin.go("parts", name) end } })
        return
    end
    p:text(doc.data.own[name] and "A pose of his own." or doc:pose(name) and "A pose of Modular Soldiers." or "Nothing has this name yet.")
    p:buttons({ { "pose", "Change this pose", function() plugin.go("poses", name) end, off = not doc:pose(name) },
        { "fresh", "New pose here", function()
            local new = posing.free(({ reload = "load", throw = "throw", strike = "strike", walk = "walk", crawl = "crawl" })[s.id] or s.id)
            doc:edit(function(d)
                d.own[new] = { from = doc:pose(name) and name or "idle" }
                if #list == 1 and from ~= "own" and not g then d.sets[s.id] = new else own(d)[i] = new end
            end)
        end, tip = "Starts as this one, with a name of its own" } })
    p:buttons({ { "picture", "Draw a picture for it", function()
        local pose = doc:pose(name) or doc:pose("idle")
        local ok, pixels = pcall(soldierRig.bakePixels, doc.kit, pose)
        if not ok then return qm.say(tostring(pixels)) end
        pixels:mapPixel(function(_, _, r, g_, b, a) if a > 0 and a < 1 then return math.min(1, r / a), math.min(1, g_ / a), math.min(1, b / a), a end return r, g_, b, a end)
        doc:picture(name, pixels, math.min(2, doc.kit.detail or 1))
        plugin.go("parts", name)
    end, tip = "A finished picture in place of the pieces, starting from how he looks now", off = (doc.kit.detail or 1) > 2 } })
end

function M.hint()
    if s.live then return s.play and "Space stops him anywhere between two frames, K keeps where he is as a frame." or "Drag the clock to put him anywhere. K keeps where he is as a frame, Space goes on." end
    return "Drag frames into another order, double-click one to change it. Space plays, arrow keys step through."
end

return M
