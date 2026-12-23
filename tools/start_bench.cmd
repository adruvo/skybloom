@echo off
rem How long the menu and "Continue" take: tools\start_bench.cmd [hasty]. See tools\start_bench.gd.
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "MODE=%~1"
if "%MODE%"=="" set "MODE=patient"
"%GODOT_BIN%" --path . --resolution 1920x1080 -- --start=%MODE%
exit /b %ERRORLEVEL%
