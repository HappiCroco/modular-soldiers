-- =============================================================================
-- POSE EDITOR (soldier viewer)
-- Right-click a soldier in the grid to open its pose here, big, over the game's
-- sprite. Drag the joint handles to move them; the soldier re-bakes as you go.
--
--   drag a handle          move it (helmet, shoulders, elbows, fold points, hands)
--   wheel on a hand        turn the hand (handAngle)
--   wheel on the helmet    turn the body; Shift + wheel: turn only the head
--   Tab                    view: overlay / ours / game
--   - / =                  overlay strength
--   Ctrl+Z / Ctrl+Y        undo, redo
--   Ctrl+S                 save (script_poseEdits.lua at the repo root; the
--                          game loads it too)
--   Esc                    back to the grid (unsaved changes stay until R)
--
-- Coordinates are the pose's own: sprite px from the sprite centre, the same
-- numbers as in script_poses.lua.
-- =============================================================================
local E = {}

local ARM_KEYS = { "shoulder", "elbow", "foreFrom", "mid", "hand" }
local LEG_KEYS = { "hip", "knee", "foot" } -- prone states: pose.legs.left/right
local VIEWS = { "overlay", "ours", "game" }

local ctx -- { baked, gameImage, root, kitName, poseName, pose, poseKey }
local view = 1
local alpha = 0.6
local Z = 7
local drag = nil -- the handle being dragged
local undo, redo = {}, {}
local dirty = {} -- poseKey -> true (edited since the last save)
E.open = false
E.message = ""

local function round(v) return math.floor(v * 2 + 0.5) / 2 end -- half-pixel steps

local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end

-- the joint fields of a pose (what the editor changes and saves)
local function joints(pose)
    local j = { helmet = copy(pose.helmet), body = { angle = pose.body and pose.body.angle or 0 } }
    for _, side in ipairs({ "left", "right" }) do
        local a = pose[side]
        if a then
            j[side] = { handAngle = a.handAngle }
            for _, k in ipairs(ARM_KEYS) do j[side][k] = copy(a[k]) end
        end
    end
    if pose.legs then
        j.legs = {}
        for _, side in ipairs({ "left", "right" }) do
            local l = pose.legs[side]
            if l then
                j.legs[side] = { footAngle = l.footAngle, toe = l.toe }
                for _, k in ipairs(LEG_KEYS) do j.legs[side][k] = copy(l[k]) end
            end
        end
    end
    return j
end

local function applyJoints(pose, j)
    pose.helmet = copy(j.helmet)
    pose.body = pose.body or {}
    pose.body.angle = j.body.angle
    for _, side in ipairs({ "left", "right" }) do
        if j[side] and pose[side] then
            for _, k in ipairs(ARM_KEYS) do pose[side][k] = copy(j[side][k]) end
            pose[side].handAngle = j[side].handAngle
        end
        if j.legs and j.legs[side] and pose.legs and pose.legs[side] then
            for _, k in ipairs(LEG_KEYS) do pose.legs[side][k] = copy(j.legs[side][k]) end
            pose.legs[side].footAngle = j.legs[side].footAngle
            pose.legs[side].toe = j.legs[side].toe
        end
    end
end

local function rotate(x, y, deg)
    local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    return x * c - y * s, x * s + y * c
end

-- the shoulder the rig would use when the pose doesn't set one
local function autoShoulder(side)
    local kit = soldierKits[ctx.kitName]
    local h = ctx.pose.helmet
    local sx, sy = rotate(kit.shoulders[side][1], kit.shoulders[side][2], ctx.pose.body and ctx.pose.body.angle or 0)
    return { h[1] + sx, h[2] + sy }
end

-- every handle: { name, side, key, x, y }
local function handles()
    local list = {}
    local h = ctx.pose.helmet
    list[#list + 1] = { name = "helmet", key = "helmet", x = h[1], y = h[2] }
    for _, side in ipairs({ "left", "right" }) do
        local a = ctx.pose[side]
        if a then
            for _, k in ipairs(ARM_KEYS) do
                local p = a[k]
                local auto = false
                if not p and k == "shoulder" then p, auto = autoShoulder(side), true end
                if p then
                    list[#list + 1] = { name = side .. " " .. k, side = side, key = k, x = p[1], y = p[2], auto = auto }
                end
            end
        end
        local l = ctx.pose.legs and ctx.pose.legs[side]
        if l then
            for _, k in ipairs(LEG_KEYS) do
                if l[k] then
                    list[#list + 1] = { name = side .. " leg " .. k, side = side, key = k, leg = true, x = l[k][1], y = l[k][2] }
                end
            end
        end
    end
    return list
end

local function center()
    return love.graphics.getWidth() / 2, love.graphics.getHeight() / 2 + 10
end
local function scale() return Z * (ctx.pose.scale or 1) end
-- zoom: as big as the window allows (a 100 px sprite fills the height)
local function fitZoom()
    local w, h = love.graphics.getDimensions()
    Z = math.max(4, math.floor(math.min(w - 20, h - 80) / 100))
end
local function toScreen(x, y)
    local cx, cy = center()
    return cx + x * scale(), cy + y * scale()
end
local function toPose(sx, sy)
    local cx, cy = center()
    return (sx - cx) / scale(), (sy - cy) / scale()
end

local function hit(mx, my)
    local best, bestD = nil, 12
    for _, hd in ipairs(handles()) do
        local sx, sy = toScreen(hd.x, hd.y)
        local d = math.sqrt((sx - mx) ^ 2 + (sy - my) ^ 2)
        if d < bestD then best, bestD = hd, d end
    end
    return best
end

-- re-bake: this kit's frame while dragging, every frame using the pose after
local function rebake(all)
    local kits = all and ctx.kits or { ctx.kitName }
    for _, kitName in ipairs(kits) do
        local kit = soldierKits[kitName]
        for _, name in ipairs(soldierPoses.ORDER) do
            local p = soldierPoses.get(name, kitName)
            if p and (p == ctx.pose or p.flipY == ctx.pose) and (all or name == ctx.poseName) then
                local ok, c = pcall(soldierRig.bake, kit, p)
                if ok then
                    ctx.baked[kitName] = ctx.baked[kitName] or {}
                    ctx.baked[kitName][name] = c
                end
            end
        end
    end
end

-- the name the pose has in soldierPoses (idle, reload3@axis...): what we save under
local function poseKey(pose)
    for k, v in pairs(soldierPoses) do
        if v == pose and type(k) == "string" and k ~= "ORDER" then
            -- prefer the plain state name when a pose is shared (fire = aim)
            if k == ctx.poseName or k == ctx.poseName .. "@" .. ctx.kitName then return k end
        end
    end
    for k, v in pairs(soldierPoses) do
        if v == pose and type(k) == "string" then return k end
    end
    return ctx.poseName
end

function E.start(c, kitName, poseName)
    local pose = soldierPoses.get(poseName, kitName)
    if not pose then return false end
    if pose.flipY then
        E.message = poseName .. " is the upside-down copy of another pose: edit that one"
        return false
    end
    ctx = c
    ctx.kitName, ctx.poseName, ctx.pose = kitName, poseName, pose
    ctx.poseKey = poseKey(pose)
    undo, redo, drag = {}, {}, nil
    E.open = true
    E.message = ""
    return true
end

local function pushUndo() undo[#undo + 1], redo = joints(ctx.pose), {} end
local function step(from, to)
    local j = table.remove(from)
    if not j then return end
    to[#to + 1] = joints(ctx.pose)
    applyJoints(ctx.pose, j)
    dirty[ctx.poseKey] = true
    rebake(true)
end

-- -----------------------------------------------------------------------------
-- saving: every pose edited so far goes into script_poseEdits.lua, merged with
-- what the file already had
-- -----------------------------------------------------------------------------
local function luaValue(v, indent)
    if type(v) == "string" then
        return string.format("%q", v)
    elseif type(v) == "number" then
        return (v == math.floor(v)) and tostring(v) or string.format("%.1f", v)
    elseif type(v) == "table" then
        local keys, parts = {}, {}
        for _, x in ipairs(v) do parts[#parts + 1] = luaValue(x) end
        for k in pairs(v) do if type(k) == "string" then keys[#keys + 1] = k end end
        table.sort(keys)
        for _, k in ipairs(keys) do parts[#parts + 1] = k .. " = " .. luaValue(v[k], (indent or "") .. "    ") end
        return "{ " .. table.concat(parts, ", ") .. " }"
    end
    return tostring(v)
end

local function save()
    soldierPoseEdits = soldierPoseEdits or {}
    for key in pairs(dirty) do
        local pose = soldierPoses[key]
        local more = soldierPoseEdits[key] and soldierPoseEdits[key].more -- what QM Engine's editor changed besides the joints
        if pose then soldierPoseEdits[key] = joints(pose) soldierPoseEdits[key].more = more end
    end
    local keys = {}
    for k in pairs(soldierPoseEdits) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = {
        "-- =========================================================",
        "-- MODULAR SOLDIERS: POSE EDITS",
        "-- Written by the soldier viewer's pose editor (right-click a pose, drag the",
        "-- joints, Ctrl+S). Applied over script_poses.lua, in the viewer and in game.",
        "-- The joints as they stand here, and in `more` what else differs from script_poses.lua.",
        "-- =========================================================",
        "soldierPoseEdits = {",
    }
    for _, k in ipairs(keys) do
        local j = soldierPoseEdits[k]
        out[#out + 1] = ('    ["%s"] = {'):format(k)
        if j.helmet then out[#out + 1] = "        helmet = " .. luaValue(j.helmet) .. ", body = " .. luaValue(j.body) .. "," end
        for _, side in ipairs({ "left", "right" }) do
            if j[side] then out[#out + 1] = "        " .. side .. " = " .. luaValue(j[side]) .. "," end
        end
        if j.legs then
            out[#out + 1] = "        legs = {"
            for _, side in ipairs({ "left", "right" }) do
                if j.legs[side] then out[#out + 1] = "            " .. side .. " = " .. luaValue(j.legs[side]) .. "," end
            end
            out[#out + 1] = "        },"
        end
        if j.more then out[#out + 1] = "        more = " .. luaValue(j.more) .. "," end
        out[#out + 1] = "    },"
    end
    out[#out + 1] = "}"
    out[#out + 1] = "return soldierPoseEdits"
    local path = ctx.root .. "script_poseEdits.lua"
    local text, was = table.concat(out, "\n") .. "\n", io.open(path, "rb")
    if was then -- the line ends the file has
        if was:read("*a"):find("\r\n", 1, true) then text = text:gsub("\n", "\r\n") end
        was:close()
    end
    local f = io.open(path, "wb")
    if not f then E.message = "could not write " .. path; return false end
    f:write(text)
    f:close()
    dirty = {}
    E.message = "saved " .. #keys .. " pose(s) to script_poseEdits.lua (" .. os.date("%H:%M:%S") .. ")"
    return true
end

-- Starts over: the poses were read again.
function E.forget() dirty, undo, redo, drag, E.open = {}, {}, {}, nil, false end

-- -----------------------------------------------------------------------------
-- drawing
-- -----------------------------------------------------------------------------
function E.draw()
    local lg = love.graphics
    fitZoom()
    lg.clear(0.36, 0.38, 0.30, 1)
    local cx, cy = center()
    local game = ctx.gameImage(ctx.gameBody(ctx.kitName, ctx.poseName))
    local ours = ctx.baked[ctx.kitName] and ctx.baked[ctx.kitName][ctx.poseName]
    local v = VIEWS[view]
    -- both images are drawn at sprite scale (1 sprite px = Z screen px)
    local function drawImg(img, a)
        if not img then return end
        img:setFilter("nearest", "nearest")
        local w, h = img:getDimensions()
        lg.setColor(1, 1, 1, a)
        lg.draw(img, cx, cy, 0, Z, Z, w / 2, h / 2)
    end
    if v == "game" or v == "overlay" then drawImg(game, 1) end
    if v == "ours" then drawImg(ours, 1) end
    if v == "overlay" then drawImg(ours, alpha) end
    -- the arm chains
    lg.setLineWidth(2)
    for _, side in ipairs({ "left", "right" }) do
        local a = ctx.pose[side]
        if a then
            local pts = {}
            local s = a.shoulder or autoShoulder(side)
            for _, p in ipairs({ s, a.elbow, a.foreFrom, a.mid, a.hand }) do
                if p then
                    local x, y = toScreen(p[1], p[2])
                    pts[#pts + 1] = x
                    pts[#pts + 1] = y
                end
            end
            lg.setColor(side == "left" and { 0.3, 0.8, 1, 0.9 } or { 1, 0.6, 0.2, 0.9 })
            if #pts >= 4 then lg.line(pts) end
        end
        local l = ctx.pose.legs and ctx.pose.legs[side]
        if l then
            local pts = {}
            for _, k in ipairs(LEG_KEYS) do
                local x, y = toScreen(l[k][1], l[k][2])
                pts[#pts + 1] = x
                pts[#pts + 1] = y
            end
            lg.setColor(side == "left" and { 0.3, 0.8, 1, 0.6 } or { 1, 0.6, 0.2, 0.6 })
            lg.line(pts)
        end
    end
    -- handles
    local mx, my = love.mouse.getPosition()
    local over = drag or hit(mx, my)
    for _, hd in ipairs(handles()) do
        local x, y = toScreen(hd.x, hd.y)
        local col = hd.key == "helmet" and { 1, 1, 0.3 } or (hd.side == "left" and { 0.3, 0.8, 1 } or { 1, 0.6, 0.2 })
        lg.setColor(0, 0, 0, 0.8)
        lg.circle("fill", x, y, 7)
        lg.setColor(col[1], col[2], col[3], hd.auto and 0.5 or 1)
        if hd.leg then -- legs: squares
            lg.rectangle(hd.key == "foot" and "line" or "fill", x - 4.5, y - 4.5, 9, 9)
        else
            lg.circle(hd.key == "hand" and "line" or "fill", x, y, 5)
        end
        if over and over.name == hd.name then
            lg.setColor(1, 1, 1, 1)
            lg.circle("line", x, y, 10)
        end
    end
    lg.setLineWidth(1)
    -- text
    lg.setColor(0, 0, 0, 0.6)
    lg.rectangle("fill", 0, 0, lg.getWidth(), 58)
    lg.setColor(1, 1, 1, 1)
    local title = ("%s  %s   (saved as \"%s\")   view: %s"):format(ctx.kitName, ctx.poseName, ctx.poseKey, v)
    lg.print(title, 8, 4)
    lg.print("drag joints | wheel on a hand: turn it | wheel on a foot: turn it, T: side/down | wheel on helmet: body (Shift: head) | Tab view | -/= overlay | Ctrl+Z | Ctrl+S save | Esc", 8, 22)
    local info = E.message
    if over then
        local p = { over.x, over.y }
        info = ("%s: %.1f, %.1f%s"):format(over.name, p[1], p[2], over.auto and "  (from the kit; drag to set it)" or "")
        if over.key == "hand" then
            info = info .. ("   handAngle %s"):format(tostring(ctx.pose[over.side].handAngle or 0))
        elseif over.key == "helmet" then
            info = info .. ("   body %.0f   head %s"):format(ctx.pose.body and ctx.pose.body.angle or 0, tostring(ctx.pose.helmet[3] or "= body"))
        end
    end
    lg.print(info, 8, 40)
end

-- -----------------------------------------------------------------------------
-- input
-- -----------------------------------------------------------------------------
function E.mousepressed(x, y, button)
    if button ~= 1 then return end
    local hd = hit(x, y)
    if hd then
        pushUndo()
        drag = hd
    end
end

function E.mousemoved(x, y)
    if not drag then return end
    local px, py = toPose(x, y)
    px, py = round(px), round(py)
    if drag.key == "helmet" then
        ctx.pose.helmet[1], ctx.pose.helmet[2] = px, py
    elseif drag.leg then
        ctx.pose.legs[drag.side][drag.key] = { px, py }
    else
        ctx.pose[drag.side][drag.key] = { px, py }
    end
    drag.x, drag.y = px, py
    dirty[ctx.poseKey] = true
    rebake(false)
end

function E.mousereleased(_, _, button)
    if button == 1 and drag then
        drag = nil
        rebake(true)
    end
end

function E.wheelmoved(dy)
    local mx, my = love.mouse.getPosition()
    local hd = hit(mx, my)
    if not hd then return end
    pushUndo()
    local step = dy > 0 and 5 or -5
    if hd.leg and hd.key == "foot" then
        -- turn the side-lying foot (the toe's angle off the shin)
        local l = ctx.pose.legs[hd.side]
        l.footAngle = ((l.footAngle or 58) + step) % 360
    elseif hd.key == "hand" then
        local a = ctx.pose[hd.side]
        a.handAngle = ((a.handAngle or 0) + step) % 360
        if a.handAngle > 180 then a.handAngle = a.handAngle - 360 end
    elseif hd.key == "helmet" then
        local shift = love.keyboard.isDown("lshift", "rshift")
        if shift then
            local body = ctx.pose.body and ctx.pose.body.angle or 0
            ctx.pose.helmet[3] = (ctx.pose.helmet[3] or body) + step / 5
        else
            ctx.pose.body = ctx.pose.body or {}
            ctx.pose.body.angle = (ctx.pose.body.angle or 0) + step / 5
        end
    else
        undo[#undo] = nil
        return
    end
    dirty[ctx.poseKey] = true
    rebake(true)
end

function E.keypressed(key)
    local ctrl = love.keyboard.isDown("lctrl", "rctrl")
    if key == "escape" then
        E.open = false
    elseif key == "tab" then
        view = view % #VIEWS + 1
    elseif key == "-" then
        alpha = math.max(0.1, alpha - 0.1)
    elseif key == "=" then
        alpha = math.min(1, alpha + 0.1)
    elseif key == "z" and ctrl then
        step(undo, redo)
    elseif key == "y" and ctrl then
        step(redo, undo)
    elseif key == "s" and ctrl then
        save()
    elseif key == "t" then
        -- with the mouse on a foot: the toe lies to one side, the other, or
        -- points down into the ground
        local mx, my = love.mouse.getPosition()
        local hd = hit(mx, my)
        if hd and hd.leg and hd.key == "foot" then
            pushUndo()
            local l = ctx.pose.legs[hd.side]
            local cur = l.toe or (hd.side == "left" and -1 or "down")
            l.toe = (cur == -1 and 1) or (cur == 1 and "down") or -1
            dirty[ctx.poseKey] = true
            rebake(true)
            E.message = hd.side .. " foot: " .. (l.toe == "down" and "toe down" or "on its side")
        end
    end
end

return E
