-- Modular Soldiers parts sheet: kit crew, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "crew",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 32, 15, 15 },
    torso = { 116, 28, 51, 42, 25, 35, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 59, 67, 29, 60, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 59, 69, 29, 62, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 125, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 125, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 125, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 125, 25, 25, 12, 13 },
    handOpen = { 10, 191, 27, 28, 13, 15 },
    handGrip = { 116, 191, 25, 25, 12, 13 },
    thighLeft = { 222, 191, 31, 55, 15, 15, 15, 40.6125 },
    shinLeft = { 328, 191, 29, 24, 14, 6, 14, 27.7916 },
    thighRight = { 10, 274, 31, 52, 15, 15, 15, 38.0054 },
    shinRight = { 116, 274, 29, 18, 14, 6, 14, 24.845 },
    bootDown = { 222, 274, 39, 34, 19, 21 },
    bootSide = { 328, 274, 49, 33, 24, 22, angle = 100 },
    dead = { 10, 354, 94, 116, 47, 58 },
  },
}
