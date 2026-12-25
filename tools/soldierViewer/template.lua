-- =============================================================================
-- PARTS SHEETS (soldier viewer --template <dir>)
-- For each kit asked for, writes <dir>/<kit>/:
--   parts.png   one box per body part, each drawn by the rig on its own: the
--               head, the torso (upright / hunched / lying flat), each upper
--               arm and forearm, basic and pose-specific hands, each thigh
--               and shin, both boot positions, and the body on the ground.
--   guides.png  same size, transparent: the joints each piece hangs from (red)
--               and, for limbs, the far joint it stretches to (red, joined by a
--               line). Optional hands keep their pose and get only a cross.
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
local LABEL = 18 -- room for the default font's descenders above each box
local MAX_W = 460
local DETAIL = 1 -- pixels per unit of the boxes (--detail 2: a sheet twice the size, for 200x200 frames)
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

-- Upper arm / forearm lengths for this kit's sheet: the arm at its full length,
-- the longest it shows in nearly every pose (ARM_SHARE of them: one or two odd
-- poses may still reach a little further). Seen from above an arm only ever looks
-- shorter than it is (raised or lowered toward you), so every pose then shortens
-- the painted piece, the way the eye expects, rather than stretching it. (Until
-- 2026-12-18 the average of the rifle poses: reloads and unjams pulled the
-- painting out to twice its length.)
local ARM_SHARE = 0.9
local function armLengths(kit, poseKit)
    local ups, fores = {}, {}
    for _, state in ipairs(soldierPoses.ORDER or { "idle", "aim", "fire" }) do
        local pose = soldierPoses.get(state, poseKit)
        pose = pose and (pose.flipY or pose)
        if pose and pose.helmet and not pose.dead then
            local h, angle = pose.helmet, pose.body and pose.body.angle or 0
            for _, side in ipairs({ "left", "right" }) do
                local p = pose[side]
                if p and p.elbow and p.hand and kit.shoulders and kit.shoulders[side] then
                    local sx, sy = rotate(kit.shoulders[side][1], kit.shoulders[side][2], angle)
                    local S = p.shoulder or { h[1] + sx, h[2] + sy }
                    ups[#ups + 1] = dist(S, p.elbow)
                    fores[#fores + 1] = dist(p.foreFrom or p.elbow, p.hand)
                end
            end
        end
    end
    if #ups == 0 then return 16, 16 end
    local function share(list)
        table.sort(list)
        return list[math.max(1, math.ceil(#list * ARM_SHARE))]
    end
    local function clamp(v) return math.max(10, math.min(40, v)) end
    return clamp(share(ups)), clamp(share(fores))
end
T.armLengths = armLengths

-- Draws fn() around the centre of a scratch canvas and crops it to what was
-- drawn. Returns the pixels and the pivot inside them, or nil if empty.
local function render(fn, clip)
    local canvas = lg.newCanvas(WORK, WORK, { msaa = 8, dpiscale = DETAIL })
    lg.push("all")
    lg.setCanvas({ canvas, stencil = true })
    lg.clear(0, 0, 0, 0)
    lg.origin()
    if clip then lg.setScissor(0, WORK / 2 + clip[1], WORK, clip[2] - clip[1]) end
    lg.translate(WORK / 2, WORK / 2)
    local ok, err = pcall(fn)
    lg.pop()
    if not ok then canvas:release(); error(err, 0) end
    local data = canvas:newImageData()
    canvas:release()
    local x0, y0, x1, y1 = WORK * DETAIL, WORK * DETAIL, -1, -1
    for y = 0, WORK * DETAIL - 1 do
        for x = 0, WORK * DETAIL - 1 do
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
    x0, y0, x1, y1 = math.floor(x0 / DETAIL), math.floor(y0 / DETAIL), math.floor(x1 / DETAIL), math.floor(y1 / DETAIL)
    -- symmetric about the pivot sideways, so a mirrored piece stays on its joint
    local half = math.max(WORK / 2 - x0, x1 - WORK / 2) + PAD
    x0, x1 = math.max(0, math.floor(WORK / 2 - half)), math.min(WORK - 1, math.ceil(WORK / 2 + half))
    y0, y1 = math.max(0, y0 - PAD), math.min(WORK - 1, y1 + PAD)
    local w, h = x1 - x0 + 1, y1 - y0 + 1
    local out = love.image.newImageData(w * DETAIL, h * DETAIL)
    out:paste(data, 0, 0, x0 * DETAIL, y0 * DETAIL, w * DETAIL, h * DETAIL)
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
    local function addLimb(name, fn, clip, length, kneeBlend)
        local pixels, ax, ay = render(fn, clip)
        if not pixels then return end
        if kneeBlend then
            -- Feather the shin over the thigh's round knee so the two pieces
            -- can turn independently without exposing the edge of a crop.
            pixels:mapPixel(function(_, y, r, g, b, a)
                local t = math.max(0, math.min(1, (y / DETAIL - ay + 2) / kneeBlend))
                return r * t, g * t, b * t, a * t
            end)
        end
        list[#list + 1] = { name = name, pixels = pixels, ax = ax, ay = ay, bx = ax, by = ay + length }
    end
    local function torso(name, state)
        local pose = soldierPoses.get(state, poseKit)
        if not pose then return end
        pose = pose.flipY or pose
        local posedKit = R.poseKit(kit, pose)
        local pixels, ax, ay = render(function()
            if name == "torsoCrouch" then
                -- Join the belt to the shoulders with the sides of the jacket.
                -- The rig's separate oval is only needed on older sheets.
                local c = posedKit.colors
                soldierRig.meshShape({ -11, -46, 11, -46, 13, -41, 14, -21,
                    16, -10, 10, -6, -10, -6, -16, -10, -14, -21, -13, -41 },
                    { fill = c.uniformShade, light = c.uniform, edge = c.outline, edgeW = posedKit.ow })
            elseif pose.legs then
                R.back(posedKit, pose)
            end
            R.torso(posedKit, pose, name == "torsoCrouch")
        end)
        if pixels then
            return { name = name, pixels = pixels, ax = ax, ay = ay, state = state,
                mirrored = R.gearMirrored(kit, pose) }
        end
    end

    add("head", render(function() R.head(kit) end))
    local upright = torso("torso", "idle")
    list[#list + 1] = upright
    local crouch = torso("torsoCrouch", "pinCover")
    if crouch then list[#list + 1] = crouch end
    local prone = soldierPoses.get("proneAim", poseKit)
    if prone and prone.legs then list[#list + 1] = torso("torsoProne", "proneAim") end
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
    add("handFist", render(function() soldierHands.draw(kit, "mitten", 0, 0, 0) end))
    add("handOpen", render(function() soldierHands.draw(kit, "palmUp", 0, 0, 0, false, true) end))
    add("handGrip", render(function() soldierHands.draw(kit, "knifeGrip", 0, 0, -90) end))
    if prone and prone.legs and kit.leg then
        local posedKit = R.poseKit(kit, prone)
        local bootLegs = {}
        local bootOffset = kit.leg.bootRy * 0.5
        for _, side in ipairs({ "Left", "Right" }) do
            local s = side:lower()
            local source = prone.legs[s]
            if source then
                local thigh = dist(source.hip, source.knee)
                local shin = dist(source.knee, source.foot) - bootOffset
                local leg = soldierKits.copy(source)
                leg.hip, leg.knee, leg.foot = { 0, 0 }, { 0, thigh }, { 0, thigh + shin + bootOffset }
                addLimb("thigh" .. side, function() R.leg(posedKit, leg, s, "thigh") end, nil, thigh)
                leg.hip, leg.knee, leg.foot = { 0, -thigh }, { 0, 0 }, { 0, shin + bootOffset }
                addLimb("shin" .. side, function() R.leg(posedKit, leg, s, "clothing") end,
                    { -2, WORK / 2 }, shin, (leg.kneeR or kit.leg.kneeR) * 0.8)
                local mode = source.toe or (s == "left" and -1 or "down")
                local name = mode == "down" and "bootDown" or "bootSide"
                leg.hip, leg.knee, leg.foot = { 0, -shin - thigh }, { 0, -shin }, { 0, bootOffset }
                bootLegs[name] = leg
            end
        end
        for _, name in ipairs({ "bootDown", "bootSide" }) do
            local leg = soldierKits.copy(bootLegs[name] or bootLegs.bootDown or bootLegs.bootSide)
            leg.toe, leg.toeSide = name == "bootDown" and "down" or 1, 1
            local angle = leg.footAngle or kit.leg.footAngle or 58
            add(name, render(function() R.leg(posedKit, leg, "right", "boot") end))
            if name == "bootSide" then list[#list].angle = angle end
        end
    end
    local dead = soldierPoses.get("dead", poseKit)
    if dead then
        local pixels = soldierRig.bakePixels(kit, dead)
        local w, h = pixels:getWidth() / DETAIL, pixels:getHeight() / DETAIL
        list[#list + 1] = { name = "dead", pixels = pixels, ax = w / 2, ay = h / 2 }
    end
    -- Keep the same order across kits, including grips a kit may use later.
    local maps = {}
    for map in pairs(soldierRig.HAND_DETAIL) do maps[#maps + 1] = map end
    table.sort(maps, function(a, b) return soldierRig.HAND_DETAIL[a] < soldierRig.HAND_DETAIL[b] end)
    for _, map in ipairs(maps) do
        local name = soldierRig.HAND_DETAIL[map]
        add(name, render(function() assert(soldierHands.draw(kit, map, 0, 0, 0), name) end))
        assert(list[#list].name == name, "empty hand box: " .. name)
        list[#list].detail = true
    end
    return list
end

local function writeFile(path, data)
    local f = assert(io.open(path, "wb"))
    f:write(data)
    f:close()
end

local function mkdir(path)
    if T.mkdir then return T.mkdir(path) end
    os.execute('mkdir "' .. path:gsub("/", "\\") .. '" 2>nul')
end

-- Canvas RGB is premultiplied. PNGs get straight alpha so the cut-outs can be
-- loaded as ordinary images without darkening their antialiased edges twice.
local function savePNG(path, canvas)
    local data = canvas:newImageData()
    data:mapPixel(function(_, _, r, g, b, a)
        if a > 0 and a < 1 then return math.min(1, r / a), math.min(1, g / a), math.min(1, b / a), a end
        return r, g, b, a
    end)
    writeFile(path, data:encode("png"):getString())
end

-- One piece as the rig draws it, with straight alpha: pixels, and the joint inside them.
local made = {}
function T.piece(kitName, name, detail)
    local id = kitName .. " " .. detail
    if not made[id] then
        local kit, poseKit = T.kit(kitName)
        kit = soldierKits.copy(kit)
        kit.detail, DETAIL = detail, detail
        made[id] = {}
        for _, p in ipairs(pieces(kit, poseKit)) do made[id][p.name] = p end
    end
    local p = made[id][name]
    if not p then return nil end
    local pixels = p.pixels:clone()
    pixels:mapPixel(function(_, _, r, g, b, a)
        if a > 0 and a < 1 then return math.min(1, r / a), math.min(1, g / a), math.min(1, b / a), a end
        return r, g, b, a
    end)
    return pixels, p.ax, p.ay
end

function T.write(dir, kitName, examples, detail, name)
    local kit, poseKit = T.kit(kitName)
    if not kit then return false, "no kit " .. kitName end
    DETAIL = detail or 1
    if DETAIL > 1 then
        kit = soldierKits.copy(kit)
        kit.detail = DETAIL
    end
    local list = pieces(kit, poseKit)
    -- flow the boxes into rows
    local x, y, rowH, W = GAP, GAP, 0, 0
    local heading
    for _, p in ipairs(list) do
        if p.detail and not heading then
            heading = y + rowH + LABEL + GAP
            x, y, rowH = GAP, heading + LABEL + GAP, 0
        end
        local w, h = p.pixels:getWidth() / DETAIL, p.pixels:getHeight() / DETAIL
        if x > GAP and x + w > MAX_W then x, y, rowH = GAP, y + rowH + LABEL + GAP, 0 end
        p.x, p.y = x, y + LABEL
        x = x + math.max(w, 96) + GAP
        rowH = math.max(rowH, h)
        W = math.max(W, x)
    end
    local H = y + rowH + LABEL + GAP
    local sheet, guides = lg.newCanvas(W, H, { dpiscale = DETAIL }), lg.newCanvas(W, H, { dpiscale = DETAIL })
    local layout = {}
    lg.push("all")
    lg.setLineStyle("rough")
    if heading then
        lg.setCanvas(sheet)
        lg.setColor(0.75, 0.75, 0.75, 1)
        lg.print("Optional hands   /   Keep each pose as shown", GAP, heading)
    end
    for _, p in ipairs(list) do
        local w, h = p.pixels:getWidth() / DETAIL, p.pixels:getHeight() / DETAIL
        local box = string.format("{ %d, %d, %d, %d, %g, %g", p.x, p.y, w, h, p.ax, p.ay)
        if p.by then box = box .. string.format(", %g, %g", p.bx, p.by) end
        if p.state then box = box .. string.format(", state = %q, mirrored = %s", p.state, tostring(p.mirrored)) end
        if p.name == "torsoCrouch" then box = box .. ", completeCrouch = true" end
        if p.angle then box = box .. string.format(", angle = %g", p.angle) end
        layout[#layout + 1] = "    " .. p.name .. " = " .. box .. " },"
        lg.setCanvas(sheet)
        lg.setColor(1, 1, 1, 1)
        lg.setBlendMode("alpha", "premultiplied")
        lg.draw(lg.newImage(p.pixels, { dpiscale = DETAIL }), p.x, p.y)
        lg.setBlendMode("alpha")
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
        elseif p.name ~= "dead" and not p.detail then
            lg.setColor(0.2, 0.6, 1, 0.9)
            local tip = math.min(h - p.ay - 1, 14)
            lg.line(ax, ay + 3, ax, ay + tip)
            lg.polygon("fill", ax - 3, ay + tip - 4, ax + 3, ay + tip - 4, ax, ay + tip)
        end
    end
    lg.setCanvas()
    lg.pop()
    local out = dir .. "/" .. (name or kitName)
    mkdir(out)
    savePNG(out .. "/parts.png", sheet)
    savePNG(out .. "/guides.png", guides)
    local source = table.concat({
        "-- Modular Soldiers parts sheet: kit " .. kitName .. ", " .. #list .. " pieces.",
        "-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:",
        "-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs",
        "-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next",
        "-- to your painted parts.png; QM Engine can move a box with its picture.",
        "return {",
        "  kit = \"" .. kitName .. "\",",
        "  separateBoots = true," .. (DETAIL > 1 and "\n  detail = " .. DETAIL
            .. ", -- parts.png holds this many pixels per unit of the numbers below" or ""),
        "  pieces = {",
        table.concat(layout, "\n"),
        "  },",
        "}",
        "" }, "\n")
    writeFile(out .. "/parts.lua", source)
    local example = ({ allied = "reskin", mannequin = "paintedUnit" })[kitName]
    if examples and example then
        local folder = "examples/" .. example .. "/parts/"
        savePNG(folder .. "parts.png", sheet)
        writeFile(folder .. "parts.lua", source)
    end
    return true, #list .. " pieces, " .. W .. "x" .. H
end

return T
