-- Modular Soldiers parts sheet: kit french, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "french",
  pieces = {
    head = { 10, 24, 31, 32, 15, 16 },
    torso = { 116, 24, 51, 44, 25, 37 },
    torsoCrouch = { 222, 24, 51, 65, 25, 58 },
    torsoProne = { 328, 24, 59, 69, 29, 62 },
    upperArmLeft = { 434, 24, 25, 34, 12, 12, 12, 22.6192 },
    upperArmRight = { 10, 117, 25, 34, 12, 12, 12, 22.6192 },
    forearmLeft = { 116, 117, 23, 36, 11, 11, 11, 28.3539 },
    forearmRight = { 222, 117, 23, 36, 11, 11, 11, 28.3539 },
    handFist = { 328, 117, 21, 26, 10, 13 },
    handOpen = { 434, 117, 25, 25, 12, 14 },
    handGrip = { 10, 177, 29, 26, 14, 13 },
    thighLeft = { 116, 177, 31, 45, 15, 15, 15, 37.3241 },
    shinLeft = { 222, 177, 35, 37, 17, 7, 17, 26.4642 },
    thighRight = { 328, 177, 31, 45, 15, 15, 15, 37.3241 },
    shinRight = { 10, 246, 33, 37, 16, 7, 16, 26.4642 },
    dead = { 116, 246, 94, 117, 47, 58.5 },
  },
}
