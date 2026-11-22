-- Modular Soldiers parts sheet: kit stoss, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "stoss",
  pieces = {
    head = { 10, 24, 33, 37, 16, 17 },
    torso = { 116, 24, 51, 45, 25, 38 },
    torsoCrouch = { 222, 24, 51, 64, 25, 57 },
    torsoProne = { 328, 24, 57, 56, 28, 49 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 112, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 112, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 112, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 112, 21, 26, 10, 13 },
    handOpen = { 434, 112, 25, 25, 12, 14 },
    handGrip = { 10, 174, 29, 26, 14, 13 },
    thighLeft = { 116, 174, 35, 50, 17, 17, 17, 41.7567 },
    shinLeft = { 222, 174, 39, 40, 19, 7, 19, 29.5327 },
    thighRight = { 328, 174, 35, 50, 17, 17, 17, 41.7567 },
    shinRight = { 10, 248, 37, 40, 18, 7, 18, 29.5327 },
    dead = { 116, 248, 94, 116, 47, 58 },
  },
}
