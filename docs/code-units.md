# Build a unit in code

Every soldier Modular Soldiers draws comes from a **kit**: a Lua table of colours, part sizes and gear, drawn onto
shared **poses** (where the head, arms, hands and legs are in each state). A new unit is usually a copy of an
existing kit with new colours and a few parts changed; every pose comes for free.

Working examples, each a `script_look.lua` in its own mod: Sturmgrenadiers (a recoloured Volksgrenadier with
camouflage), Italian Blackshirts (a Wehrmacht cut with a side cap drawn in code), Stosstruppen (black uniform, a gas
mask, an ammo belt drawn as a curve).

## The look file

```lua
-- Loaded after Modular Soldiers; without it, do nothing.
if not (soldierKits and soldierKits.copy and soldierKits.axis) then return end

local kit = soldierKits.copy(soldierKits.axis) -- start from the Wehrmacht rifleman
kit.name = "myUnit"

local c = kit.colors                           -- hex colours, no #
c.uniform, c.uniformLight, c.uniformShade = "3b4a5c", "5d6f86", "28323f"
c.helmet, c.helmetDark = "2f3a44", "1b2228"
c.trousers, c.boot = "333d48", "1d1f22"

kit.dead.straps = "4a4033"                     -- the body on the ground (see below)
soldierKits.myUnit = kit

-- Poses: borrow every pose from the Wehrmacht family.
if soldierPoses and soldierPoses.addKit then soldierPoses.addKit("myUnit", "axis", true) end
-- The unit: drawn with kit "myUnit", the game's "axis" unit underneath.
if modularSoldiers and modularSoldiers.addVariant then
    modularSoldiers.addVariant("myUnit", "axis", "My Unit Soldier")
end
```

Load it from your `qm.toml` (see [`examples/paintedUnit/qm.toml`](../examples/paintedUnit/qm.toml) for the two
patches: a `module` with your file and a `copy` that requires it at the end of `main.lua`), and require Modular
Soldiers in `mod.json`.

## What's in a kit

Read the kits in [`script_kits.lua`](../script_kits.lua) for every key; the ones you'll touch most:

| Key | What it is |
|---|---|
| `colors` | Every colour by role: `uniform`, `uniformLight`, `uniformShade`, `outline`, `helmet`, `helmetDark`, `skin`, `gear`, `strap`, `trousers`, `boot`, `pouch`, `belt`... Parts name the colour they use (`tone = "gear"`). |
| `parts` | Each piece of the soldier: `helmet`, `torso`, `packBand`, `strap`, `cuff`, `haversack`... with radii (`rx`, `ry`), a `tone`, and a `kind` (`band`, `curve`, `dot`, `mesh`, `poly`...). `hidden = true` leaves a part out. |
| `body` | Which parts sit on the back and where, upright. `crouchBody`, `crouchGear` and `proneBody` are the same for crouching and lying down. |
| `leg`, `arm` | Limb sizes and details (gaiters, cuffs). |
| `shading`, `legShading` | How strongly cloth is shaded, and its light colour. |
| `camo` | Camouflage spots: `{ seed, density, spots = { { colourName, count, minR, maxR }, ... } }`. |
| `dead` | The front-view body: `belt` (`pouches`, `ammo`, `waist`...), `boots` (`gaiters`, `tall`), `coat`, `cap`, `beret`, `steelHelmet`, `straps`, `shirt`, `tie`, `edge`... |

### Drawing a part yourself

A part can carry its own `draw` function, called with the kit, in the part's place and turned with it. The
helmet's also gets its radii:

```lua
kit.parts.helmet = { rx = 9.2, ry = 10, draw = function(kit, rx, ry)
    local k = kit.colors
    soldierRig.meshShape({ -4.8, -10.8, 4.8, -10.8, 9.4, -8.2, 10.4, -4.2, 9.6, 1.6, 4.8, 10.7,
        -4.8, 10.7, -9.6, 1.6, -10.4, -4.2, -9.4, -8.2 },
        { fill = k.helmet, light = k.helmetLight or k.helmet, edge = k.outline, edgeW = 1.25 })
end }
```

Inside it you draw with LÖVE (`love.graphics`) in sprite pixels around the part's centre, facing down; the rig
has helpers (`soldierRig.meshShape`, `soldierRig.hex`).

### Poses

`soldierPoses.addKit(name, family, borrowAll)` says which poses the kit uses. With `borrowAll` true it takes all
of `family`'s poses (`"axis"`, `"allied"`, `"vg"`, `"officer"`...). A single pose can be changed for one kit by
copying it to `soldierPoses["<state>@<kit>"]` and moving joints: see the Stosstruppen look, which straightens a leg
in the prone poses.

## Preview

The soldier viewer shows your kit next to the game's unit it borrows from:

```
love tools/soldierViewer --look path/to/myUnit/script_look.lua --kit myUnit
```

R reloads your file after each change. Right-click a soldier to move its joints in the pose editor.

## Mixing in painted pieces

A coded unit can have some pieces painted by hand, say a head the code can't draw. Paint them on a parts sheet
as in [Paint a unit](painting-units.md) and add `modularSoldiers.paint("myUnit", "<your mod id>", "parts")` after
registering the kit: painted pieces win, the code draws the rest.

## Next

[Put your unit in battle](in-battle.md).
