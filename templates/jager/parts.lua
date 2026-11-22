-- Modular Soldiers parts sheet: kit jager, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "jager",
  pieces = {
    head = { 10, 24, 29, 33, 14, 15 },
    torso = { 116, 24, 67, 44, 33, 36 },
    torsoCrouch = { 222, 24, 55, 69, 27, 62 },
    torsoProne = { 328, 24, 65, 68, 32, 61 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 117, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 117, 23, 37, 11, 11, 11, 29.2306 },
    forearmRight = { 222, 117, 23, 37, 11, 11, 11, 29.2306 },
    handFist = { 328, 117, 21, 26, 10, 13 },
    handOpen = { 434, 117, 25, 25, 12, 14 },
    handGrip = { 10, 178, 29, 26, 14, 13 },
    thighLeft = { 116, 178, 33, 47, 16, 16, 16, 39.0136 },
    shinLeft = { 222, 178, 35, 41, 17, 7, 17, 30.3103 },
    thighRight = { 328, 178, 33, 47, 16, 16, 16, 39.0136 },
    shinRight = { 10, 249, 33, 41, 16, 7, 16, 30.3103 },
    dead = { 116, 249, 94, 120, 47, 60 },
  },
}
