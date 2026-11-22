-- =========================================================
-- EXAMPLE: A RESKIN
-- Gives the game's US riflemen (sprite tag "allied") painted body parts from
-- parts/parts.png; Modular Soldiers puts them together in every pose. Here
-- the sheet is simply the allied template, so they look like Modular
-- Soldiers' own drawing of them; paint over it to make your own.
-- Guide: docs/painting-units.md in Modular Soldiers.
-- =========================================================
if modularSoldiers and modularSoldiers.reskin then
    modularSoldiers.reskin("allied", "exampleReskin", "parts") -- game tag, this mod's id, folder
end
