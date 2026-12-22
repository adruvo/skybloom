@echo off
rem Builds the models in assets\models from the scripts in art\blender.
rem Usage: tools\build_models.cmd [town^|workshop^|store^|people ...]
setlocal
cd /d "%~dp0.."
if "%BLENDER_BIN%"=="" set "BLENDER_BIN=blender"
set "NAMES=%*"
if "%NAMES%"=="" set "NAMES=town workshop store people"
for %%N in (%NAMES%) do (
    "%BLENDER_BIN%" -b --factory-startup -P "art\blender\%%N.py" -- "assets\models" || exit /b 1
)
