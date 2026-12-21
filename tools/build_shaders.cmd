@echo off
rem Regenerates src\fireworks\shaders\ballistics.gdshaderinc. Commit the result.
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
"%GODOT_BIN%" --headless --path . -s res://tools/build_shaders.gd
exit /b %ERRORLEVEL%
