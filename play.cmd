@echo off
rem Opens the game directly (without the editor).
cd /d "%~dp0"
start "" "tools\godot\Godot_v4.7.2-stable_win64.exe" --path .
