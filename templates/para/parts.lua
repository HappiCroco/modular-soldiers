-- Modular Soldiers parts sheet: kit para, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "para",
  pieces = {
    head = { 10, 24, 31, 32, 15, 16 },
    torso = { 116, 24, 51, 45, 25, 38 },
    torsoCrouch = { 222, 24, 51, 63, 25, 56 },
    torsoProne = { 328, 24, 59, 69, 29, 62 },
    upperArmLeft = { 434, 24, 25, 34, 12, 12, 12, 22.5979 },
    upperArmRight = { 10, 117, 25, 34, 12, 12, 12, 22.5979 },
    forearmLeft = { 116, 117, 23, 37, 11, 11, 11, 29.333 },
    forearmRight = { 222, 117, 23, 37, 11, 11, 11, 29.333 },
    handFist = { 328, 117, 21, 26, 10, 13 },
    handOpen = { 434, 117, 25, 25, 12, 14 },
    handGrip = { 10, 178, 29, 26, 14, 13 },
    thighLeft = { 116, 178, 31, 47, 15, 15, 15, 39.309 },
    shinLeft = { 222, 178, 35, 40, 17, 7, 17, 29.5683 },
    thighRight = { 328, 178, 31, 47, 15, 15, 15, 39.309 },
    shinRight = { 10, 249, 33, 40, 16, 7, 16, 29.5683 },
    dead = { 116, 249, 94, 117, 47, 58.5 },
  },
}
