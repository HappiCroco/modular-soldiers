-- Modular Soldiers parts sheet: kit mannequin, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "mannequin",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 32, 15, 16 },
    torso = { 116, 28, 67, 43, 33, 36, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 63, 72, 31, 65, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 57, 55, 28, 48, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 128, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 128, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 128, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 128, 25, 25, 12, 13 },
    handOpen = { 10, 194, 27, 28, 13, 15 },
    handGrip = { 116, 194, 25, 25, 12, 13 },
    thighLeft = { 222, 194, 35, 58, 17, 17, 17, 42.6125 },
    shinLeft = { 328, 194, 33, 24, 16, 6, 16, 27.7916 },
    thighRight = { 10, 280, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 280, 33, 23, 16, 6, 16, 24.845 },
    bootDown = { 222, 280, 39, 34, 19, 21 },
    bootSide = { 328, 280, 49, 33, 24, 22, angle = 100 },
    dead = { 10, 363, 94, 116, 47, 58 },
  },
}
