# modular-soldiers: Modular Soldiers, its modder guides and tools

Split out of `../mnb-qm-mods` on 2026-11-22. The mod's files are at the repo root (like `../mnb-coop`); QuarterMaster
links this folder as `qm-workspace/modularSoldiers`. QM, qm.toml and workflow rules live in `../mnb-qm-mods/CLAUDE.md`
(run `tools/qm.py` from there: `check modularSoldiers`, `link`, `pack`); the game-mechanics notes are in
`../mnb-qm-mods/.claude/rules/game-mechanics.md`.

- `script_rig.lua` draws a soldier from a kit and a pose (`bake` -> Image, `bakePixels` -> ImageData).
  `script_kits.lua` / `script_poses.lua` hold kits and poses; `script_dead.lua` the front-view body;
  `script_game.lua` the F2 swap and `M.frame` (every soldier body lookup in drawFiles goes through it);
  `script_variants.lua` unit-mod variants; `script_paint.lua` painted pieces (`paint`, `newUnit`, `reskin`):
  a kit's `images` (16 body parts cut from a parts sheet) replace the rig's own parts piece by piece (hooks in
  script_rig.lua: head, torso / torsoCrouch / torsoProne, arms, hands, legs, dead). The owner's design
  (2026-11-22): paint the parts, never one sprite per frame.
- **The engine (since 0.6.0):** rig, hands, props, dead, kits, poseEdits, poses, frame (`M.frame`, the body lookup
  drawFiles asks), variants, paint. `script_engine.lua` is its loader; `qm/engine.toml` holds the loader module
  (`msEngine/modularSoldiers`) and the engine's 3 game patches (dead-body variant field, deco frame, body frame;
  QuarterMaster reads qm/*.toml). Unit mods carry `qm/msEngine.lua` + `qm/msEngine.toml`, made by
  `python tools/bundle.py --into <mod folder>` (also writes the generic pair in `engine/`; `--check` says if any is
  stale), module name `msEngine/<their id>`, required first in their main.lua append. The first copy required starts
  the newest one (this mod wins a tie). Two mods carrying the same patches: QuarterMaster applies every copy (in
  game 2026-11-26 two copies nested the lookup twice), so each engine regex matches its own finished result first
  (`\(…wrapped…\)|raw`) and writes it back unchanged; the extra `after` line only sets the same field again. Keep
  the patch text identical in every copy. The engine reads mod files
  itself (script_paint.lua): it needs no happiTweaks. The owner's rule: no mod may require Modular Soldiers;
  installing it just guarantees the newest engine. `script_game.lua` (F2 swap, needs happiTweaks for the key) and
  `script_weaponArt.lua` (the owner gave up on weapon art) are this mod's extras, outside the engine, as are the
  Infiltrators' patches in qm.toml. After changing an engine script or qm/engine.toml: bump the version in
  script_engine.lua, qm/engine.toml, qm.toml and mod.json together, then bundle (with `--into` each unit mod).
  Test: `lovec tests/engineTest <case>` (cases in the file). `qm.py check modularSoldiers` checks qm/ too.
- `script_poseEdits.lua` is written by the owner in the viewer's pose editor: never overwrite it.
- `templates/` is generated: `love tools/soldierViewer --kit all --template templates` after kit or pose changes
  (it also loads the unit mods' looks from `../mnb-qm-mods`, so `sturm`, `ita`, `stoss` sheets come along).
- `docs/` is for other modders: plain words, short. `examples/` must keep working (`qm.py check
  ../modular-soldiers/examples/paintedUnit`).
- Reference, not copy: nothing of the game's art goes in this repo (the viewer reads the game's sprites from the
  install at run time only).
- Commit and push only when asked; git identity is HappiCroco (local config).
