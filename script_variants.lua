local M = modularSoldiers
-- Soldier variants drawn from their own kit. The Brandenburg Infiltrator is
-- ours; unit mods built on this one (sturmGrenadiers) bring their own kit and
-- add their variant with M.addVariant.
local variants = {
    infiltrator = { tag = "frie", name = "Brandenburg Infiltrator", gameplay = true },
}

-- A unit mod's variant: soldiers given it (M.setVariant) wear soldierKits[name]
-- and keep the game's sprite tag `tag` for everything else.
function M.addVariant(name, tag, displayName)
    variants[name] = { tag = tag, name = displayName }
end
local KNIFE = { attack1 = true, attack2 = true, attack3 = true, attack4 = true }
local CLOAK_DELAY, REVEAL_DISTANCE = 6, 180
local frames = {}

-- A variant's frame, baked from its kit by the rig (with any painted pieces,
-- script_paint.lua), or nil (the game's sprite for its tag is drawn).
local function frame(variant, state)
    if not (variants[variant] and soldierKits[variant]) then return end
    frames[variant] = frames[variant] or {}
    local cache = frames[variant]
    if cache[state] == nil then
        local pose = soldierPoses.get(state, variant)
        if pose then cache[state] = soldierRig.bake(soldierKits[variant], pose)
        else cache[state] = false end
    end
    return cache[state] or nil
end

function M.variantFrame(soldier)
    local variant = soldier and soldier.modularVariant
    if not variants[variant] then return end
    local look = soldierKits[variant] and M.sets.of[soldierKits[variant]]
    local own = look and look:frame(soldier)
    if own or look and look.only then return own end
    return frame(variant, soldier.state) or frame(variant, "idle")
end

-- A body left on the ground: a variant's dead frame, or a reskinned unit's
-- (deco.name is the game's "<tag>_dead"), else nil (the game's own).
function M.decoFrame(deco)
    local tag = type(deco.name) == "string" and deco.name:match("^(.+)_dead$")
    local worn = M.painted and M.painted.reskins[tag]
    local kit = soldierKits[deco.modularVariant] or worn and worn.kit
    local look = kit and M.sets.of[kit]
    if look and look.only then return look:dead() end
    local own = look and look:dead() or frame(deco.modularVariant, "dead")
    if own then return own end
    return M.painted and M.painted.reskinFrame(tag, "dead") or nil
end

local function cloak(soldier)
    if not hasBuffByTag("stealth", soldier) then buffer(soldier, "stealth") end
    soldier.flagged = 0
    soldier.modularCloakDelay = CLOAK_DELAY
end

-- Give a soldier a variant's look: its sprite tag, name and kit. Shared with
-- other mods (sturmGrenadiers); returns nil for a variant we can't draw.
function M.setVariant(soldier, variant)
    local spec = variants[variant]
    if not (soldier and spec and soldierKits and soldierKits[variant]) then return nil end
    soldier.tag, soldier.name, soldier.modularVariant = spec.tag, spec.name or soldier.name, variant
    return soldier
end

local function equip(soldier, variant, startHidden)
    M.setVariant(soldier, variant)
    soldier.modularCloakDelay = CLOAK_DELAY
    if startHidden then cloak(soldier) end
    return soldier
end

function M.makeInfiltrator(soldier)
    if soldier and not soldier.modularVariant and (soldier.tag == "frie" or soldier.tag == "vg") then
        equip(soldier, "infiltrator", true)
    end
end

function M.updateVariant(soldier, dt)
    if soldier.modularVariant ~= "infiltrator" or soldier.dead ~= 0 or soldier.health <= 10 then return end
    local hidden = hasBuffByTag("stealth", soldier)
    local action = soldier.state
    local engaging = KNIFE[action] or action == "fire" or action == "proneFire"
        or action:match("^fragThrow") or soldier.onFire > 0 or soldier.pinned > 0
    if engaging then
        if hidden then
            unstealth(soldier)
            soldier.flagged = math.max(soldier.flagged, 5)
        end
    end
    if hidden or engaging or soldier.activeShooter > 0 then
        soldier.modularCloakDelay = CLOAK_DELAY
        return
    end
    soldier.modularCloakDelay = math.max(0, (soldier.modularCloakDelay or CLOAK_DELAY) - dt)
    if soldier.modularCloakDelay > 0 or soldier.moving ~= 0
        or (action ~= "idle" and action ~= "proneAim") then return end
    for _, ally in ipairs(player.deployedTroops) do
        if ally.faction == "allied" and ally.health > 10 and ally.dead == 0
            and distanceCheck2(soldier, ally) < REVEAL_DISTANCE and los2(ally, soldier) then
            soldier.modularCloakDelay = 1
            return
        end
    end
    cloak(soldier)
end

function M.usesKnife(soldier)
    return soldier.modularVariant == "infiltrator" and KNIFE[soldier.state]
        and soldier.onFire == 0 and soldier.flamer <= 0
end

function M.drawSlungPrimary(soldier)
    if not M.usesKnife(soldier) then return end
    local image = _G["side_" .. soldier.weapon.tag]
    if not image then return end
    local pose = soldierPoses.get(soldier.state, "infiltrator")
    local anchor, head = pose.slungWeapon, pose.helmet
    local bodyAngle = math.rad(pose.body.angle or 0)
    local c, s = math.cos(bodyAngle), math.sin(bodyAngle)
    local x = (head[1] + anchor[1] * c - anchor[2] * s) * 0.5
    local y = (head[2] + anchor[1] * s + anchor[2] * c) * 0.5
    c, s = math.cos(soldier.rotation), math.sin(soldier.rotation)
    local w, h = image:getDimensions()
    love.graphics.draw(image, soldier.x + x * c - y * s, soldier.y + x * s + y * c,
        soldier.rotation + bodyAngle, 0.7, 0.8, w / 2, h / 2)
end

-- ---------------------------------------------------------
-- The game turns plain German riflemen (tag "axis") into special troops:
-- the create* functions pick them off the map for special squads, and the
-- *ify ones convert one man. A soldier wearing a variant is a special trooper
-- already (unit mods' Italians and Stosstrupp keep the "axis" tag), so he is
-- hidden from the first and skipped by the second.
-- ---------------------------------------------------------
local function hideVariants(fn)
    return function(...)
        local held = {}
        for _, soldier in ipairs(player.deployedTroops) do
            if soldier.modularVariant and soldier.tag == "axis" then
                soldier.tag = "variantHeld"
                held[#held + 1] = soldier
            end
        end
        local results = { pcall(fn, ...) }
        for _, soldier in ipairs(held) do soldier.tag = "axis" end
        if not results[1] then error(results[2], 0) end
        return unpack(results, 2)
    end
end

local function skipVariant(fn)
    return function(dude, ...)
        if dude and dude.modularVariant then return end
        return fn(dude, ...)
    end
end

for _, name in ipairs({ "createFJs", "createFelds", "createLuft", "createSS", "createVolksSturm",
    "createOfficer", "createVolksGrenadier" }) do
    local key = "modularVanilla_" .. name
    _G[key] = _G[key] or _G[name]
    if _G[key] then _G[name] = hideVariants(_G[key]) end
end
for _, name in ipairs({ "feldefy", "luftefy", "jagerify", "volksify", "grenify", "officify" }) do
    local key = "modularVanilla_" .. name
    _G[key] = _G[key] or _G[name]
    if _G[key] then _G[name] = skipVariant(_G[key]) end
end

-- Console helper for testing the infiltrator at a known map position
-- (sturmGrenadiers.spawnSquad(x, y) is the Sturmgrenadier one).
function M.spawnVariant(variant, x, y)
    if not (variants[variant] and variants[variant].gameplay) or not player or player.gameState ~= 0 then return end
    local count = #player.deployedTroops
    spawnAxisTroops(x, y, "")
    local soldier = player.deployedTroops[count + 1]
    if not soldier then return end
    equip(soldier, variant, false)
    soldier.flagged = 15
    return soldier
end
