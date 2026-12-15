-- Modular Soldiers parts sheet: kit volks, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "volks",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 33, 37, 16, 18 },
    torso = { 116, 28, 53, 39, 26, 32, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 65, 62, 32, 55, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 69, 74, 34, 67, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 34, 12, 12, 12, 22.2368 },
    upperArmRight = { 10, 130, 25, 34, 12, 12, 12, 22.2368 },
    forearmLeft = { 116, 130, 23, 37, 11, 11, 11, 29.2306 },
    forearmRight = { 222, 130, 23, 37, 11, 11, 11, 29.2306 },
    handFist = { 328, 130, 25, 25, 12, 13 },
    handOpen = { 10, 195, 27, 28, 13, 15 },
    handGrip = { 116, 195, 25, 25, 12, 13 },
    thighLeft = { 222, 195, 35, 56, 17, 17, 17, 40.8537 },
    shinLeft = { 328, 195, 33, 33, 16, 6, 16, 24.9396 },
    thighRight = { 10, 279, 35, 55, 17, 17, 17, 40.0054 },
    shinRight = { 116, 279, 33, 35, 16, 6, 16, 27.8332 },
    bootDown = { 222, 279, 39, 28, 19, 15 },
    bootSide = { 328, 279, 41, 22, 20, 11, angle = 100 },
    dead = { 10, 362, 94, 118, 47, 59 },
  },
}
