-- Modular Soldiers parts sheet: kit feld, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "feld",
  pieces = {
    head = { 10, 24, 29, 30, 14, 15 },
    torso = { 116, 24, 63, 41, 31, 34 },
    torsoCrouch = { 222, 24, 63, 65, 31, 58 },
    torsoProne = { 328, 24, 71, 80, 35, 73 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 128, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 128, 23, 37, 11, 11, 11, 29.2254 },
    forearmRight = { 222, 128, 23, 37, 11, 11, 11, 29.2254 },
    handFist = { 328, 128, 21, 26, 10, 13 },
    handOpen = { 434, 128, 25, 25, 12, 14 },
    handGrip = { 10, 189, 29, 26, 14, 13 },
    thighLeft = { 116, 189, 35, 49, 17, 17, 17, 40.8518 },
    shinLeft = { 222, 189, 39, 40, 19, 7, 19, 29.2991 },
    thighRight = { 328, 189, 35, 49, 17, 17, 17, 40.8518 },
    shinRight = { 10, 262, 37, 40, 18, 7, 18, 29.2991 },
    dead = { 116, 262, 94, 116, 47, 58 },
  },
}
