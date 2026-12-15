-- Modular Soldiers parts sheet: kit fj, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "fj",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 32, 15, 16 },
    torso = { 116, 28, 67, 44, 33, 37, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 63, 72, 31, 65, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 71, 79, 35, 72, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 135, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 135, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 135, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 135, 25, 25, 12, 13 },
    handOpen = { 10, 201, 27, 28, 13, 15 },
    handGrip = { 116, 201, 25, 25, 12, 13 },
    thighLeft = { 222, 201, 35, 57, 17, 17, 17, 41.6982 },
    shinLeft = { 328, 201, 31, 18, 15, 6, 15, 23.5994 },
    thighRight = { 10, 286, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 286, 31, 19, 15, 6, 15, 28.4987 },
    bootDown = { 222, 286, 39, 37, 19, 24 },
    bootSide = { 328, 286, 49, 34, 24, 19, angle = 70 },
    dead = { 10, 369, 94, 116, 47, 58 },
  },
}
