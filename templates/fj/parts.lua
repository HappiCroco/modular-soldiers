-- Modular Soldiers parts sheet: kit fj, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "fj",
  pieces = {
    head = { 10, 24, 31, 32, 15, 16 },
    torso = { 116, 24, 67, 44, 33, 37 },
    torsoCrouch = { 222, 24, 63, 72, 31, 65 },
    torsoProne = { 328, 24, 71, 79, 35, 72 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 127, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 127, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 127, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 127, 21, 26, 10, 13 },
    handOpen = { 434, 127, 25, 25, 12, 14 },
    handGrip = { 10, 189, 29, 26, 14, 13 },
    thighLeft = { 116, 189, 35, 49, 17, 17, 17, 40.8518 },
    shinLeft = { 222, 189, 39, 40, 19, 7, 19, 29.2991 },
    thighRight = { 328, 189, 35, 49, 17, 17, 17, 40.8518 },
    shinRight = { 10, 262, 37, 40, 18, 7, 18, 29.2991 },
    dead = { 116, 262, 94, 116, 47, 58 },
  },
}
