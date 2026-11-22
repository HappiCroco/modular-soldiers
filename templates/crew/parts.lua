-- Modular Soldiers parts sheet: kit crew, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "crew",
  pieces = {
    head = { 10, 24, 31, 32, 15, 15 },
    torso = { 116, 24, 51, 42, 25, 35 },
    torsoCrouch = { 222, 24, 59, 67, 29, 60 },
    torsoProne = { 328, 24, 59, 69, 29, 62 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 117, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 117, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 117, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 117, 21, 26, 10, 13 },
    handOpen = { 434, 117, 25, 25, 12, 14 },
    handGrip = { 10, 179, 29, 26, 14, 13 },
    thighLeft = { 116, 179, 31, 47, 15, 15, 15, 39.309 },
    shinLeft = { 222, 179, 39, 40, 19, 7, 19, 29.5683 },
    thighRight = { 328, 179, 31, 47, 15, 15, 15, 39.309 },
    shinRight = { 10, 250, 37, 40, 18, 7, 18, 29.5683 },
    dead = { 116, 250, 94, 116, 47, 58 },
  },
}
