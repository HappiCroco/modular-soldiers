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
- `script_poseEdits.lua` is written by the owner in the viewer's pose editor: never overwrite it.
- `templates/` is generated: `love tools/soldierViewer --kit all --template templates` after kit or pose changes
  (it also loads the unit mods' looks from `../mnb-qm-mods`, so `sturm`, `ita`, `stoss` sheets come along).
- `docs/` is for other modders: plain words, short. `examples/` must keep working (`qm.py check
  ../modular-soldiers/examples/paintedUnit`).
- Reference, not copy: nothing of the game's art goes in this repo (the viewer reads the game's sprites from the
  install at run time only).
- Commit and push only when asked; git identity is HappiCroco (local config).
