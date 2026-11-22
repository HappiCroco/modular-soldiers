-- Modular Soldiers parts sheet: kit sarge, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "sarge",
  pieces = {
    head = { 10, 24, 33, 34, 16, 17 },
    torso = { 116, 24, 59, 40, 29, 32 },
    torsoCrouch = { 222, 24, 59, 40, 29, 32 },
    torsoProne = { 328, 24, 59, 63, 29, 55 },
    upperArmLeft = { 10, 111, 27, 35, 13, 13, 13, 23 },
    upperArmRight = { 116, 111, 27, 35, 13, 13, 13, 23 },
    forearmLeft = { 222, 111, 25, 40, 12, 12, 12, 31.2097 },
    forearmRight = { 328, 111, 25, 40, 12, 12, 12, 31.2097 },
    handFist = { 434, 111, 21, 26, 10, 13 },
    handOpen = { 10, 175, 25, 25, 12, 14 },
    handGrip = { 116, 175, 29, 26, 14, 13 },
    thighLeft = { 222, 175, 33, 46, 16, 16, 16, 38.3241 },
    shinLeft = { 328, 175, 41, 42, 20, 7, 20, 30.616 },
    thighRight = { 10, 245, 33, 46, 16, 16, 16, 38.3241 },
    shinRight = { 116, 245, 39, 42, 19, 7, 19, 30.616 },
    dead = { 222, 245, 94, 116, 47, 58 },
  },
}
