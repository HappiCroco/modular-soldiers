-- =============================================================================
-- PARTS SHEETS (soldier viewer --template <dir>)
-- For each kit asked for, writes <dir>/<kit>/:
--   parts.png   one box per body part, each drawn by the rig on its own: the
--               head, the torso (upright / hunched / lying flat), each upper
--               arm and forearm, three hands (fist, open, gripping), each thigh
--               and shin, and the body on the ground. Paint over it.
--   guides.png  same size, transparent: the joints each piece hangs from (red)
--               and, for limbs, the far joint it stretches to (red, joined by a
--               line); the blue arrow is the way he faces / the fingers point.
--   parts.lua   where each box is and where its joints are; script_paint.lua
--               reads it to cut the sheet up. Ship it with the painted sheet.
-- Every piece is seen from above with him facing down (+y), except "dead"
-- (the body on the ground, front view). Limbs hang from their top joint and are
-- stretched lengthwise to reach the far joint in each pose.
-- Kit "mannequin" is the Wehrmacht kit in greys, for units painted from scratch.
-- =============================================================================
local T = {}

local PAD = 4
local GAP = 10
local LABEL = 14
local MAX_W = 460
local WORK = 256 -- scratch canvas; pieces are drawn around its centre

local lg = love.graphics

local function isHex(v) return type(v) == "string" and v:match("^%x%x%x%x%x%x$") ~= nil end

-- Every colour in a kit (deep) turned to its grey.
local function greyed(kit)
    local seen = {}
    local function walk(t)
        if seen[t] then return end
        seen[t] = true
        for k, v in pairs(t) do
            if isHex(v) then
                local r, g, b = tonumber(v:sub(1, 2), 16), tonumber(v:sub(3, 4), 16), tonumber(v:sub(5, 6), 16)
                local y = math.floor(0.299 * r + 0.587 * g + 0.114 * b + 0.5)
                t[k] = string.format("%02x%02x%02x", y, y, y)
            elseif type(v) == "table" then
                walk(v)
            end
        end
    end
    local copy = soldierKits.copy(kit)
    walk(copy)
    copy.name = "mannequin"
    return copy
end

function T.kit(name)
    if name == "mannequin" then return soldierKits.axis and greyed(soldierKits.axis), "axis" end
    return soldierKits[name], name
end

local function dist(a, b)
    local dx, dy = b[1] - a[1], b[2] - a[2]
    return math.sqrt(dx * dx + dy * dy)
end

local function rotate(x, y, deg)
    local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    return x * c - y * s, x * s + y * c
end

-- Typical upper arm / forearm lengths for this kit, from its rifle poses.
local function armLengths(kit, poseKit)
    local u, f, n = 0, 0, 0
    for _, state in ipairs({ "idle", "aim", "fire" }) do
        local pose = soldierPoses.get(state, poseKit)
        if pose and pose.helmet then
            local h, angle = pose.helmet, pose.body and pose.body.angle or 0
            for _, side in ipairs({ "left", "right" }) do
                local p = pose[side]
                if p and p.elbow and p.hand and kit.shoulders and kit.shoulders[side] then
                    local sx, sy = rotate(kit.shoulders[side][1], kit.shoulders[side][2], angle)
                    local S = p.shoulder or { h[1] + sx, h[2] + sy }
                    u, f, n = u + dist(S, p.elbow), f + dist(p.foreFrom or p.elbow, p.hand), n + 1
                end
            end
        end
    end
    if n == 0 then return 16, 16 end
    local function clamp(v) return math.max(10, math.min(26, v)) end
    return clamp(u / n), clamp(f / n)
end

local function legLengths(poseKit)
    local pose = soldierPoses.get("proneAim", poseKit)
    local t, s, n = 0, 0, 0
    for _, side in ipairs({ "left", "right" }) do
        local leg = pose and pose.legs and pose.legs[side]
        if leg then t, s, n = t + dist(leg.hip, leg.knee), s + dist(leg.knee, leg.foot), n + 1 end
    end
    if n == 0 then return 24, 22 end
    return t / n, s / n
end

-- Draws fn() around the centre of a scratch canvas and crops it to what was
-- drawn. Returns the pixels and the pivot inside them, or nil if empty.
local function render(fn, clip)
    local canvas = lg.newCanvas(WORK, WORK, { msaa = 8 })
    lg.push("all")
    lg.setCanvas({ canvas, stencil = true })
    lg.clear(0, 0, 0, 0)
    lg.origin()
    if clip then lg.setScissor(0, WORK / 2 + clip[1], WORK, clip[2] - clip[1]) end
    lg.translate(WORK / 2, WORK / 2)
    local ok, err = pcall(fn)
    lg.pop()
    if not ok then print("  (piece failed: " .. tostring(err) .. ")") return nil end
    local data = canvas:newImageData()
    canvas:release()
    local x0, y0, x1, y1 = WORK, WORK, -1, -1
    for y = 0, WORK - 1 do
        for x = 0, WORK - 1 do
            local _, _, _, a = data:getPixel(x, y)
            if a > 0 then
                if x < x0 then x0 = x end
                if x > x1 then x1 = x end
                if y < y0 then y0 = y end
                if y > y1 then y1 = y end
            end
        end
    end
    if x1 < 0 then return nil end
    -- symmetric about the pivot sideways, so a mirrored piece stays on its joint
    local half = math.max(WORK / 2 - x0, x1 - WORK / 2) + PAD
    x0, x1 = math.max(0, math.floor(WORK / 2 - half)), math.min(WORK - 1, math.ceil(WORK / 2 + half))
    y0, y1 = math.max(0, y0 - PAD), math.min(WORK - 1, y1 + PAD)
    local w, h = x1 - x0 + 1, y1 - y0 + 1
    local out = love.image.newImageData(w, h)
    out:paste(data, 0, 0, x0, y0, w, h)
    return out, WORK / 2 - x0, WORK / 2 - y0
end

-- The pieces of one kit, in sheet order: { name, pixels, ax, ay, bx, by }.
local function pieces(kit, poseKit)
    local R = soldierRig.pieces
    local list = {}
    local function add(name, pixels, ax, ay)
        if pixels then list[#list + 1] = { name = name, pixels = pixels, ax = ax, ay = ay } end
    end
    -- a limb: hangs from its top joint, reaches `length` further down
    local function addLimb(name, fn, clip, length)
        local pixels, ax, ay = render(fn, clip)
        if pixels then list[#list + 1] = { name = name, pixels = pixels, ax = ax, ay = ay, bx = ax, by = ay + length } end
    end
    local hp = kit.parts.helmet
    add("head", render(function() R.helmet(kit, hp.rx, hp.ry) end))
    add("torso", render(function() R.list(kit, kit.torso); R.list(kit, kit.body) end))
    add("torsoCrouch", render(function()
        R.list(kit, kit.torso); R.list(kit, kit.crouchBody or kit.body); R.list(kit, kit.crouchGear)
    end))
    local prone = soldierPoses.get("proneAim", poseKit)
    if prone then
        add("torsoProne", render(function()
            R.list(kit, prone.back); R.list(kit, kit.legWear)
            R.list(kit, kit.torso); R.list(kit, kit.proneBody or kit.body); R.list(kit, kit.proneGear)
        end))
    end
    local up, fore = armLengths(kit, poseKit)
    for _, side in ipairs({ "Left", "Right" }) do
        local s = side:lower()
        local band = kit.colors.armband and kit.arm.bandSide == s
        addLimb("upperArm" .. side, function()
            R.arm(kit, { shoulder = { 0, 0 }, elbow = { 0, up }, hand = { 0, up + fore }, foreTop = true, side = s, band = band },
                0, "upper")
        end, nil, up)
    end
    for _, side in ipairs({ "Left", "Right" }) do
        local s = side:lower()
        addLimb("forearm" .. side, function()
            R.arm(kit, { shoulder = { 0, -up }, elbow = { 0, 0 }, hand = { 0, fore }, foreTop = true, side = s }, 0, "fore")
        end, nil, fore)
    end
    -- hands: fingers pointing down (along the forearm, away from the wrist)
    add("handFist", render(function() R.hand(kit, 0, 0, math.pi / 2, { kind = "fist" }) end))
    add("handOpen", render(function() R.hand(kit, 0, 0, math.pi / 2, { kind = "palm" }) end))
    add("handGrip", render(function() R.hand(kit, 0, 0, math.pi / 2, { kind = "fist", thumb = "side" }) end))
    if prone and kit.leg then
        local thigh, shin = legLengths(poseKit)
        local kneeR = kit.leg.kneeR or 7
        for _, side in ipairs({ "Left", "Right" }) do
            local s = side:lower()
            local leg = { hip = { 0, 0 }, knee = { 0, thigh }, foot = { 0, thigh + shin }, toe = "down" }
            addLimb("thigh" .. side, function() R.leg(kit, leg, s) end, { -WORK / 2, thigh + kneeR * 0.5 }, thigh)
            local lower = { hip = { 0, -thigh }, knee = { 0, 0 }, foot = { 0, shin }, toe = "down" }
            addLimb("shin" .. side, function() R.leg(kit, lower, s) end, { -kneeR * 0.3, WORK / 2 }, shin)
        end
    end
    local dead = soldierPoses.get("dead", poseKit)
    if dead then
        local pixels = soldierRig.bakePixels(kit, dead)
        local w, h = pixels:getDimensions()
        list[#list + 1] = { name = "dead", pixels = pixels, ax = w / 2, ay = h / 2 }
    end
    return list
end

local function writeFile(path, data)
    local f = assert(io.open(path, "wb"))
    f:write(data)
    f:close()
end

local function mkdir(path)
    os.execute('mkdir "' .. path:gsub("/", "\\") .. '" 2>nul')
end

function T.write(dir, kitName)
    local kit, poseKit = T.kit(kitName)
    if not kit then return false, "no kit " .. kitName end
    local list = pieces(kit, poseKit)
    -- flow the boxes into rows
    local x, y, rowH, W = GAP, GAP, 0, 0
    for _, p in ipairs(list) do
        local w, h = p.pixels:getDimensions()
        if x > GAP and x + w > MAX_W then x, y, rowH = GAP, y + rowH + LABEL + GAP, 0 end
        p.x, p.y = x, y + LABEL
        x = x + math.max(w, 96) + GAP
        rowH = math.max(rowH, h)
        W = math.max(W, x)
    end
    local H = y + rowH + LABEL + GAP
    local sheet, guides = lg.newCanvas(W, H), lg.newCanvas(W, H)
    local layout = {}
    lg.push("all")
    lg.setLineStyle("rough")
    for _, p in ipairs(list) do
        local w, h = p.pixels:getDimensions()
        local box = string.format("{ %d, %d, %d, %d, %g, %g", p.x, p.y, w, h, p.ax, p.ay)
        if p.by then box = box .. string.format(", %g, %g", p.bx, p.by) end
        layout[#layout + 1] = "    " .. p.name .. " = " .. box .. " },"
        lg.setCanvas(sheet)
        lg.setColor(1, 1, 1, 1)
        lg.draw(lg.newImage(p.pixels), p.x, p.y)
        lg.setColor(0.55, 0.55, 0.55, 1)
        lg.rectangle("line", p.x - 0.5, p.y - 0.5, w + 1, h + 1) -- just outside the box
        lg.print(p.name, p.x, p.y - LABEL)
        lg.setCanvas(guides)
        local function cross(cx, cy)
            lg.setColor(1, 0.2, 0.2, 0.95)
            lg.line(cx - 4, cy, cx + 4, cy)
            lg.line(cx, cy - 4, cx, cy + 4)
        end
        local ax, ay = p.x + p.ax, p.y + p.ay
        cross(ax, ay)
        if p.by then
            local bx, by = p.x + p.bx, p.y + p.by
            lg.setColor(1, 0.2, 0.2, 0.5)
            lg.line(ax, ay, bx, by)
            cross(bx, by)
        elseif p.name ~= "dead" then
            lg.setColor(0.2, 0.6, 1, 0.9)
            local tip = math.min(h - p.ay - 1, 14)
            lg.line(ax, ay + 3, ax, ay + tip)
            lg.polygon("fill", ax - 3, ay + tip - 4, ax + 3, ay + tip - 4, ax, ay + tip)
        end
    end
    lg.setCanvas()
    lg.pop()
    local out = dir .. "/" .. kitName
    mkdir(out)
    writeFile(out .. "/parts.png", sheet:newImageData():encode("png"):getString())
    writeFile(out .. "/guides.png", guides:newImageData():encode("png"):getString())
    writeFile(out .. "/parts.lua", table.concat({
        "-- Modular Soldiers parts sheet: kit " .. kitName .. ", " .. #list .. " pieces.",
        "-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:",
        "-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs",
        "-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next",
        "-- to your painted parts.png; don't move the boxes.",
        "return {",
        "  kit = \"" .. kitName .. "\",",
        "  pieces = {",
        table.concat(layout, "\n"),
        "  },",
        "}",
        "" }, "\n"))
    return true, #list .. " pieces, " .. W .. "x" .. H
end

return T
