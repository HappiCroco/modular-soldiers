-- Modular Soldiers parts sheet: kit luft, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "luft",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 32, 15, 16 },
    torso = { 116, 28, 51, 43, 25, 36, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 51, 66, 25, 59, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 71, 79, 35, 72, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 135, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 135, 23, 37, 11, 11, 11, 29.2306 },
    forearmRight = { 222, 135, 23, 37, 11, 11, 11, 29.2306 },
    handFist = { 328, 135, 25, 25, 12, 13 },
    handOpen = { 10, 200, 27, 28, 13, 15 },
    handGrip = { 116, 200, 25, 25, 12, 13 },
    thighLeft = { 222, 200, 35, 55, 17, 17, 17, 40.0217 },
    shinLeft = { 328, 200, 33, 24, 16, 6, 16, 25.2907 },
    thighRight = { 10, 283, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 283, 33, 25, 16, 6, 16, 28.8299 },
    bootDown = { 222, 283, 39, 37, 19, 24 },
    bootSide = { 328, 283, 49, 31, 24, 20, angle = 100 },
    dead = { 10, 366, 94, 116, 47, 58 },
  },
}
