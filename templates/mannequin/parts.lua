-- Modular Soldiers parts sheet: kit mannequin, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "mannequin",
  pieces = {
    head = { 10, 24, 31, 32, 15, 16 },
    torso = { 116, 24, 67, 43, 33, 36 },
    torsoCrouch = { 222, 24, 63, 72, 31, 65 },
    torsoProne = { 328, 24, 57, 55, 28, 48 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 120, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 120, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 120, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 120, 21, 26, 10, 13 },
    handOpen = { 434, 120, 25, 25, 12, 14 },
    handGrip = { 10, 182, 29, 26, 14, 13 },
    thighLeft = { 116, 182, 35, 49, 17, 17, 17, 41.309 },
    shinLeft = { 222, 182, 39, 40, 19, 7, 19, 29.5683 },
    thighRight = { 328, 182, 35, 49, 17, 17, 17, 41.309 },
    shinRight = { 10, 255, 37, 40, 18, 7, 18, 29.5683 },
    dead = { 116, 255, 94, 116, 47, 58 },
  },
}
