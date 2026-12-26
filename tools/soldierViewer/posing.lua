-- =============================================================================
-- POSES: every joint of a pose to drag, with arms that follow, his weapon and what he
-- holds, over the game's own frame. The numbers beside it are the same things.
-- A joined man's arms are put together by script_rig.lua: the handles sit where it has the
-- joints. His elbows find their own place until one is dragged or turned.
-- =============================================================================
local U, V = require("ui"), nil
local lg = love.graphics
local M = { id = "poses", name = "Poses" }

local s = { over = "none", strength = 50, onion = false, follow = true, bones = true, pose = "idle" }
M.state = s
local cam = U.camera(0.5, 24)
local doc, drag, clip, sel
local start = {} -- the pose he starts from, as a picture

local SIDES = { "left", "right" }
local ARM = { "shoulder", "elbow", "foreFrom", "mid", "hand" }
local LEG = { "hip", "knee", "foot" }
local JOINT = { shoulder = "Shoulder", elbow = "Elbow", foreFrom = "Forearm", mid = "Fold", hand = "Hand", hip = "Hip", knee = "Knee", foot = "Foot" }
local HANDS = { { "", "Along the arm" }, { "hidden", "Out of sight" }, { "mitten", "Fist, from above" }, { "fistDiag", "Fist, slanted" }, { "fistSide", "Fist, from the side" }, { "fistStack", "Fist round a stock" },
    { "fistWide", "Fist, wide" }, { "fistFront", "Fist, from the front" }, { "fistEnd", "Fist at the arm's end" }, { "fistBino", "Fist at binoculars" }, { "knuckles", "Knuckles" },
    { "grip", "Gripping a stock" }, { "pistolGrip", "Gripping a pistol" }, { "officerPistolGrip", "Gripping a pistol, officer" }, { "sidearmGrip", "Gripping a sidearm" }, { "knifeGrip", "Gripping a knife" },
    { "hook", "Hooked fingers" }, { "bag", "In a bag" }, { "pinch", "Pinching" }, { "clamp", "Clamped on" }, { "reloadReceiver", "At the receiver" }, { "reloadMagazine", "Holding a magazine" }, { "reloadGrab", "Grabbing the rifle" },
    { "palm", "Palm, from above" }, { "palmUp", "Palm up" }, { "spread", "Fingers spread" }, { "spread3", "Fingers spread, swinging" }, { "point", "Pointing" }, { "pistolFree", "Free hand, open" },
    { "jagerRunOpen", "Running, open" }, { "jagerRunFist", "Running, fist" }, { "ball", "Round, closed" }, { "knob", "Knob" }, { "wrap", "Finger tips" } }
local PROPS = { { "bazooka", "Bazooka" }, { "faust", "Panzerfaust, short" }, { "panzerfaust", "Panzerfaust" }, { "flareTube", "Flare" }, { "flarePistol", "Flare pistol" }, { "mortar", "Mortar" }, { "shell", "Mortar shell" },
    { "paper", "Paper" }, { "map", "Map" }, { "handset", "Radio handset" }, { "radio", "Radio" }, { "wire", "Wire" }, { "binoculars", "Binoculars" }, { "pistol", "Pistol" }, { "knife", "Knife" } }
local LAYERS = { { "under", "Under him" }, { "body", "Under the arms" }, { "mid", "Under the hands" }, { "over", "Over the hands" }, { "top", "Over everything" } }

function M.use(viewer) V = viewer end
function M.open(d) doc, drag, sel, start, cam.free = d, nil, nil, {}, false end
function M.show(name) if name ~= s.pose then s.pose, sel, drag = name, nil, nil end end

local function rotate(x, y, deg)
    local c, n = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    return x * c - y * n, x * n + y * c
end
local function pose() -- as it is worked on, and whether it is drawn upside down
    local p = doc:pose(s.pose)
    if p and p.flipY then return p.flipY, true end
    return p, false
end
M.current = pose
local function change(fn, run) return doc:setPose(s.pose, fn, run and run .. " " .. s.pose) end
local function joined() return doc.kit.joined and true or false end
local function shoulder(p, side)
    local bones = p.dead and soldierRig.bones(doc.kit, p)
    if bones and bones[side] then return bones[side].shoulder, true end
    if p[side].shoulder and not joined() then return p[side].shoulder, false end
    local at = doc.kit.shoulders[side]
    local x, y = rotate(at[1], at[2], p.body and p.body.angle or 0)
    if joined() and p.body then x, y = x + (p.body.x or 0), y + (p.body.y or 0) end
    return { p.helmet[1] + x, p.helmet[2] + y }, true
end

-- A joined man's pose with his elbows and hands where they are drawn, and how far each hand is bent.
local function real(p)
    local bones = soldierRig.bones(doc.kit, p)
    if not bones then return p, nil end
    local out = soldierRig.merge(p, {})
    for side, b in pairs(bones) do out[side].elbow, out[side].hand = { b.elbow[1], b.elbow[2] }, { b.hand[1], b.hand[2] } end
    return out, bones
end
-- Which way the space of a hand is turned that holds something
local function handTurn(p, side)
    local bones = soldierRig.bones(doc.kit, p)
    if bones and bones[side] then return bones[side].turn end
    local arm = p[side]
    return (arm.handAngle or 0) + (arm.grip and arm.grip.restAngle or 0)
end
local function angle(a, b) return math.deg(math.atan2(b[2] - a[2], b[1] - a[1])) end
local function near0(a) return (a + 180) % 360 - 180 end
-- How an arm is held: how far the upper arm is turned forwards from straight out to his side, how far the elbow is
-- bent, and which way (1: its forearm turns the way angles grow).
local function held(p, b, side)
    local up, fore = angle(b.shoulder, b.elbow), angle(b.elbow, b.hand)
    local out = near0(up - (p.body and p.body.angle or 0) - (side == "left" and 180 or 0))
    local bent = near0(fore - up)
    return side == "left" and -out or out, math.abs(bent), bent >= 0 and 1 or -1
end
-- Turns a point round another one
local function round(at, c, deg)
    local x, y = rotate(at[1] - c[1], at[2] - c[2], deg)
    return { U.round(c[1] + x), U.round(c[2] + y) }
end
-- The elbow stays where it is now, and is the pose's own from here on
local function fix(p, side)
    if p[side].exact then return end
    local r = real(p)
    p[side].exact, p[side].elbow, p[side].hand = true, { U.round(r[side].elbow[1]), U.round(r[side].elbow[2]) }, { U.round(r[side].hand[1]), U.round(r[side].hand[2]) }
end
-- Turns the forearm round the elbow, or the whole arm round the shoulder
local function swing(p, side, by, whole)
    fix(p, side)
    local arm, S = p[side], shoulder(p, side)
    if whole then arm.elbow, arm.hand = round(arm.elbow, S, by), round(arm.hand, S, by)
    else arm.hand = round(arm.hand, arm.elbow, by) end
    if arm.handAngle then arm.handAngle = near0(arm.handAngle + by) end
end
M.real, M.held, M.swing, M.fix = real, held, swing, fix

-- ------------------------------------------------------------------ what can be dragged
local function handles(p)
    local out = {}
    if not p or not p.helmet or p.dead and not soldierRig.isFallen(doc.kit, p) then return out end
    local function add(id, kind, x, y, o) o = o or {} o.id, o.kind, o.x, o.y = id, kind, x, y out[#out + 1] = o end
    for _, side in ipairs(SIDES) do
        local leg = p.legs and p.legs[side]
        if leg then for _, k in ipairs(LEG) do add(side .. " leg " .. k, "leg", leg[k][1], leg[k][2], { side = side, key = k }) end end
    end
    for i, prop in ipairs(p.props or {}) do
        local x, y = prop[2] or 0, prop[3] or 0
        local arm = prop.hand and p[prop.hand]
        if arm then
            local hx, hy = rotate(x, y, handTurn(p, prop.hand))
            x, y = arm.hand[1] + hx, arm.hand[2] + hy
        end
        add("prop " .. i, "prop", x, y, { prop = i, hand = prop.hand })
    end
    add("body", "body", p.helmet[1], p.helmet[2])
    local at_, bones = real(p)
    for _, side in ipairs(SIDES) do
        local arm = at_[side]
        if arm then
            for _, k in ipairs(ARM) do
                local at, auto = arm[k], bones and k == "elbow" and not arm.exact
                if k == "shoulder" then at, auto = shoulder(p, side) end
                if bones and (k == "foreFrom" or k == "mid") then at = nil end
                if at then add(side .. " " .. k, "arm", at[1], at[2], { side = side, key = k, auto = auto, bones = bones and bones[side] }) end
            end
        end
    end
    local low = 0
    for _, h in ipairs(out) do low = math.max(low, h.y) end
    add("all", "all", 0, math.min(low + 14, 70))
    return out
end
local function screen(x, y)
    local p = doc:pose(s.pose)
    local k = p and p.scale or 1
    return cam:to(x * k, (p and p.flipY and -y or y) * k)
end
local function back(sx, sy)
    local p = doc:pose(s.pose)
    local k = p and p.scale or 1
    local x, y = cam:from(sx, sy)
    return x / k, (p and p.flipY and -y or y) / k
end
local function gunAt() -- his weapon, off its middle where his head and hands are, on the screen
    local g = V.gun(V.state(s.pose))
    if not g then return nil end
    local p = doc:pose(s.pose)
    if p and (p.slungWeapon or p.heldWeapon or p.gun and p.gun.hide) then return nil end
    local own = p and p.gun or {}
    local x, y = rotate(-g.x * (g.sx or 1), -g.y * (g.sy or 1), math.deg(g.angle))
    local tx, ty = rotate(0, 17 * (g.sy or 1), math.deg(g.angle) + (own.angle or 0))
    x, y = x + tx, y + ty
    return cam:to(x * 2 + (own.x or 0), y * 2 + (own.y or 0))
end
local function hit(mx, my)
    local best, far = nil, U.px(11)
    for _, h in ipairs(handles((pose()))) do
        local x, y = screen(h.x, h.y)
        local d = math.sqrt((x - mx) ^ 2 + (y - my) ^ 2)
        if d <= far then best, far = h, d end
    end
    if best then return best end
    local x, y = gunAt()
    if x and V.view().gun and math.abs(x - mx) + math.abs(y - my) < U.px(12) then return { id = "gun", kind = "gun", x = 0, y = 0 } end
end

-- ------------------------------------------------------------------ arms that follow
local function dist(a, b) return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) end
-- The elbow for a hand somewhere else, both halves as long as they were and bent the same way.
local function bend(S, E, H, now)
    local a, b = dist(S, E), dist(E, H)
    local d = math.max(0.01, dist(S, now))
    local ux, uy = (now[1] - S[1]) / d, (now[2] - S[2]) / d
    if d >= a + b - 0.01 then return { S[1] + ux * d * a / (a + b), S[2] + uy * d * a / (a + b) } end
    d = math.max(d, math.abs(a - b) + 0.01)
    local side = (H[1] - S[1]) * (E[2] - S[2]) - (H[2] - S[2]) * (E[1] - S[1]) >= 0 and 1 or -1
    local along = (a * a + d * d - b * b) / (2 * d)
    local off = math.sqrt(math.max(0, a * a - along * along)) * side
    return { S[1] + ux * along - uy * off, S[2] + uy * along + ux * off }
end
-- Where a point between elbow and hand goes when those two move.
local function carry(q, E, H, e, h)
    local vx, vy = H[1] - E[1], H[2] - E[2]
    local l = math.max(0.01, vx * vx + vy * vy)
    local along, off = ((q[1] - E[1]) * vx + (q[2] - E[2]) * vy) / l, ((q[2] - E[2]) * vx - (q[1] - E[1]) * vy) / l
    local wx, wy = h[1] - e[1], h[2] - e[2]
    return { U.round(e[1] + wx * along - wy * off), U.round(e[2] + wy * along + wx * off) }
end
local function point(at) return { U.round(at[1]), U.round(at[2]) } end
local function settle(arm, was, e, h)
    for _, k in ipairs({ "foreFrom", "mid" }) do if was[k] then arm[k] = carry(was[k], was.elbow, was.hand, e, h) end end
    arm.elbow, arm.hand = point(e), point(h)
end

-- Moves one handle to (x, y); `was` is the pose from before the drag, `free` moves the point alone.
local function move(p, was, h, x, y, free)
    local dx, dy = x - h.x, y - h.y
    if h.kind == "leg" then p.legs[h.side][h.key] = { U.round(x), U.round(y) }
    elseif h.kind == "prop" then
        local prop, arm = p.props[h.prop], h.hand and was[h.hand]
        if arm then x, y = rotate(x - arm.hand[1], y - arm.hand[2], -handTurn(was, h.hand)) end
        prop[2], prop[3] = U.round(x), U.round(y)
    elseif h.kind == "body" then
        p.helmet[1], p.helmet[2] = U.round(x), U.round(y)
        if free then return end
        for _, side in ipairs(SIDES) do
            local arm = was[side]
            if arm and arm.elbow and arm.hand then
                local S = shoulder(was, side)
                local now = { S[1] + dx, S[2] + dy }
                if arm.shoulder then p[side].shoulder = point(now) end
                settle(p[side], arm, bend(now, { arm.elbow[1] + dx, arm.elbow[2] + dy }, { arm.hand[1] + dx, arm.hand[2] + dy }, arm.hand), arm.hand)
            end
        end
    elseif h.kind == "all" then
        local function by(at) if at then at[1], at[2] = U.round(at[1] + dx), U.round(at[2] + dy) end end
        p.helmet = soldierRig.merge(was.helmet, {})
        by(p.helmet)
        for _, side in ipairs(SIDES) do
            for _, k in ipairs(ARM) do if p[side] and was[side][k] then p[side][k] = { was[side][k][1], was[side][k][2] } by(p[side][k]) end end
            for _, k in ipairs(LEG) do if p.legs and p.legs[side] then p.legs[side][k] = { was.legs[side][k][1], was.legs[side][k][2] } by(p.legs[side][k]) end end
        end
        for i, prop in ipairs(p.props or {}) do if not prop.hand then prop[2], prop[3] = U.round((was.props[i][2] or 0) + dx), U.round((was.props[i][3] or 0) + dy) end end
        for i, e in ipairs(p.extra or {}) do if type(e[2]) == "number" then e[2], e[3] = U.round(was.extra[i][2] + dx), U.round(was.extra[i][3] + dy) end end
    else
        local arm, old = p[h.side], was[h.side]
        local at = { U.round(x), U.round(y) }
        if h.bones and h.key == "shoulder" then -- it is the torso's: the arm turns round it, towards the mouse
            local S, E = shoulder(was, h.side), h.bones.elbow
            arm.exact, arm.elbow, arm.hand, arm.handAngle = true, { E[1], E[2] }, { h.bones.hand[1], h.bones.hand[2] }, old.handAngle
            return swing(p, h.side, near0(angle(S, { x, y }) - angle(S, E)), true)
        elseif h.bones and h.key == "elbow" then
            arm.exact, arm.elbow, arm.hand = true, at, { U.round(h.bones.hand[1]), U.round(h.bones.hand[2]) }
            return
        end
        if free or h.key == "foreFrom" or h.key == "mid" or not (old.elbow and old.hand) then arm[h.key] = at
        elseif h.key == "hand" then settle(arm, old, bend((shoulder(was, h.side)), old.elbow, old.hand, at), at)
        elseif h.key == "elbow" then settle(arm, old, at, old.hand)
        else
            arm.shoulder = at
            settle(arm, old, bend(at, old.elbow, old.hand, old.hand), old.hand)
        end
    end
end
M.move, M.bend = move, bend

local function turn(h, n) -- the wheel, or , and .
    local small = U.held("ctrl") and 1 or 5
    if h.bones and h.key == "hand" then
        change(function(p) p[h.side].wrist = math.max(-70, math.min(70, U.round(h.bones.wrist) + n * small)) end, "turn " .. h.id)
    elseif h.bones then change(function(p) swing(p, h.side, n * small, h.key == "shoulder") end, "turn " .. h.id)
    elseif h.kind == "arm" and h.key == "hand" then
        change(function(p) p[h.side].handAngle = ((p[h.side].handAngle or 0) + n * small + 180) % 360 - 180 end, "turn " .. h.id)
    elseif h.kind == "leg" and h.key == "foot" then change(function(p) p.legs[h.side].footAngle = ((p.legs[h.side].footAngle or 58) + n * small) % 360 end, "turn " .. h.id)
    elseif h.kind == "prop" then change(function(p) p.props[h.prop][4] = ((p.props[h.prop][4] or 0) + n * small) % 360 end, "turn " .. h.id)
    elseif h.kind == "gun" then change(function(_, p) p.gun = p.gun or {} p.gun.angle = (p.gun.angle or 0) + n * small end, "turn gun")
    elseif h.kind == "body" then
        change(function(p)
            p.body = p.body or { angle = 0 }
            if U.held("shift") then p.helmet[3] = (p.helmet[3] or p.body.angle) + n * small / 5 return end
            local was = { helmet = p.helmet, body = { angle = p.body.angle } }
            p.body.angle = p.body.angle + n * small / 5
            if p.helmet[3] then p.helmet[3] = p.helmet[3] + n * small / 5 end
            if not s.follow then return end
            for _, side in ipairs(SIDES) do
                local arm = p[side]
                if arm and arm.elbow and arm.hand and not arm.shoulder then
                    was[side] = arm
                    local old = soldierRig.merge(arm, {})
                    settle(arm, old, bend((shoulder(p, side)), old.elbow, old.hand, old.hand), old.hand)
                end
            end
        end, "turn body")
    else return false end
    return true
end

-- ------------------------------------------------------------------ whole poses
local function mirrored(p)
    local out = soldierRig.merge(p, {})
    local function x(at) if type(at) == "table" and type(at[1]) == "number" then at[1] = -at[1] end end
    out.left, out.right = out.right, out.left
    if out.helmet then x(out.helmet) if out.helmet[3] then out.helmet[3] = -out.helmet[3] end end
    if out.body then out.body.angle, out.body.x = -(out.body.angle or 0), out.body.x and -out.body.x end
    for _, side in ipairs(SIDES) do
        local arm = out[side]
        if arm then
            for _, k in ipairs(ARM) do x(arm[k]) end
            if arm.handAngle then arm.handAngle = -arm.handAngle end
            if arm.wrist then arm.wrist = -arm.wrist end
            if arm.settled then arm.settled[1], arm.settled[3] = -arm.settled[1], -arm.settled[3] end
            if arm.grip and arm.grip.map then
                arm.grip.flip = not arm.grip.flip or nil
                if arm.grip.restAngle then arm.grip.restAngle = -arm.grip.restAngle end
            end
        end
    end
    local function swap(v) return v == "left" and "right" or v == "right" and "left" or v end
    out.front, out.bandSide = swap(out.front), swap(out.bandSide)
    if out.over then out.over = { left = out.over.right, right = out.over.left } end
    if type(out.order) == "table" then
        local order = {}
        for name, at in pairs(out.order) do order[name == "leftArm" and "rightArm" or name == "rightArm" and "leftArm" or name == "leftForearm" and "rightForearm" or name == "rightForearm" and "leftForearm" or name == "leftHand" and "rightHand" or name == "rightHand" and "leftHand" or name] = at end
        out.order = order
    end
    if out.legs then
        out.legs.left, out.legs.right = out.legs.right, out.legs.left
        for _, side in ipairs(SIDES) do
            local leg = out.legs[side]
            if leg then
                local toe = leg.toe or (side == "right" and -1 or "down")
                leg.toe = toe == "down" and "down" or -toe
                for _, k in ipairs(LEG) do x(leg[k]) end
            end
        end
    end
    for _, prop in ipairs(out.props or {}) do prop.hand = swap(prop.hand) prop[2] = -(prop[2] or 0) if prop[4] then prop[4] = -prop[4] end end
    for _, e in ipairs(out.extra or {}) do if type(e[2]) == "number" then e[2] = -e[2] if type(e[4]) == "number" then e[4] = -e[4] end end end
    if out.gun then out.gun.x, out.gun.angle = out.gun.x and -out.gun.x, out.gun.angle and -out.gun.angle end
    return out
end
M.mirrored = mirrored
local function become(p, new)
    for k in pairs(p) do p[k] = nil end
    for k, v in pairs(soldierRig.merge(new, {})) do p[k] = v end
end
function M.free(base) -- a name nothing has yet: wave -> wave1
    local stem, n = base:match("^(.-)(%d*)$")
    n = tonumber(n) or 0
    repeat n = n + 1 until not (doc.data.own[stem .. n] or doc.items["frame " .. stem .. n] or soldierPoses.get(stem .. n, doc.poseKit) or modularSoldiers.sets.STATE[stem .. n])
    return stem .. n
end
-- A new pose of his own, the same as `from` so far.
function M.fresh(from, name)
    if doc.locked or doc.engine then return nil end
    name = name or M.free("own_" .. from)
    doc:edit(function(d)
        local own = d.own[from]
        d.own[name] = own and soldierRig.merge(own, {}) or {}
        d.own[name].from = own and own.from or from
    end)
    s.pose, sel = name, nil
    return name
end
-- Another name for a pose or picture of his own; the sets follow. Returns why not.
function M.rename(from, to)
    to = to:gsub("%s+", "_")
    if to == from then return end
    if not to:find("^[%w_%-]+$") then return "A name has letters, digits, _ and - only." end
    if doc.data.own[to] or doc.items["frame " .. to] or doc.data.sets[to] then return to .. " is there already." end
    if soldierPoses.get(to, doc.poseKit) or modularSoldiers.sets.STATE[to] then return to .. " is a state of the game." end
    local pic = doc.items["frame " .. from]
    if pic then return "A finished picture is renamed in its folder: " .. doc.path .. "/frames" end
    doc:edit(function(d)
        d.own[to], d.own[from] = d.own[from], nil
        for _, own in pairs(d.own) do if own.from == from then own.from = to end end
        for k, set in pairs(d.sets) do
            if set == from then d.sets[k] = to elseif type(set) == "table" then for i, n in ipairs(set) do if n == from then set[i] = to end end end
        end
    end)
    s.pose = to
end
function M.remove(name)
    doc:edit(function(d)
        d.own[name] = nil
        if soldierPoses.get(name, doc.poseKit) then return end
        for _, own in pairs(d.own) do if own.from == name then own.from = nil end end
        for k, set in pairs(d.sets) do
            if set == name then d.sets[k] = nil elseif type(set) == "table" then
                for i = #set, 1, -1 do if set[i] == name then table.remove(set, i) if set.times then table.remove(set.times, i) end end end
                if #set == 0 then d.sets[k] = nil end
            end
        end
    end)
    if not doc:pose(name) then s.pose = "idle" end
end

-- ------------------------------------------------------------------ drawing
local function between(name) -- the frames before and after it
    local place = modularSoldiers.sets.STATE[name]
    local lists = {}
    for _, set in pairs(doc.data.sets) do if type(set) == "table" then lists[#lists + 1] = set end end
    if place then lists[#lists + 1] = place.group.states end
    for _, list in ipairs(lists) do
        for i, n in ipairs(list) do if n == name then return list[i - 1], list[i + 1] end end
    end
end
local function first()
    if start.name ~= s.pose or start.kit ~= doc.kit or start.own ~= doc.data.own[s.pose] and not drag then
        local from = doc:start(s.pose)
        local ok, image = false, nil
        if from then ok, image = pcall(soldierRig.bake, doc.kit, from) end
        start = { name = s.pose, kit = doc.kit, own = doc.data.own[s.pose], image = ok and image or nil }
    end
    return start.image
end
local COLOUR = { left = { 0.35, 0.8, 1 }, right = { 1, 0.62, 0.22 } }
local view
function M.draw(w, h)
    view = { x = 0, y = 0, w = w, h = h }
    cam.r = view
    if not cam.free then cam:show(-50, -50, 100, 116, 0.96) end
    U.ground(view)
    local p, whole = pose(), doc:pose(s.pose)
    if not whole then return end
    local function layer(image, a, tint)
        if not image then return end
        local x, y = cam:to(0, 0)
        local iw, ih = image:getDimensions()
        local smooth = V.view().smooth and "linear" or "nearest"
        image:setFilter(smooth, smooth)
        lg.setColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1, a)
        lg.draw(image, x, y, 0, cam.z, cam.z, iw / 2, ih / 2)
    end
    if s.onion then
        local a, b = between(s.pose)
        if a then layer(doc:image(a), 0.35, { 1, 0.6, 0.6 }) end
        if b then layer(doc:image(b), 0.35, { 0.6, 0.7, 1 }) end
    end
    local under
    if s.over == "game" then under = V.gameImage(V.gameBody(doc.kitName, s.pose)) elseif s.over == "start" then under = first() end
    layer(under, 1)
    doc:closer(s.pose, cam.z)
    local image = doc:image(s.pose)
    if under then layer(image, s.strength / 100)
    else
        lg.push()
        lg.translate(cam:to(0, 0))
        lg.scale(cam.z * 2)
        if image then V.soldier(image, V.state(s.pose), V.weapon(), whole) end
        lg.pop()
    end
    if not s.bones or not p.helmet then return end
    local list = handles(p)
    lg.setLineWidth(2)
    for _, side in ipairs(SIDES) do
        for _, kind in ipairs({ "arm", "leg" }) do
            local line = {}
            for _, h in ipairs(list) do if h.kind == kind and h.side == side then line[#line + 1], line[#line + 2] = screen(h.x, h.y) end end
            local c = COLOUR[side]
            lg.setColor(c[1], c[2], c[3], 0.75)
            if #line >= 4 then lg.line(line) end
        end
    end
    lg.setLineWidth(1)
    local mx, my = love.mouse.getPosition()
    local over = drag and drag.h or U.inside(view, mx, my) and hit(mx, my) or nil
    M.over = over
    if s.over == "none" and V.view().gun then
        local x, y = gunAt()
        if x then list[#list + 1] = { id = "gun", kind = "gun", at = { x, y } } end
    end
    for _, h in ipairs(list) do
        local x, y
        if h.at then x, y = h.at[1], h.at[2] else x, y = screen(h.x, h.y) end
        local c = h.side and COLOUR[h.side] or h.kind == "body" and { 1, 1, 0.4 } or h.kind == "all" and { 1, 1, 1 } or { 0.7, 1, 0.5 }
        local r = U.px(5)
        lg.setColor(0, 0, 0, 0.75)
        if h.kind == "all" then
            lg.setLineWidth(4) lg.line(x - r * 1.6, y, x + r * 1.6, y) lg.line(x, y - r * 1.6, x, y + r * 1.6) lg.setLineWidth(2)
            lg.setColor(c) lg.line(x - r * 1.6, y, x + r * 1.6, y) lg.line(x, y - r * 1.6, x, y + r * 1.6) lg.setLineWidth(1)
        elseif h.kind == "arm" or h.kind == "body" then
            lg.circle("fill", x, y, r + 2)
            lg.setColor(c[1], c[2], c[3], h.auto and 0.45 or 1)
            lg.circle(h.key == "hand" and "line" or "fill", x, y, r)
            if h.key == "hand" then
                local a = math.rad(h.bones and angle(h.bones.elbow, h.bones.hand) + h.bones.wrist or (p[h.side].handAngle or 0) + 90)
                lg.line(x, y, x + math.cos(a) * r * 2.4, y + math.sin(a) * r * 2.4 * (whole.flipY and -1 or 1))
            end
        else
            lg.rectangle("fill", x - r - 1, y - r - 1, r * 2 + 2, r * 2 + 2)
            lg.setColor(c)
            lg.rectangle("fill", x - r + 1, y - r + 1, r * 2 - 2, r * 2 - 2)
        end
        if over and over.id == h.id or sel == h.id then
            lg.setColor(1, 1, 1, over and over.id == h.id and 1 or 0.6)
            lg.circle("line", x, y, r + 5)
        end
    end
end
function M.first() return s.pose end

-- ------------------------------------------------------------------ mouse and keys
function M.mousepressed(x, y, button)
    local h = s.bones and hit(x, y)
    if button > 1 or not h then
        drag = { pan = true }
        if button == 1 then sel = nil end
        return
    end
    sel = h.id
    if doc.locked then return end
    local px, py = back(x, y)
    drag = { h = h, was = soldierRig.merge(pose(), {}), gun = soldierRig.merge(doc:pose(s.pose).gun or {}, {}), dx = px - h.x, dy = py - h.y, sx = x, sy = y }
end
function M.mousemoved(x, y, dx, dy)
    if not drag then return end
    if drag.pan then return cam:pan(dx, dy) end
    if not drag.on and math.abs(x - drag.sx) + math.abs(y - drag.sy) < 3 then return end
    drag.on = true
    local free = U.held("shift") or not s.follow
    if drag.h.kind == "gun" then
        change(function(_, p)
            p.gun = p.gun or {}
            p.gun.x, p.gun.y = U.round((drag.gun.x or 0) + (x - drag.sx) / cam.z), U.round((drag.gun.y or 0) + (y - drag.sy) / cam.z)
        end, "drag gun")
        return
    end
    local px, py = back(x, y)
    change(function(p) move(p, drag.was, drag.h, px - drag.dx, py - drag.dy, free) end, "drag " .. drag.h.id)
end
function M.mousereleased() drag = nil end
function M.wheelmoved(dy, x, y)
    local h = s.bones and not doc.locked and hit(x, y)
    if h and turn(h, dy) then sel = h.id return end
    cam:wheel(x, y, dy)
end
local function selected()
    for _, h in ipairs(handles((pose()))) do if h.id == sel then return h end end
    return sel == "gun" and { id = "gun", kind = "gun", x = 0, y = 0 } or nil
end
function M.keypressed(key)
    if key == "home" or key == "0" then cam.free = false return true end
    if key == "h" then s.bones = not s.bones return true end
    if key == "o" then s.onion = not s.onion return true end
    if key == "f" then s.follow = not s.follow return true end
    if key == "c" and U.held("ctrl") then clip = soldierRig.merge(doc:pose(s.pose), {}) return true end
    if doc.locked then return end
    if key == "v" and U.held("ctrl") and clip then change(function(_, p) become(p, clip) end) return true end
    if key == "m" then change(function(_, p) become(p, mirrored(p)) end) return true end
    local h = selected()
    if not h then return end
    local far = U.held("shift") and 5 or 0.5
    local dx, dy = key == "left" and -far or key == "right" and far or 0, key == "up" and -far or key == "down" and far or 0
    if dx ~= 0 or dy ~= 0 then
        if h.kind == "gun" then change(function(_, p) p.gun = p.gun or {} p.gun.x, p.gun.y = (p.gun.x or 0) + dx, (p.gun.y or 0) + dy end, "nudge gun")
        else
            if doc:pose(s.pose).flipY then dy = -dy end
            local was = soldierRig.merge(pose(), {})
            change(function(p) move(p, was, h, h.x + dx, h.y + dy, not s.follow) end, "nudge " .. h.id)
        end
        return true
    end
    if key == "," or key == "." then return turn(h, key == "," and -1 or 1) end
    if key == "escape" then sel = nil return true end
    if key == "delete" and h.kind == "prop" then change(function(p) table.remove(p.props, h.prop) if #p.props == 0 then p.props = nil end end) sel = nil return true end
end

-- ------------------------------------------------------------------ panels
function M.top(p)
    local list = { { "none", "Nothing" }, { "start", "The pose he starts from" } }
    if V.gameImage(V.gameBody(doc.kitName, s.pose)) then table.insert(list, 2, { "game", "The game's frame" }) elseif s.over == "game" then s.over = "none" end
    p:choice("over", "Behind him", s.over, list, function(v) s.over = v end)
    if s.over ~= "none" then p:number("strength", "Ours", s.strength, function(v) s.strength = v end, { step = 5, low = 0, high = 100, unit = "%" }) end
    p:check("onion", "Frames beside it", s.onion, function(v) s.onion = v end, "The frame before it in red, the one after it in blue (O)")
    p:check("bones", "Joints", s.bones, function(v) s.bones = v end, "Shows what can be dragged (H)")
    if not doc.locked then p:check("follow", "Arms follow", s.follow, function(v) s.follow = v end, "Elbows bend as a hand or the body moves. Shift moves one joint alone (F)") end
end

local function mark(name) return doc.engine and (doc.edited and doc.edited[doc:keyOf(name)] and "changed" or nil) or doc.items["frame " .. name] and "picture" or doc.data.own[name] and "changed" or nil end
function M.side(p)
    local own = {}
    for _, name in ipairs(doc.sorted(doc.data.own)) do if not soldierPoses.get(name, doc.poseKit) then own[#own + 1] = name end end
    if #own > 0 then p:head("His own") end
    for _, name in ipairs(own) do p:item("pose " .. name, name, s.pose == name, function() M.show(name) end, { right = doc.items["frame " .. name] and "picture" or doc.data.own[name].from and "from " .. doc.data.own[name].from or nil }) end
    p:head("The game's")
    for _, name in ipairs(soldierPoses.ORDER) do
        if soldierPoses.get(name, doc.poseKit) then p:item("pose " .. name, name, s.pose == name, function() M.show(name) end, { right = mark(name) }) end
    end
end

local function get(t, path) for _, k in ipairs(path) do if type(t) ~= "table" then return nil end t = t[k] end return t end
local function put(t, path, v)
    for i = 1, #path - 1 do t[path[i]] = type(t[path[i]]) == "table" and t[path[i]] or {} t = t[path[i]] end
    t[path[#path]] = v
end

-- An arm of a joined man
function M.joinedArm(p, cur, side, b, num)
    local arm = cur[side]
    local raised, bent, way = held(cur, b, side)
    local function clear() change(function(q) q[side].exact = nil end) end
    p:choice(side .. "elbow", "Elbow", arm.exact and "exact" or "", { { "", "Finds its own place" }, { "exact", "Stays where it is put" } }, function(v)
        change(function(q) if v == "" then q[side].exact = nil else fix(q, side) end end)
    end, "Dragging or turning it puts it there")
    p:number(side .. "raised", "Upper arm forwards", raised, function(v)
        change(function(q) swing(q, side, (v - raised) * (side == "left" and -1 or 1), true) end, "number raised " .. side)
    end, { step = 5, unit = "°", tip = "0: straight out to his side. The whole arm turns at the shoulder", changed = arm.exact, clear = arm.exact and clear or nil })
    p:number(side .. "bent", "Elbow bent", bent, function(v)
        change(function(q) swing(q, side, (v - bent) * way) end, "number bent " .. side)
    end, { step = 5, unit = "°", low = 0, high = 165, tip = "The forearm turns, and the sleeve bends with it", changed = arm.exact, clear = arm.exact and clear or nil })
    p:number(side .. "wrist", "Hand bent", b.wrist, function(v) change(function(q) q[side].wrist = v end, "number wrist " .. side) end,
        { step = 5, unit = "°", low = -70, high = 70, tip = "At the wrist. Until it is set, up to 16° towards where the game's own hand points", changed = arm.wrist ~= nil, clear = function() change(function(q) q[side].wrist = nil end) end })
    for axis = 1, 2 do num({ side, "hand", axis }, axis == 1 and "Hand x" or "Hand y") end
    local grip = arm.grip or {}
    p:choice(side .. "hand", "Hand", grip.hidden and "hidden" or grip.map or "", HANDS, function(v)
        change(function(q)
            local g = q[side].grip or {}
            g.map, g.hidden, g.kind, g.hand = v ~= "" and v ~= "hidden" and v or nil, v == "hidden" or nil, nil, nil
            q[side].grip = g
        end)
    end)
end

-- What lies over what, from the top down
local LAYER = { head = "Head", torso = "Body", legs = "Legs", leftArm = "Left arm", rightArm = "Right arm", leftForearm = "Left forearm", rightForearm = "Right forearm", leftHand = "Left hand", rightHand = "Right hand" }
local function thing(prop) for _, n in ipairs(PROPS) do if n[1] == prop[1] then return n[2] end end return prop[1] end
function M.layers(p, cur)
    local at, own = soldierRig.layers(doc.kit, cur) or {}, type(cur.order) == "table" and cur.order or {}
    local list = {}
    for name, v in pairs(at) do list[#list + 1] = { name, v } end
    for _, side in ipairs(SIDES) do
        if cur[side] and not at[side .. "Forearm"] then list[#list + 1] = { side .. "Forearm", at[side .. "Arm"] + 0.01, with = true } end
        if cur[side] and not at[side .. "Hand"] then list[#list + 1] = { side .. "Hand", (at[side .. "Forearm"] or at[side .. "Arm"]) + 0.02, with = true } end
    end
    for i, prop in ipairs(cur.props or {}) do list[#list + 1] = { "prop " .. i, soldierRig.levelOf(prop), prop = i } end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    p:head("What lies over what")
    local picked, extra
    for i, l in ipairs(list) do
        local gone = type(cur.hidden) == "table" and cur.hidden[l[1]]
        if l[1] == s.layer then picked, extra = i, not LAYER[l[1]] and not l.prop end
        p:item("layer " .. l[1], l.prop and thing(cur.props[l.prop]) or LAYER[l[1]] or l[1], l[1] == s.layer, function() s.layer = l[1] end, { right = gone and "left off" or own[l[1]] and "set here" or l.with and "with the arm" or nil, dim = gone or l.with })
    end
    if not picked then p:text("The topmost is first. Pick one to move it in this pose.") return end
    local name, held = s.layer, list[picked].prop
    local function put(v) change(function(q) if held then q.props[held].layer = v return end q.order = type(q.order) == "table" and q.order or {} q.order[name] = v if not next(q.order) then q.order = nil end end) end
    local function beyond(way) -- between the next one that way and the one after it
        local i = picked + way
        while list[i] and list[i].with do i = i + way end
        local a, j = list[i], i + way
        while list[j] and list[j].with do j = j + way end
        if not a then return nil end
        local b = list[j]
        return U.round(b and (a[2] + b[2]) / 2 or a[2] - way * 5)
    end
    local up, down = beyond(-1), beyond(1)
    local row = { { "higher", "Higher", function() put(up) end, off = not up }, { "lower", "Lower", function() put(down) end, off = not down }, { "usual", "As usual", function() put(nil) end, off = held ~= nil or own[name] == nil, tip = held and "What he holds has the usual places under Lies" or nil } }
    if extra then
        local gone = type(cur.hidden) == "table" and cur.hidden[name]
        row[4] = { "off", gone and "Put it on" or "Leave it off", function() change(function(q) q.hidden = type(q.hidden) == "table" and q.hidden or {} q.hidden[name] = not gone or nil if not next(q.hidden) then q.hidden = nil end end) end, tip = "In this pose" }
    end
    p:buttons(row)
end

function M.inspector(p, plugin)
    local cur, flipped = pose()
    local whole = doc:pose(s.pose)
    if not whole then return end
    local own = doc.data.own[s.pose]
    local base = doc:start(s.pose)
    base = base and (base.flipY or base) or {}
    local custom = own and not soldierPoses.get(s.pose, doc.poseKit)
    p:title(s.pose, doc.engine and doc:keyOf(s.pose) ~= s.pose and "saved as " .. doc:keyOf(s.pose) or custom and "his own" or own and "changed" or nil)
    if doc.items["frame " .. s.pose] then p:text("A finished picture is shown for this frame, so its pose isn't.", "set") p:buttons({ { "picture", "Paint the picture", function() plugin.go("parts", s.pose) end } }) return end
    if doc.locked then
        p:text("A pose of Modular Soldiers. A soldier of this mod can have it changed.")
        p:buttons({ { "own", "Make a soldier to pose", plugin.new } })
        return
    end
    if doc.engine then p:text("Every soldier who has this pose gets the change. It goes to script_poseEdits.lua.") end
    local fallen = soldierRig.isFallen(doc.kit, whole)
    if whole.dead and not fallen then p:text("This soldier's body on the ground is one picture. With pieces of its own, a head and a chest from the front, it is put together here like every other pose.") return end

    if custom then p:field("name", "Name", s.pose, function(v) local why = M.rename(s.pose, v) if why then qm.say(why) end end) end
    if own then
        local names = {}
        for _, n in ipairs(doc:names()) do if n ~= s.pose and doc:pose(n) and not doc.items["frame " .. n] then names[#names + 1] = n end end
        if not custom then table.insert(names, 1, { "", "The game's own " .. s.pose }) end
        p:choice("from", "Starts from", own.from or "", names, function(v) doc:edit(function(d) d.own[s.pose].from = v ~= "" and v or nil end) end, "What isn't changed here is as in that pose")
    end
    local row = { { "copy", "Copy", function() clip = soldierRig.merge(doc:pose(s.pose), {}) end, tip = "Ctrl+C" }, { "paste", "Paste", function() change(function(_, q) become(q, clip) end) end, off = not clip, tip = "Ctrl+V" },
        { "mirror", "Mirror", function() change(function(_, q) become(q, mirrored(q)) end) end, tip = "M" } }
    if doc.engine then row[#row + 1] = { "back", "Put back", function() change(function(_, q) become(q, V.raw[doc:keyOf(s.pose)]) end) end, tip = "As script_poses.lua has it" }
    elseif custom then row[#row + 1] = { "remove", "Delete", function() M.remove(s.pose) end, tip = "The sets that use it leave it out" }
    else row[#row + 1] = { "back", "Put back", function() M.remove(s.pose) end, off = not own, tip = "As Modular Soldiers has it" } end
    p:buttons(row)
    if not doc.engine then p:buttons({ { "fresh", "New pose from this one", function() M.fresh(s.pose) end, tip = "With a name of its own, for a set" } }) end

    -- one number of the pose: where it is, its reset, and what stands there while it isn't set
    local function num(path, label, step, o)
        o = o or {}
        local now, was = get(cur, path), get(base, path)
        local id = table.concat(path, ".")
        p:number(id, label, now or o.auto or 0, function(v)
            change(function(q)
                if o.auto and #path == 3 and path[3] ~= nil and type(path[3]) == "number" and get(q, { path[1], path[2] }) == nil and o.both then put(q, { path[1], path[2] }, { o.both[1], o.both[2] }) end
                put(q, path, v)
            end, "number " .. id)
        end, { step = step, unit = o.unit, low = o.low, high = o.high, tip = o.tip, changed = (now or false) ~= (was or false), clear = function() change(function(q)
            if o.both and get(base, { path[1], path[2] }) == nil then put(q, { path[1], path[2] }, nil) else put(q, path, was) end
        end) end })
    end
    local _, bones = real(cur)
    p:head("Head and body")
    num({ "helmet", 1 }, "Head x") num({ "helmet", 2 }, "Head y")
    num({ "body", "angle" }, "Body turned", 1, { unit = "°" })
    if joined() then
        num({ "body", "x" }, "Body x", nil, { auto = 0, tip = "How far his body lies from its place under his head" }) num({ "body", "y" }, "Body y", nil, { auto = 0, tip = "How far his body lies from its place under his head" })
    end
    num({ "helmet", 3 }, "Head turned", 1, { unit = "°", auto = cur.body and cur.body.angle or 0, tip = "With the body, until it is set" })
    if fallen then num({ "waist" }, "Hips turned", 1, { unit = "°" }) else p:choice("torso", "Back", cur.legs and "lying" or cur.gear and "hunched" or "upright", { { "upright", "Upright" }, { "hunched", "Hunched over" }, { "lying", "Lying flat, with legs" } }, function(v)
        change(function(q, all)
            modularSoldiers.sets.dress(q, v, doc.look.base)
            if not flipped then all.torso = v end
        end)
    end) end
    p:number("scale", "Size", (whole.scale or 1) * 100, function(v) change(function(_, q) q.scale = v ~= 100 and v / 100 or nil end, "number scale") end, { step = 1, unit = "%", low = 20, high = 300 })

    for _, side in ipairs(SIDES) do
        local arm = cur[side]
        local grip = arm and arm.grip or {}
        if arm then
            p:head(side == "left" and "Left arm" or "Right arm")
            if bones and bones[side] then M.joinedArm(p, cur, side, bones[side], num) goto next end
            local at, auto = shoulder(cur, side)
            for axis = 1, 2 do num({ side, "shoulder", axis }, axis == 1 and "Shoulder x" or "Shoulder y", nil, { auto = at[axis], both = at, tip = auto and "From his build, until it is set" or nil }) end
            for _, k in ipairs({ "elbow", "foreFrom", "mid", "hand" }) do
                if arm[k] then for axis = 1, 2 do num({ side, k, axis }, JOINT[k] .. (axis == 1 and " x" or " y")) end end
            end
            num({ side, "handAngle" }, "Hand turned", 5, { unit = "°" })
            local kind = grip.hidden and "hidden" or grip.map or ""
            p:choice(side .. "hand", "Hand", kind, HANDS, function(v)
                change(function(q)
                    local g = q[side].grip or {}
                    g.map, g.hidden, g.kind = v ~= "" and v ~= "hidden" and v or nil, v == "hidden" or nil, nil
                    q[side].grip = g
                    if g.map and not q[side].handAngle then q[side].handAngle = 0 end
                end)
            end)
            if grip.map and not grip.hidden then p:check(side .. "flip", "Hand mirrored", grip.flip, function(v) change(function(q) q[side].grip.flip = v or nil end) end) end
            local layer = cur.front == side and "front" or cur.over and cur.over[side] and "over" or "under"
            p:choice(side .. "layer", "Arm lies", layer, { { "under", "Under the body" }, { "over", "Over the body" }, { "front", "Over the head too" } }, function(v)
                change(function(q)
                    if q.front == side then q.front, q.frontUnderTorso, q.upperOver = nil, nil, nil end
                    if q.over then q.over[side] = nil if not next(q.over) then q.over = nil end end
                    if v == "front" then q.front = side elseif v == "over" then q.over = q.over or {} q.over[side] = true end
                end)
            end)
            p:check(side .. "fold", "Forearm folded under the upper arm", arm.foreFrom, function(v)
                change(function(q)
                    local a = q[side]
                    a.foreFrom = v and { U.round(a.elbow[1] + (a.hand[1] - a.elbow[1]) * 0.15), U.round(a.elbow[2] + (a.hand[2] - a.elbow[2]) * 0.15) } or nil
                    a.foreR, a.crease = v and (a.foreR or 4) or nil, v and "fold" or nil
                end)
            end, "Gives the forearm a start of its own beside the elbow")
            p:check(side .. "bent", "Bend in the forearm", arm.mid, function(v)
                change(function(q) local a = q[side] a.mid = v and { U.round((a.elbow[1] + a.hand[1]) / 2), U.round((a.elbow[2] + a.hand[2]) / 2) } or nil end)
            end)
            local thick = arm.radii or { doc.kit.arm.shoulderR, doc.kit.arm.elbowR, doc.kit.arm.wristR }
            for i, name in ipairs({ "Thick, shoulder", "Thick, elbow", "Thick, wrist" }) do
                num({ side, "radii", i }, name, 0.5, { auto = thick[i], both = thick, low = 0.5, high = 20 })
            end
        end
        ::next::
    end
    if cur.legs then
        for _, side in ipairs(SIDES) do
            local leg = cur.legs[side]
            if leg then
                p:head(side == "left" and "Left leg" or "Right leg")
                for _, k in ipairs(LEG) do for axis = 1, 2 do num({ "legs", side, k, axis }, JOINT[k] .. (axis == 1 and " x" or " y")) end end
                num({ "legs", side, "footAngle" }, "Foot turned", 5, { unit = "°", auto = 58 })
                local toe = leg.toe or (side == "left" and -1 or "down")
                p:choice(side .. "toe", "Foot lies", tostring(toe), fallen and { { "-1", "To the left" }, { "1", "To the right" } } or { { "-1", "On one side" }, { "1", "On the other" }, { "down", "Toe down" } }, function(v) change(function(q) q.legs[side].toe = tonumber(v) or v end) end)
            end
        end
    end
    if bones then M.layers(p, cur) end
    p:head("What he holds")
    for i, prop in ipairs(cur.props or {}) do
        local id = "prop" .. i
        local names, known = {}, false
        for _, n in ipairs(PROPS) do names[#names + 1] = n known = known or n[1] == prop[1] end
        if not known then names[#names + 1] = prop[1] end
        p:choice(id .. "kind", "Thing", prop[1], names, function(v) change(function(q) q.props[i][1] = v end) end)
        p:choice(id .. "hand", "Held in", prop.hand or "", { { "", "No hand" }, { "left", "The left hand" }, { "right", "The right hand" } }, function(v)
            change(function(q)
                local t, h = q.props[i], nil
                for _, k in ipairs(handles(q)) do if k.id == "prop " .. i then h = k end end
                t.hand = v ~= "" and v or nil
                h.hand = t.hand
                move(q, soldierRig.merge(q, {}), h, h.x, h.y)
            end)
        end)
        num({ "props", i, 2 }, "Thing x") num({ "props", i, 3 }, "Thing y") num({ "props", i, 4 }, "Turned", 5, { unit = "°" })
        if bones then num({ "props", i, "scale" }, "Size", 0.05, { auto = 1 }) end
        local places = LAYERS
        if type(prop.layer) == "number" then places = { { prop.layer, "Where it was put, below" }, unpack(LAYERS) } end
        p:choice(id .. "layer", "Lies", prop.layer or "mid", places, function(v) change(function(q) q.props[i].layer = tonumber(v) or v end) end, "Between others: What lies over what")
        p:buttons({ { id .. "off", "Take it away", function() change(function(q) table.remove(q.props, i) if #q.props == 0 then q.props = nil end end) end } })
    end
    p:choice("addprop", "Add", "", (function() local l = { { "", "Something to hold" } } for _, n in ipairs(PROPS) do l[#l + 1] = n end return l end)(), function(v)
        if v ~= "" then change(function(q) q.props = q.props or {} table.insert(q.props, { v, 0, 20, 0, layer = "top" }) end) sel = "prop " .. #(cur.props or {}) + 1 end
    end)
    if not doc.engine and V.gun(V.state(s.pose)) then
        local gun = whole.gun or {}
        p:head("His weapon")
        p:check("nogun", "Not shown", gun.hide, function(v) change(function(_, q) q.gun = v and { hide = true } or nil end) end)
        if not gun.hide then
            local function put_(k, label, step, unit)
                p:number("gun" .. k, label, gun[k] or 0, function(v) change(function(_, q) q.gun = q.gun or {} q.gun[k] = v ~= 0 and v or nil if not next(q.gun) then q.gun = nil end end, "number gun" .. k) end,
                    { step = step, unit = unit, tip = "From where the game has it", changed = gun[k] ~= nil, clear = function() change(function(_, q) q.gun[k] = nil if not next(q.gun) then q.gun = nil end end) end })
            end
            put_("x", "Weapon x") put_("y", "Weapon y") put_("angle", "Turned", 5, "°")
        end
    end
end

function M.hint()
    local h = M.over
    if not h then return doc.locked and "The wheel zooms." or "Drag a joint. The wheel turns what is under it, or zooms. Arrow keys nudge." end
    if h.kind == "gun" then return "His weapon: drag it, turn it with the wheel." end
    if h.kind == "all" then return "Moves all of him." end
    local p = pose()
    local where = (": %g, %g"):format(U.round(h.x), U.round(h.y))
    if h.kind == "body" then return ("Head and body%s, turned %g°. The wheel turns him, with Shift the head alone."):format(where, U.round(p.body and p.body.angle or 0)) end
    if h.kind == "prop" then return "What he holds" .. where end
    return (h.side == "left" and "Left " or "Right ") .. JOINT[h.key]:lower() .. where .. (h.bones and (h.key == "hand" and (", bent %g° at the wrist. The wheel bends it."):format(U.round(h.bones.wrist))
        or h.key == "elbow" and (", bent %g°%s. The wheel turns the forearm."):format(U.round(select(2, held(p, h.bones, h.side))), h.auto and ", where it falls by itself" or "")
        or ". Drag it or use the wheel, and the whole arm turns.") or (h.key == "hand" and (", turned %g°"):format(p[h.side].handAngle or 0) or "") .. (h.auto and ", from his build" or ""))
end

return M
