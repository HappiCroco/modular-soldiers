-- Modular Soldiers parts sheet: kit sarge, 17 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "sarge",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 33, 34, 16, 17 },
    torso = { 116, 28, 59, 40, 29, 32, state = "idle", mirrored = false },
    torsoProne = { 222, 28, 59, 63, 29, 55, state = "proneAim", mirrored = false },
    upperArmLeft = { 328, 28, 27, 35, 13, 13, 13, 23 },
    upperArmRight = { 10, 119, 27, 35, 13, 13, 13, 23 },
    forearmLeft = { 116, 119, 25, 40, 12, 12, 12, 31.2097 },
    forearmRight = { 222, 119, 25, 40, 12, 12, 12, 31.2097 },
    handFist = { 328, 119, 25, 25, 12, 13 },
    handOpen = { 10, 187, 27, 28, 13, 15 },
    handGrip = { 116, 187, 25, 25, 12, 13 },
    thighLeft = { 222, 187, 33, 51, 16, 16, 16, 36.5183 },
    shinLeft = { 328, 187, 31, 26, 15, 6, 15, 29.6922 },
    thighRight = { 10, 266, 33, 55, 16, 16, 16, 40.1299 },
    shinRight = { 116, 266, 31, 24, 15, 6, 15, 25.0397 },
    bootDown = { 222, 266, 41, 36, 20, 22 },
    bootSide = { 328, 266, 37, 40, 18, 24, angle = 58 },
    dead = { 10, 349, 94, 116, 47, 58 },
  },
}
