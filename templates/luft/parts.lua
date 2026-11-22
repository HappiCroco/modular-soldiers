-- Modular Soldiers parts sheet: kit luft, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "luft",
  pieces = {
    head = { 10, 24, 31, 32, 15, 16 },
    torso = { 116, 24, 51, 43, 25, 36 },
    torsoCrouch = { 222, 24, 51, 66, 25, 59 },
    torsoProne = { 328, 24, 71, 79, 35, 72 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 127, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 127, 23, 37, 11, 11, 11, 29.2306 },
    forearmRight = { 222, 127, 23, 37, 11, 11, 11, 29.2306 },
    handFist = { 328, 127, 21, 26, 10, 13 },
    handOpen = { 434, 127, 25, 25, 12, 14 },
    handGrip = { 10, 188, 29, 26, 14, 13 },
    thighLeft = { 116, 188, 35, 48, 17, 17, 17, 40.0136 },
    shinLeft = { 222, 188, 39, 41, 19, 7, 19, 30.3103 },
    thighRight = { 328, 188, 35, 48, 17, 17, 17, 40.0136 },
    shinRight = { 10, 260, 37, 41, 18, 7, 18, 30.3103 },
    dead = { 116, 260, 94, 116, 47, 58 },
  },
}
