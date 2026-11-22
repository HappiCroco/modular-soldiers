@echo off
rem Opens the modular soldier viewer / pose editor (tools/soldierViewer).
rem Any extra words are passed on, e.g.:  "Soldier Viewer.bat" --kit ss
start "" "D:\Programming\LOVE\love.exe" "%~dp0tools\soldierViewer" %*
