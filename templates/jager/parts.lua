-- Modular Soldiers parts sheet: kit jager, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "jager",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 29, 33, 14, 15 },
    torso = { 116, 28, 67, 44, 33, 36, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 55, 69, 27, 62, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 65, 68, 32, 61, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 125, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 125, 23, 37, 11, 11, 11, 29.2306 },
    forearmRight = { 222, 125, 23, 37, 11, 11, 11, 29.2306 },
    handFist = { 328, 125, 25, 25, 12, 13 },
    handOpen = { 10, 190, 27, 28, 13, 15 },
    handGrip = { 116, 190, 25, 25, 12, 13 },
    thighLeft = { 222, 190, 33, 53, 16, 16, 16, 39.0217 },
    shinLeft = { 328, 190, 31, 32, 15, 6, 15, 25.2907 },
    thighRight = { 10, 271, 33, 53, 16, 16, 16, 39.0054 },
    shinRight = { 116, 271, 31, 38, 15, 6, 15, 28.8299 },
    bootDown = { 222, 271, 35, 29, 17, 16 },
    bootSide = { 328, 271, 47, 23, 23, 12, angle = 100 },
    dead = { 10, 352, 94, 120, 47, 60 },
  },
}
