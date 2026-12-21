@echo off
rem Counts flashes of the finale by WCAG 2.3.1: tools\flash_check.cmd calm (or normal).
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
set "MODE=%~1"
if "%MODE%"=="" set "MODE=calm"
"%GODOT_BIN%" --path . --resolution 960x540 -- --flashes=%MODE%
exit /b %ERRORLEVEL%
