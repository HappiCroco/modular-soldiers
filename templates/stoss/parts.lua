-- Modular Soldiers parts sheet: kit stoss, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "stoss",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 33, 37, 16, 17 },
    torso = { 116, 28, 51, 45, 25, 38, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 51, 64, 25, 57, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 57, 56, 28, 49, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 120, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 120, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 120, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 120, 25, 25, 12, 13 },
    handOpen = { 10, 186, 27, 28, 13, 15 },
    handGrip = { 116, 186, 25, 25, 12, 13 },
    thighLeft = { 222, 186, 35, 58, 17, 17, 17, 42.6125 },
    shinLeft = { 328, 186, 33, 24, 16, 6, 16, 27.7916 },
    thighRight = { 10, 272, 31, 52, 15, 15, 15, 38.9008 },
    shinRight = { 116, 272, 27, 23, 13, 6, 13, 24.7738 },
    bootDown = { 222, 272, 39, 34, 19, 21 },
    bootSide = { 328, 272, 49, 33, 24, 22, angle = 100 },
    dead = { 10, 352, 94, 116, 47, 58 },
  },
}
