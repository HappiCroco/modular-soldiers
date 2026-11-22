# Handoff: the front-view dead body (modularSoldiers)

## What this is
The mod redraws Mud and Blood's soldier sprites from code (LÖVE 11 / LuaJIT). Pressing F2 in the game swaps the
game's sprite globals for canvases baked by the mod. Every state is top-down except `dead`. The dead frame is a
front-view figure thrown back: bare head in profile with the mouth open, the fist down at screen left, the other
arm flung out with an open hand, and the right knee buckling.

All six kits share one body drawing and differ only in what they wear: allied (US), commando, sarge, axis
(Wehrmacht), ss and officer. Fixing the body fixes all six.

**Your job:** make our dead body closer to the game's. The trousers and boots are in a good state.
What needs the most work is the clothing detail (shirt, belt and pouches, straps), some blurriness, and the
officer (cap, collar under the coat).

## Files
- `modularSoldiers/script_dead.lua`: the whole drawing. The kit-independent setup comes first, then:
  - `shape(pts, fill, o)`: one outlined part. The flat point list is triangulated into a mesh with a colour per
    vertex.
  - `o.grad = {ax, ay, bx, by, fill2}`: a linear gradient across the part.
  - The dark edge is drawn *inside* the polygon. Before drawing, the polygon is pushed outward by `o.grow`
    (default `GROW = 1.3` px). `grow = 0` means the points sit exactly on the game's silhouette.
  - `o.ew`: the edge width. `o.edge`: the edge colour. `o.noEdge`: no edge.
  - `line(pts, hex, width)`: a plain stroke. `camo(kit, pts, ...)`: SS camouflage spots, masked to a shape.
  - The parts, back to front: `feet`, `legs`, `coat` (officer), `armLeft`, `armRight`, `torso`, `belt`, `head`.
  - Coordinates are pixels of the US frame (94x116, origin top-left). `D.draw` centres them on the canvas.
    `kit.dead.dy` shifts the whole figure down (the officer's frame is 94x123, his body 7 px lower).
- `modularSoldiers/script_kits.lua`, end of file: each kit's `dead = {...}`, meaning which pieces it wears:
  - `belt`: `pouches` (US), `ammo` (German chest stacks), `waist` (SS)
  - `boots`: `gaiters` or `tall`
  - flags: `cap`, `coat`, `beret`, `bareForearms`, `tear`
  - `straps` colour, `edge` colour, `pouch` colour, `blond`, `camoScale`, `dy`
  - The kit's `colors` table supplies the cloth colours: `uniform`, `uniformLight`, `uniformShade`, `trousers`,
    `boot`, `gaiter`, `skin`, `pouch`, `belt`.
- `modularSoldiers/script_poses.lua`: `P.dead` (size 94x116) and `P["dead@officer"]` (94x123). They only mark
  the pose as `dead = true`.
- `modularSoldiers/script_rig.lua`, in `R.bake`: when a pose has `dead`, it calls `soldierDead.draw`.

## The game's reference sprites (look, don't copy)
`D:/Games/Steam/steamapps/common/MudandBlood/sprites/`
- `allied_dead.png`, `axis_dead.png`, `sarge_dead.png`, `ss_dead.png`: 94x116
- `officer_dead.png`: 94x123
- No commando frame exists; ours is our own design (red beret).

## Rendering and comparing
`D:/Programming/LOVE/lovec.exe` runs LÖVE projects headless-ish. From `GitHub/mnb-qm-mods`:

```
# bake our dead frames to PNGs (one per kit) in <outdir>
lovec tools/soldierViewer --export <outdir> --kit allied,commando,sarge,axis,ss,officer --poses dead

# shape diff against the game's sprite: writes a zoomed picture and prints the match % and per-row widths
# (grey = both, red = only ours, blue = only the game's)
lovec tools/maskdiff out.png 6 <game.png> <ours.png>                  # silhouette
lovec tools/maskdiff out.png 6 <game.png> <ours.png> 0 0 94 116 dark  # the dark lines between parts
lovec tools/maskdiff out.png 6 <game.png> <ours.png> x y w h skin     # skin pixels only

# the interactive viewer and pose editor (number keys switch kit)
"Soldier Viewer.bat"
```

Current US silhouette match: about 93%. You may add your own measuring tools (zoomed crops, palette maps,
overlays) under `tools/`.

## Rules (keep them)
- **Reference, not copy.** Measure the game's sprite (positions, proportions, colours) and redraw it as our own
  shapes in `script_dead.lua`.
  - Not allowed: shipping their PNG or pieces of it, or pasting their pixels into ours.
  - Also not allowed: any script that converts their sprite into our polygons automatically.
  - Place points by hand, then check them with the tools.
- Never commit game files, dumps or the reference PNGs. Commit only when asked. Never change `mnb.exe`
  or anything in the game folder.
- `modularSoldiers/script_poseEdits.lua` is edited by hand in the pose editor: never overwrite it.
- Keep the existing comment style: say where a measurement came from (e.g. "8x crop of axis_dead").
- After editing, check that it compiles and the mod's patches still apply:
  `python tools/qm.py check modularSoldiers`
  To test in game: restart the game, press F2.

## Known gaps (start here)
1. **US belt and pouches** (rows 49-70): the game's upper row has three pouches on a wide dark webbing belt and
   the lower row has four. Each pouch has a light flap top, a dark edge and a lid line. Ours is close but still
   flatter and softer.
2. **Shirt:** the game's shirt has more dark fold lines (placket, collar, strap edges) than ours.
3. **Blur:** the canvas is multisampled and the parts use gradients, while the game's art has crisper edges.
   The blurry areas should get crisper.
4. **Officer:** the cap is too big and blocky. The game's crown is a smaller wedge, peaked at the back, with a
   silver cord. The green collar and shirt should show inside the open coat.
5. **German chest ammo stacks** (`belt = "ammo"`): ours are neat boxes. The game's are ragged, with slanted grey
   bars and the green shirt showing between the two stacks.
6. **Hair:** the game's is a ragged mop with tufts. Ours is smoother.
