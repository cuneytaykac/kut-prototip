@echo off
rem Oyunu editorun disinda, kendi penceresinde calistirir (pencere boyutu / tam ekran ayarlarini denemek icin).
rem Godot baska bir yerdeyse GODOT satirini duzelt.
set GODOT=C:\Godot\Godot_v4.8-stable_win64.exe
start "" "%GODOT%" --path "%~dp0.."
