-- =============================================================================
-- MOTION: Live (cursed) mode of the sets. What lies between two poses, worked out joint by joint: arms and legs
-- swing round their joints and keep their length, and the hands go along. What can't lie between two poses, such as
-- another hand or what covers what, changes in the middle. Nothing of it is in the game, which shows frame after frame.
-- =============================================================================
local U = require("ui")
local lg = love.graphics
local M = {}

local SIDES = { "left", "right" }
local function mix(a, b, u) return a + (b - a) * u end
local function near0(a) return (a + 180) % 360 - 180 end
local function turn(a, b, u) return a + near0(b - a) * u end -- degrees, the short way round
local function point(a, b, u) return { mix(a[1], b[1], u), mix(a[2], b[2], u) } end
local function rotate(x, y, deg)
    local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    return x * c - y * s, x * s + y * c
end
local function angle(a, b) return math.deg(math.atan2(b[2] - a[2], b[1] - a[1])) end
local function long(a, b) return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) end
local function from(at, deg, far) return { at[1] + math.cos(math.rad(deg)) * far, at[2] + math.sin(math.rad(deg)) * far } end
local function body(p) return p.body and p.body.angle or 0 end

-- Where the joints of his arms are in a pose, as they are drawn. Kept, for a joined man's elbows take some looking for.
local kept = setmetatable({}, { __mode = "k" })
local function arms(kit, p)
    local all = kept[p]
    if all and all.kit == kit then return all end
    all = { kit = kit }
    local bones = soldierRig.bones(kit, p)
    for _, side in ipairs(SIDES) do
        local arm = p[side]
        if bones and bones[side] then
            local b = bones[side]
            all[side] = { shoulder = b.shoulder, elbow = b.elbow, hand = b.hand, wrist = b.wrist, joined = true }
        elseif arm and arm.elbow and arm.hand then
            local x, y = rotate(kit.shoulders[side][1], kit.shoulders[side][2], body(p))
            all[side] = { shoulder = arm.shoulder or { p.helmet[1] + x, p.helmet[2] + y }, elbow = arm.elbow, hand = arm.hand }
        end
        local a = all[side]
        if a then
            a.up, a.fore = angle(a.shoulder, a.elbow), angle(a.elbow, a.hand)
            a.l1, a.l2 = long(a.shoulder, a.elbow), long(a.elbow, a.hand)
        end
    end
    kept[p] = all
    return all
end

-- A place beside the forearm: how far along it and how far off it, and back.
local function beside(q, E, H)
    local vx, vy = H[1] - E[1], H[2] - E[2]
    local l = math.max(0.01, vx * vx + vy * vy)
    return { ((q[1] - E[1]) * vx + (q[2] - E[2]) * vy) / l, ((q[2] - E[2]) * vx - (q[1] - E[1]) * vy) / l }
end
local function back(at, E, H)
    local vx, vy = H[1] - E[1], H[2] - E[2]
    return { E[1] + vx * at[1] - vy * at[2], E[2] + vy * at[1] + vx * at[2] }
end

local function arm_between(out, kit, a, b, side, u)
    local A, B, arm, near = arms(kit, a)[side], arms(kit, b)[side], out[side], u < 0.5 and a or b
    if not (A and B and arm) then return end
    local pa, pb, N = a[side], b[side], u < 0.5 and arms(kit, a)[side] or arms(kit, b)[side]
    local turned = body(out)
    local S
    if A.joined or not (pa.shoulder or pb.shoulder) then -- it goes along with his body
        local x, y = rotate(kit.shoulders[side][1], kit.shoulders[side][2], turned)
        S = { out.helmet[1] + x, out.helmet[2] + y }
    else
        S = point(A.shoulder, B.shoulder, u)
        arm.shoulder = S
    end
    -- the upper arm as it is held against his body, the elbow by how far it is bent: it never folds over backwards
    local up = turned + turn(near0(A.up - body(a)), near0(B.up - body(b)), u)
    local fore = up + mix(near0(A.fore - A.up), near0(B.fore - B.up), u)
    local E = from(S, up, mix(A.l1, B.l1, u))
    local H = from(E, fore, mix(A.l2, B.l2, u))
    arm.elbow, arm.hand = E, H
    if A.joined then arm.exact, arm.wrist = true, mix(A.wrist, B.wrist, u) end
    -- a hand turns with its forearm; between two hands of one kind its own turn goes over too
    local ga, gb, gn = pa.grip or {}, pb.grip or {}, near[side].grip or {}
    local rel
    if ga.map == gb.map and not ga.flip == not gb.flip then rel = turn(near0((pa.handAngle or 0) - A.fore), near0((pb.handAngle or 0) - B.fore), u)
    else rel = near0((near[side].handAngle or 0) - N.fore) end
    local at = near0(rel + fore)
    if near[side].handAngle or gn.map and math.abs(at) > 0.05 then arm.handAngle = at end
    for _, k in ipairs({ "foreFrom", "mid" }) do
        local qa, qb = pa[k] and beside(pa[k], A.elbow, A.hand), pb[k] and beside(pb[k], B.elbow, B.hand)
        if arm[k] then arm[k] = back(qa and qb and point(qa, qb, u) or u < 0.5 and qa or qb, E, H) end
    end
    if pa.radii and pb.radii then arm.radii = {} for i = 1, 3 do arm.radii[i] = mix(pa.radii[i], pb.radii[i], u) end end
    if pa.foreR and pb.foreR then arm.foreR = mix(pa.foreR, pb.foreR, u) end
end

local function leg_between(leg, a, b, u)
    leg.hip = point(a.hip, b.hip, u)
    leg.knee = from(leg.hip, turn(angle(a.hip, a.knee), angle(b.hip, b.knee), u), mix(long(a.hip, a.knee), long(b.hip, b.knee), u))
    leg.foot = from(leg.knee, turn(angle(a.knee, a.foot), angle(b.knee, b.foot), u), mix(long(a.knee, a.foot), long(b.knee, b.foot), u))
    if a.footAngle or b.footAngle then leg.footAngle = turn(a.footAngle or 58, b.footAngle or 58, u) end
end

-- What he holds, and loose pieces: { kind, x, y, angle, ... }. The one of the same kind in the other pose is the same thing.
local function things_between(list, others, u, w)
    local used = {}
    for _, t in ipairs(list or {}) do
        for i, o in ipairs(others or {}) do
            if not used[i] and o[1] == t[1] and o.hand == t.hand and o.part == t.part and type(t[2] or 0) == "number" and type(o[2] or 0) == "number" then
                used[i] = true
                t[2], t[3], t[4] = mix(t[2] or 0, o[2] or 0, w), mix(t[3] or 0, o[3] or 0, w), turn(t[4] or 0, o[4] or 0, w)
                for _, k in ipairs({ "w", "h", "len", "scale" }) do if t[k] and o[k] then t[k] = mix(t[k], o[k], w) end end
                break
            end
        end
    end
    return used
end

--- The pose at u, 0 to 1, of the way from a to b, as a table of its own.
function M.pose(kit, a, b, u)
    local near, far, w = a, b, u
    if u >= 0.5 then near, far, w = b, a, 1 - u end
    local out = soldierRig.merge(near, {})
    if a == b or u <= 0 or u >= 1 or a.dead or b.dead then return out end
    if a.scale or b.scale then out.scale = mix(a.scale or 1, b.scale or 1, u) end
    if a.gun or b.gun then
        local ga, gb = a.gun or {}, b.gun or {}
        out.gun = out.gun or {}
        out.gun.x, out.gun.y, out.gun.angle = mix(ga.x or 0, gb.x or 0, u), mix(ga.y or 0, gb.y or 0, u), turn(ga.angle or 0, gb.angle or 0, u)
    end
    if a.flipY or b.flipY then -- some of the game's frames are others upside down
        if a.flipY and b.flipY then out.flipY = M.pose(kit, a.flipY, b.flipY, u) end
        return out
    end
    if not (a.helmet and b.helmet) then return out end
    out.helmet[1], out.helmet[2] = mix(a.helmet[1], b.helmet[1], u), mix(a.helmet[2], b.helmet[2], u)
    if a.helmet[3] or b.helmet[3] then out.helmet[3] = turn(a.helmet[3] or body(a), b.helmet[3] or body(b), u) end
    if a.body or b.body then
        out.body = out.body or {}
        out.body.angle = turn(body(a), body(b), u)
        for _, k in ipairs({ "x", "y" }) do
            local p, q = a.body and a.body[k] or 0, b.body and b.body[k] or 0
            if p ~= 0 or q ~= 0 then out.body[k] = mix(p, q, u) end
        end
    end
    for _, side in ipairs(SIDES) do
        arm_between(out, kit, a, b, side, u)
        local la, lb = a.legs and a.legs[side], b.legs and b.legs[side]
        if la and lb and out.legs[side] then leg_between(out.legs[side], la, lb, u) end
    end
    things_between(out.props, far.props, u, w)
    local used = things_between(out.extra, far.extra, u, w)
    -- a cuff that only one of them has goes along with the arm it lies on
    if out.extra and not next(used) then
        local was = arms(kit, near)
        for _, e in ipairs(out.extra) do
            local side, best = nil, 1e9
            for _, s in ipairs(e[1] == "cuff" and SIDES or {}) do
                local d = was[s] and long({ e[2], e[3] }, was[s].hand) or 1e9
                if d < best then side, best = s, d end
            end
            if side and out[side] then
                local at = back(beside({ e[2], e[3] }, was[side].elbow, was[side].hand), out[side].elbow, out[side].hand)
                e[2], e[3], e[4] = at[1], at[2], (e[4] or 0) + near0(angle(out[side].elbow, out[side].hand) - was[side].fore)
            end
        end
    end
    return out
end

--- The same with numbers that can be written.
function M.rounded(t)
    for k, v in pairs(t) do
        if type(v) == "table" then M.rounded(v) elseif type(v) == "number" then t[k] = k == "scale" and math.floor(v * 1000 + 0.5) / 1000 or U.round(v) end
    end
    return t
end

-- ------------------------------------------------------------------ his weapon, which the game places by the state he is in
-- g: as in main.lua, { sprite, angle, sx, sy, x, y }, or nil for none.
function M.gun(a, b, u)
    if a == b or not (a and b) or a.sprite ~= b.sprite then return u < 0.5 and a or b end
    return { sprite = a.sprite, angle = math.rad(turn(math.deg(a.angle), math.deg(b.angle), u)), sx = mix(a.sx or 1, b.sx or 1, u), sy = mix(a.sy or 1, b.sy or 1, u),
        x = mix(a.x, b.x, u), y = mix(a.y, b.y, u) }
end
-- `own`, a pose's gun that was meant for a weapon placed by `at`, for one placed by `base`. w, h: the picture's size.
function M.moved(own, at, base, w, h)
    if not (at and base) or at == base or own.hide or at.sprite ~= base.sprite or (at.sy or 1) * (base.sy or 1) <= 0 then return own end
    local function corner(g)
        local c, s, x, y = math.cos(g.angle), math.sin(g.angle), (w / 2 + g.x) * (g.sx or 1), (h / 2 + g.y) * (g.sy or 1)
        return -c * x + s * y, -s * x - c * y
    end
    local ax, ay = corner(at)
    local bx, by = corner(base)
    own.x, own.y = (own.x or 0) + 2 * (ax - bx), (own.y or 0) + 2 * (ay - by)
    own.angle = near0((own.angle or 0) + math.deg(at.angle - base.angle))
    return own
end

-- ------------------------------------------------------------------ the picture
-- As script_rig.lua's bakePixels makes a frame, but it stays on the graphics card: there is a new one 60 times a second.
local canvas, size
function M.picture(kit, p)
    local w, h = soldierRig.SIZE, soldierRig.SIZE
    if p.size then w, h = p.size[1], p.size[2] end
    w, h = math.max(w, 100) + 16, math.max(h, 100) + 16
    local now = w .. " " .. h .. " " .. (kit.detail or 1)
    if size ~= now then
        if canvas then canvas:release() end
        local ok, new = pcall(lg.newCanvas, w, h, { msaa = 8, dpiscale = kit.detail or 1 })
        canvas, size = ok and new or lg.newCanvas(w, h, { dpiscale = kit.detail or 1 }), now
    end
    lg.push("all")
    lg.reset()
    lg.setCanvas({ canvas, stencil = true })
    lg.clear(0, 0, 0, 0)
    lg.translate(w / 2, h / 2)
    if p.scale then lg.scale(p.scale, p.scale) end
    if p.flipY then
        lg.scale(1, -1)
        p = p.flipY
    end
    local ok, why = pcall(soldierRig.draw, kit, p)
    lg.pop()
    return ok and canvas or nil, why
end

return M
