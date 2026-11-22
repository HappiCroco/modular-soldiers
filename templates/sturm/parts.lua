-- Modular Soldiers parts sheet: kit sturm, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "sturm",
  pieces = {
    head = { 10, 24, 33, 34, 16, 17 },
    torso = { 116, 24, 67, 43, 33, 36 },
    torsoCrouch = { 222, 24, 63, 72, 31, 65 },
    torsoProne = { 328, 24, 69, 74, 34, 67 },
    upperArmLeft = { 434, 24, 25, 34, 12, 12, 12, 22.5087 },
    upperArmRight = { 10, 122, 25, 34, 12, 12, 12, 22.5087 },
    forearmLeft = { 116, 122, 23, 37, 11, 11, 11, 29.015 },
    forearmRight = { 222, 122, 23, 37, 11, 11, 11, 29.015 },
    handFist = { 328, 122, 21, 26, 10, 13 },
    handOpen = { 434, 122, 25, 25, 12, 14 },
    handGrip = { 10, 183, 29, 26, 14, 13 },
    thighLeft = { 116, 183, 35, 48, 17, 17, 17, 40.4296 },
    shinLeft = { 222, 183, 39, 41, 19, 7, 19, 29.6364 },
    thighRight = { 328, 183, 35, 48, 17, 17, 17, 40.4296 },
    shinRight = { 10, 255, 37, 41, 18, 7, 18, 29.6364 },
    dead = { 116, 255, 94, 118, 47, 59 },
  },
}
