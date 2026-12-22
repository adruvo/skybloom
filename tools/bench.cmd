@echo off
rem Frame times of the finale in the design document. Optional: parts to leave out, see
rem tools\bench.gd, for example: tools\bench.cmd mirror, tools\bench.cmd midsummer-low 1280x800
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "SIZE=%~2"
if "%SIZE%"=="" set "SIZE=1920x1080"
set "WHAT=%~1"
if "%WHAT%"=="" set "WHAT=all"
"%GODOT_BIN%" --path . --resolution %SIZE% -- --bench=%WHAT%
exit /b %ERRORLEVEL%
