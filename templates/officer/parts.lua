-- Modular Soldiers parts sheet: kit officer, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "officer",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 35, 15, 16 },
    torso = { 116, 28, 67, 43, 33, 36, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 63, 72, 31, 65, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 73, 81, 36, 74, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 137, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 137, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 137, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 137, 25, 25, 12, 13 },
    handOpen = { 10, 203, 27, 28, 13, 15 },
    handGrip = { 116, 203, 25, 25, 12, 13 },
    thighLeft = { 222, 203, 35, 58, 17, 17, 17, 42.6125 },
    shinLeft = { 328, 203, 33, 24, 16, 6, 16, 27.7916 },
    thighRight = { 10, 289, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 289, 33, 23, 16, 6, 16, 24.845 },
    bootDown = { 222, 289, 39, 34, 19, 21 },
    bootSide = { 328, 289, 49, 33, 24, 22, angle = 100 },
    dead = { 10, 372, 94, 123, 47, 61.5 },
  },
}
