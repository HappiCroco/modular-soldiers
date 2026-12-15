-- Modular Soldiers parts sheet: kit sturm, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "sturm",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 33, 34, 16, 17 },
    torso = { 116, 28, 67, 43, 33, 36, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 63, 72, 31, 65, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 69, 74, 34, 67, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 34, 12, 12, 12, 22.5087 },
    upperArmRight = { 10, 130, 25, 34, 12, 12, 12, 22.5087 },
    forearmLeft = { 116, 130, 23, 37, 11, 11, 11, 29.015 },
    forearmRight = { 222, 130, 23, 37, 11, 11, 11, 29.015 },
    handFist = { 328, 130, 25, 25, 12, 13 },
    handOpen = { 10, 195, 27, 28, 13, 15 },
    handGrip = { 116, 195, 25, 25, 12, 13 },
    thighLeft = { 222, 195, 35, 56, 17, 17, 17, 40.8537 },
    shinLeft = { 328, 195, 31, 18, 15, 6, 15, 24.9396 },
    thighRight = { 10, 279, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 279, 31, 19, 15, 6, 15, 27.8332 },
    bootDown = { 222, 279, 39, 36, 19, 23 },
    bootSide = { 328, 279, 49, 31, 24, 20, angle = 100 },
    dead = { 10, 362, 94, 118, 47, 59 },
  },
}
