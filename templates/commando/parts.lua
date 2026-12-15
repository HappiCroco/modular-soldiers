-- Modular Soldiers parts sheet: kit commando, 17 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "commando",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 35, 30, 17, 15 },
    torso = { 116, 28, 51, 47, 25, 38, state = "idle", mirrored = false },
    torsoProne = { 222, 28, 51, 57, 25, 48, state = "proneAim", mirrored = false },
    upperArmLeft = { 328, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 434, 28, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 10, 113, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 116, 113, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 222, 113, 25, 25, 12, 13 },
    handOpen = { 328, 113, 27, 28, 13, 15 },
    handGrip = { 434, 113, 25, 25, 12, 13 },
    thighLeft = { 10, 179, 33, 50, 16, 16, 16, 36.5183 },
    shinLeft = { 116, 179, 29, 37, 14, 6, 14, 29.6922 },
    thighRight = { 222, 179, 33, 54, 16, 16, 16, 40.1299 },
    shinRight = { 328, 179, 29, 34, 14, 6, 14, 25.0397 },
    bootDown = { 10, 261, 35, 29, 17, 16 },
    bootSide = { 116, 261, 43, 24, 21, 10, angle = 70 },
    dead = { 222, 261, 94, 116, 47, 58 },
  },
}
