-- Modular Soldiers parts sheet: kit french, 18 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "french",
  separateBoots = true,
  pieces = {
    head = { 10, 28, 31, 32, 15, 16 },
    torso = { 116, 28, 51, 44, 25, 37, state = "idle", mirrored = false },
    torsoCrouch = { 222, 28, 51, 65, 25, 58, state = "pinCover", mirrored = false },
    torsoProne = { 328, 28, 59, 69, 29, 62, state = "proneAim", mirrored = false },
    upperArmLeft = { 434, 28, 25, 34, 12, 12, 12, 22.6192 },
    upperArmRight = { 10, 125, 25, 34, 12, 12, 12, 22.6192 },
    forearmLeft = { 116, 125, 23, 36, 11, 11, 11, 28.3539 },
    forearmRight = { 222, 125, 23, 36, 11, 11, 11, 28.3539 },
    handFist = { 328, 125, 25, 25, 12, 13 },
    handOpen = { 10, 189, 27, 28, 13, 15 },
    handGrip = { 116, 189, 25, 25, 12, 13 },
    thighLeft = { 222, 189, 31, 53, 15, 15, 15, 39.1299 },
    shinLeft = { 328, 189, 29, 35, 14, 6, 14, 26.0267 },
    thighRight = { 10, 270, 31, 49, 15, 15, 15, 35.5183 },
    shinRight = { 116, 270, 29, 31, 14, 6, 14, 24.3413 },
    bootDown = { 222, 270, 35, 29, 17, 16 },
    bootSide = { 328, 270, 39, 25, 19, 11, angle = 65 },
    dead = { 10, 347, 94, 117, 47, 58.5 },
  },
}
