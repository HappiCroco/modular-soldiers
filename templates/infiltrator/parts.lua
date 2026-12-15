-- Modular Soldiers parts sheet: kit infiltrator, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "infiltrator",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 29, 30, 14, 16 },
    torso = { 116, 28, 61, 41, 30, 34, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 59, 75, 29, 68, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 59, 75, 29, 68, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 131, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 131, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 131, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 131, 25, 25, 12, 13 },
    handOpen = { 10, 197, 27, 28, 13, 15 },
    handGrip = { 116, 197, 25, 25, 12, 13 },
    thighLeft = { 222, 197, 35, 57, 17, 17, 17, 41.6982 },
    shinLeft = { 328, 197, 31, 18, 15, 6, 15, 23.5994 },
    thighRight = { 10, 282, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 282, 31, 19, 15, 6, 15, 28.4987 },
    bootDown = { 222, 282, 39, 37, 19, 24 },
    bootSide = { 328, 282, 49, 34, 24, 19, angle = 70 },
    dead = { 10, 365, 94, 116, 47, 58 },
  },
}
