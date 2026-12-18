@echo off
rem Opens the modular soldier viewer / pose editor (tools/soldierViewer). Needs LOVE 11 (love2d.org).
rem Any extra words are passed on, e.g.:  "Soldier Viewer.bat" --kit ss
rem Set LOVE_EXE to your love.exe if LOVE is not installed in its default folder or on PATH.
set "LOVE=%LOVE_EXE%"
if "%LOVE%"=="" if exist "D:\Programming\LOVE\love.exe" set "LOVE=D:\Programming\LOVE\love.exe"
if "%LOVE%"=="" if exist "%ProgramFiles%\LOVE\love.exe" set "LOVE=%ProgramFiles%\LOVE\love.exe"
if "%LOVE%"=="" set "LOVE=love"
start "" "%LOVE%" "%~dp0tools\soldierViewer" %*
