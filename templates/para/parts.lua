-- Modular Soldiers parts sheet: kit para, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "para",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 32, 15, 16 },
    torso = { 116, 28, 51, 45, 25, 38, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 51, 63, 25, 56, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 59, 69, 29, 62, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 34, 12, 12, 12, 22.5979 },
    upperArmRight = { 10, 125, 25, 34, 12, 12, 12, 22.5979 },
    forearmLeft = { 116, 125, 23, 37, 11, 11, 11, 29.333 },
    forearmRight = { 222, 125, 23, 37, 11, 11, 11, 29.333 },
    handFist = { 328, 125, 25, 25, 12, 13 },
    handOpen = { 10, 190, 27, 28, 13, 15 },
    handGrip = { 116, 190, 25, 25, 12, 13 },
    thighLeft = { 222, 190, 31, 55, 15, 15, 15, 40.6125 },
    shinLeft = { 328, 190, 29, 34, 14, 6, 14, 27.7916 },
    thighRight = { 10, 273, 31, 52, 15, 15, 15, 38.0054 },
    shinRight = { 116, 273, 29, 34, 14, 6, 14, 24.845 },
    bootDown = { 222, 273, 35, 29, 17, 16 },
    bootSide = { 328, 273, 47, 23, 23, 12, angle = 100 },
    dead = { 10, 353, 94, 117, 47, 58.5 },
  },
}
