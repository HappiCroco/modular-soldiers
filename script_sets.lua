-- =========================================================
-- MODULAR SOLDIERS: A SOLDIER'S OWN POSES, FRAMES AND SETS
-- What a soldier's folder can hold beside parts.png and parts.lua:
--
--   poses.lua            return { poses = { ... }, sets = { ... } }
--   frames/<name>.png    a finished picture for the frame <name>, or
--   frames/<name>@2x.png   one with twice the pixels
--
-- poses: his own poses by name. Each gives only what differs from the pose it
-- starts from: `from`, else the engine's pose with that name, else idle. A
-- table goes into the one that is there, a point ({ x, y }) or a list replaces
-- it, and false takes a point or a table away. `gun` moves his weapon:
-- { x, y, angle } from where the game has it, or { hide = true }. `torso` is
-- "upright", "hunched" or "lying", with the back and legs that go with it.
--     poses = { idle = { helmet = { 2, 0 } }, wave1 = { from = "call", gun = { hide = true } } }
--
-- sets: which frames the game's states are drawn with. A name is one frame; a
-- list is played over the time the game takes for that state, or for all of
-- reload, throw, strike, flare, mortar, rocket, faust, unjam or smoke; with
-- `every` (seconds) it goes round for as long as the state lasts. `times` gives
-- the frames unequal shares. walk and crawl are idle and proneAim on the move.
--     sets = { reload = { times = { 1, 2, 1 }, "load1", "load2", "load3" },
--              walk = { every = 0.25, "walk1", "walk2" }, call = "wave1" }
--
-- A frame's name stands for a picture, else a pose of his own, else a pose of
-- the engine's. docs/poses-and-sets.md is the guide.
-- =========================================================
local M = modularSoldiers
local S = { of = setmetatable({}, { __mode = "k" }) } -- a kit's look
M.sets = S

-- The game's states that follow each other, with the seconds it gives each. Those it picks at random are the middle.
S.GROUPS = {
    { id = "reload", states = { "reload1", "reload2", "reload3", "reload4", "reload5", "reload6", "reload7", "reload8", "reload9", "reload10" },
        times = { 0.3, 0.6, 0.8, 0.4, 0.8, 0.4, 0.8, 0.8, 0.4, 0.4 } },
    { id = "throw", states = { "fragThrow1", "fragThrow2", "fragThrow3" }, times = { 0.5, 0.2, 0.2 } },
    { id = "strike", states = { "attack1", "attack2", "attack3", "attack4" }, times = { 0.3, 0.1, 0.3, 0.3 } },
    { id = "flare", states = { "flare1", "flare2", "flare3", "flare4", "flare5", "flare6", "flare7" }, times = { 0.5, 0.5, 1, 0.2, 0.3, 0.3, 0.3 } },
    { id = "mortar", states = { "mortar1", "mortar2", "mortar3", "mortar4" }, times = { 0.5, 0.5, 0.5, 0.5 } },
    { id = "rocket", states = { "bazooka1", "bazooka2", "bazooka3" }, times = { 1, 1, 1 } },
    { id = "faust", states = { "faustFired", "faustToss" }, times = { 1, 0.5 } },
    { id = "unjam", states = { "unjam1", "unjam2" }, times = { 0.5, 0.4 } },
    { id = "smoke", states = { "smoking1", "smoking2" }, times = { 1, 3 } },
}
S.MOVING = { idle = "walk", proneAim = "crawl" }
S.STATE = {}
for _, group in ipairs(S.GROUPS) do
    local before = 0
    for i, state in ipairs(group.states) do
        S.STATE[state] = { group = group, before = before, time = group.times[i] }
        before = before + group.times[i]
    end
    group.total = before
end

local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end
S.copy = copy

-- pose.torso: one word for what the back shows, as the engine's own poses have it.
local TORSO = { hunched = { "pinCover", "back", "gear" }, lying = { "proneAim", "back", "legs", "size" }, upright = {} }
function S.dress(pose, torso, base)
    local how = TORSO[torso]
    if not how then return pose end
    if pose.legs then pose.size = nil end -- a lying man's frame is a long one
    pose.back, pose.gear, pose.legs = nil, nil, nil
    if how[1] then
        local from = base(how[1])
        for i = 2, #how do pose[how[i]] = from and copy(from[how[i]]) or nil end
    end
    return pose
end

local Look = {}
Look.__index = Look

-- kit: what he is drawn with; base(name): the engine's pose; own, sets: as in poses.lua;
-- picture(name): his finished picture or nil; only: nothing is drawn that isn't his own.
function S.new(o)
    local look = setmetatable({ kit = o.kit, base = o.base, own = o.own or {}, sets = o.sets or {}, picture = o.picture, only = o.only or false }, Look)
    look:forget()
    return look
end

-- The poses, pictures or pieces changed.
function Look:forget()
    self.made, self.images, self.pictures, self.guns = {}, {}, {}, false
    for _, pose in pairs(self.own) do self.guns = self.guns or pose.gun ~= nil end
end

-- What a pose starts from: a name, and whether it is his own.
function Look:from(name)
    local own = self.own[name]
    if own and own.from and own.from ~= name then return own.from, self.own[own.from] ~= nil end
    return self.base(name) and name or "idle", false
end

function Look:pose(name)
    if self.made[name] ~= nil then return self.made[name] or nil end
    local pose = self.base(name)
    local own = self.own[name]
    if own then
        self.made[name] = false -- a pose that starts from itself ends here
        local from, his = self:from(name)
        pose = his and self:pose(from) or self.base(from) or self.base("idle")
        if own.torso then pose = S.dress(copy(pose), own.torso, self.base) end
        pose = soldierRig.merge(pose, own)
        pose.from = nil
    elseif pose then
        -- the engine draws some states with one pose (fire is aim): his own goes for both
        for other in pairs(self.own) do
            if not self.own[other].from and (self.base(other) == pose or pose.follows == other) then pose = self:pose(other) break end
        end
    end
    self.made[name] = pose or false
    return pose
end

function Look:pictured(name)
    if self.pictures[name] == nil then self.pictures[name] = self.picture and self.picture(name) or false end
    return self.pictures[name] or nil
end

function Look:has(name)
    return self.sets[name] ~= nil or self.own[name] ~= nil or self:pictured(name) ~= nil
end

-- A frame by its name, or nil: the game's own is drawn.
function Look:image(name)
    if self.images[name] == nil then
        local image = self:pictured(name)
        if not image and (self.own[name] or not self.only) then
            local pose = self:pose(name)
            local ok, baked = false, nil
            if pose then ok, baked = pcall(soldierRig.bake, self.kit, pose) end
            if pose and not ok then print("[modularSoldiers] " .. name .. ": " .. tostring(baked)) end
            image = ok and baked or nil
        end
        self.images[name] = image or false
    end
    return self.images[name] or nil
end

-- The frame of a list at `part` (0 to 1) of its time.
local function at(list, part)
    local times, total = list.times or {}, 0
    for i = 1, #list do total = total + (times[i] or 1) end
    local left = part * total
    for i = 1, #list do
        left = left - (times[i] or 1)
        if left < 0 then return list[i], i end
    end
    return list[#list], #list
end
S.at = at

local men = setmetatable({}, { __mode = "k" })
local function man(soldier)
    local m = men[soldier]
    if not m then
        m = { phase = love.math.random() * 60, timer = 0 }
        men[soldier] = m
    end
    local timer = soldier.stateTimer or 0
    if m.state ~= soldier.state or timer > m.timer then m.state, m.start = soldier.state, timer end
    m.timer = timer
    return m
end

-- The name of the frame a soldier has now.
function Look:now(soldier)
    local state = soldier.state
    local moving = soldier.moving == 1 and S.MOVING[state]
    if moving and self:has(moving) then state = moving end
    local place = S.STATE[state]
    local list = self.sets[state] or place and self.sets[place.group.id]
    if type(list) == "string" then return list end
    if type(list) ~= "table" or not list[1] then return state end
    local m = man(soldier)
    if list.every or not place then
        local round = (list.every or 1) * #list
        return (at(list, ((love.timer.getTime() + m.phase) % round) / round))
    end
    local done = m.start > 0 and math.max(0, math.min(1, 1 - m.timer / m.start)) or 0
    if list ~= self.sets[state] then done = (place.before + done * place.time) / place.group.total end
    return (at(list, done))
end

function Look:frame(soldier)
    local name = self:now(soldier)
    return self:image(name) or name ~= soldier.state and self:image(soldier.state) or nil
end

-- A body on the ground has no soldier any more.
function Look:dead()
    local list = self.sets.dead
    return self:image(type(list) == "table" and list[1] or list or "dead")
end

-- ---------------------------------------------------------
-- His weapon
-- ---------------------------------------------------------
-- Every other state shows the weapon from above, at its own size.
local SIDE = { "^pinned$", "^reload", "^jagerMove$", "^bazooka", "^attack", "^parry$", "^pinCover$", "^call$", "^analyze$", "^brief$", "^observe$", "^fragThrow", "^dead" }
function S.fromAbove(state)
    for _, pattern in ipairs(SIDE) do if state:find(pattern) then return false end end
    return true
end

-- The game draws a weapon turned by `angle` round a point (x, y) off its middle. This is the
-- same with the weapon moved by gun.x and gun.y (in a pose's pixels, two to one of the game's)
-- and turned about its middle by gun.angle degrees.
function S.place(gun, angle, x, y, sx, sy)
    if gun.hide then return angle, 1e6, 1e6 end
    if sx == 0 or sy == 0 then return angle, x, y end
    local c, s = math.cos(angle), math.sin(angle)
    local mx = -c * sx * x + s * sy * y + (gun.x or 0) * 0.5
    local my = -s * sx * x - c * sy * y + (gun.y or 0) * 0.5
    angle = angle + math.rad(gun.angle or 0)
    c, s = math.cos(angle), math.sin(angle)
    return angle, -(c * mx + s * my) / sx, -(-s * mx + c * my) / sy
end

local function lookOf(soldier)
    local kit = soldier.modularVariant and soldierKits[soldier.modularVariant]
    if not kit then
        local reskin = M.painted and M.painted.reskins[soldier.tag]
        kit = reskin and reskin.kit
    end
    return kit and S.of[kit] or nil
end
S.lookOf = lookOf

-- Asked by the game's drawing (qm/engine.toml), before the weapon is drawn.
function M.gun(soldier, angle, x, y, sx, sy)
    local look = lookOf(soldier)
    local pose = look and look.guns and look:pose(look:now(soldier))
    if not (pose and pose.gun) then return angle, x, y end
    if S.fromAbove(soldier.state) then sx, sy = 1, 1 end
    return S.place(pose.gun, angle, x, y, sx, sy)
end

-- ---------------------------------------------------------
-- From a mod's folder
-- ---------------------------------------------------------
-- The engine's poses as this man takes them: base(name) for S.new.
function S.base(kit, poseKit) return function(name) return soldierRig.joinedPose(kit, soldierPoses.get(name, poseKit)) end end

-- read(rel): a file of the mod as FileData, or nil. Without anything of his own there is no look.
function S.attach(kit, poseKit, folder, read, painted)
    local file = read(folder .. "/poses.lua")
    local list = {}
    if file then
        local chunk, why = load(file:getString(), "=" .. folder .. "/poses.lua", "t", {})
        local ok, got = pcall(chunk or function() error(why, 0) end)
        if ok and type(got) == "table" then list = got
        else print("[modularSoldiers] " .. folder .. "/poses.lua: " .. tostring(got)) end
    end
    local function picture(name)
        for detail = 2, 1, -1 do
            local data = read(folder .. "/frames/" .. name .. (detail == 2 and "@2x" or "") .. ".png")
            local ok, image = false, nil
            if data then ok, image = pcall(love.graphics.newImage, data, { dpiscale = detail }) end
            if ok then return image end
        end
    end
    local look = S.new({ kit = kit, base = S.base(kit, poseKit),
        own = list.poses, sets = list.sets, picture = picture, only = not painted })
    local any = next(look.own) or next(look.sets)
    if not any then
        for _, name in ipairs(soldierPoses.ORDER) do any = any or look:pictured(name) end
        for _, group in ipairs(S.GROUPS) do for _, name in ipairs(group.states) do any = any or look:pictured(name) end end
        any = any or look:pictured("walk") or look:pictured("crawl")
    end
    S.of[kit] = any and look or nil
    return S.of[kit]
end

-- ---------------------------------------------------------
-- A mod's soldiers from a list, as QM Engine writes it (qm/soldiers.lua)
-- { folder, look = "allied" }: how one of the game's units looks
-- { folder, name, unit = "axis", tag, title, share = 25 }: a soldier of his own, drawn over
--   that unit; `share` percent of its soldiers arrive as him. Without a title they keep their names.
-- ---------------------------------------------------------
local shares = nil
local function arrived(soldier, kind)
    local list = kind == "soldier" and not soldier.modularVariant and shares[soldier.tag]
    if not list then return end
    local roll = love.math.random() * 100
    for _, one in ipairs(list) do
        roll = roll - one.share
        if roll < 0 then return M.setVariant(soldier, one.name) end
    end
end

function M.load(modId, list)
    for _, one in ipairs(list) do
        if one.look then M.reskin(one.look, modId, one.folder)
        elseif one.name and M.newUnit({ name = one.name, base = one.unit, tag = one.tag, displayName = one.title or false, mod = modId, folder = one.folder })
            and (one.share or 0) > 0 then
            if not shares then
                shares = {}
                if QM and QM.Events then QM.Events.on("soldier_spawned", arrived, modId) end
            end
            local tag = one.tag or one.unit
            shares[tag] = shares[tag] or {}
            table.insert(shares[tag], one)
        end
    end
end

return S
