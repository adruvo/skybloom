@echo off
rem Films takes of the real game for the store: tools\film.cmd [heart ada craft ...], no name = all.
rem The films (motion JPEG, 60 frames a second, 1920x1080) go to FILM_OUT, by default out\film.
rem FILM_WIDTH and FILM_HEIGHT change the size, for the plates of the capsules.
rem Stills and the list of cuts always go to out\film. See tools\film.gd.
setlocal
cd /d "%~dp0.."
call "%~dp0_godot.cmd" || exit /b 1
if "%FILM_OUT%"=="" set "FILM_OUT=%CD%\out\film"
if "%FILM_WIDTH%"=="" set "FILM_WIDTH=1920"
if "%FILM_HEIGHT%"=="" set "FILM_HEIGHT=1080"
if not exist "%FILM_OUT%" mkdir "%FILM_OUT%"
set "NAMES=%*"
if "%NAMES%"=="" set "NAMES=heart ada craft people store board show ice bay"
rem A window with a frame cannot be as large as the screen, and the picture would be smaller. This
rem file is only there while the films are made.
> override.cfg echo [display]
>> override.cfg echo window/size/borderless=true
>> override.cfg echo window/size/window_width_override=%FILM_WIDTH%
>> override.cfg echo window/size/window_height_override=%FILM_HEIGHT%
>> override.cfg echo [editor]
>> override.cfg echo movie_writer/video_quality=0.96
for %%N in (%NAMES%) do (
    echo filming %%N
    "%GODOT_BIN%" --path . --resolution 1920x1080 --position 4200,100 --fixed-fps 60 --write-movie "%FILM_OUT%\%%N.avi" -- --film=%%N || set "FAILED=1"
)
del override.cfg
if defined FAILED exit /b 1
exit /b 0
