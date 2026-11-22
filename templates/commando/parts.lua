-- Modular Soldiers parts sheet: kit commando, 16 pieces.
-- Each piece: { x, y, width, height, pivot x, pivot y [, far joint x, far joint y] }:
-- its box on parts.png and, inside the box, the joint it hangs from (and for limbs
-- the joint it reaches to). Made by the soldier viewer (--template). Keep it next
-- to your painted parts.png; don't move the boxes.
return {
  kit = "commando",
  pieces = {
    head = { 10, 24, 35, 30, 17, 15 },
    torso = { 116, 24, 51, 47, 25, 38 },
    torsoCrouch = { 222, 24, 51, 47, 25, 38 },
    torsoProne = { 328, 24, 51, 57, 25, 48 },
    upperArmLeft = { 434, 24, 25, 33, 12, 12, 12, 22 },
    upperArmRight = { 10, 105, 25, 33, 12, 12, 12, 22 },
    forearmLeft = { 116, 105, 23, 38, 11, 11, 11, 30.2097 },
    forearmRight = { 222, 105, 23, 38, 11, 11, 11, 30.2097 },
    handFist = { 328, 105, 21, 26, 10, 13 },
    handOpen = { 434, 105, 25, 25, 12, 14 },
    handGrip = { 10, 167, 29, 26, 14, 13 },
    thighLeft = { 116, 167, 33, 46, 16, 16, 16, 38.3241 },
    shinLeft = { 222, 167, 35, 42, 17, 7, 17, 30.616 },
    thighRight = { 328, 167, 33, 46, 16, 16, 16, 38.3241 },
    shinRight = { 10, 237, 33, 42, 16, 7, 16, 30.616 },
    dead = { 116, 237, 94, 116, 47, 58 },
  },
}
