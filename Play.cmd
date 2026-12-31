@echo off
cd /d "%~dp0"
set "engine=%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe"
if not exist "%engine%" set "engine=godot"
start "" "%engine%" --path .
