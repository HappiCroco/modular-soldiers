-- Modular Soldiers parts sheet: kit feld, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "feld",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 29, 30, 14, 15 },
    torso = { 116, 28, 63, 41, 31, 34, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 63, 65, 31, 58, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 71, 80, 35, 73, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 136, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 136, 23, 37, 11, 11, 11, 29.2254 },
    forearmRight = { 222, 136, 23, 37, 11, 11, 11, 29.2254 },
    handFist = { 328, 136, 25, 25, 12, 13 },
    handOpen = { 10, 201, 27, 28, 13, 15 },
    handGrip = { 116, 201, 25, 25, 12, 13 },
    thighLeft = { 222, 201, 35, 57, 17, 17, 17, 41.6982 },
    shinLeft = { 328, 201, 33, 23, 16, 6, 16, 23.5994 },
    thighRight = { 10, 286, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 286, 33, 25, 16, 6, 16, 28.4987 },
    bootDown = { 222, 286, 39, 37, 19, 24 },
    bootSide = { 328, 286, 49, 30, 24, 19, angle = 100 },
    dead = { 10, 369, 94, 116, 47, 58 },
  },
}
