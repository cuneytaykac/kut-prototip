@echo off
rem Sohbet panosunu acar. Kapatmak icin gorev cubugundaki "Sohbet panosu" penceresini kapat.
if "%1"=="calis" goto calis
start "Sohbet panosu" /min cmd /c ""%~f0" calis"
exit /b
:calis
title Sohbet panosu
node "%~dp0sunucu.mjs" --ac
:yine
if %errorlevel%==0 exit
rem Beklenmedik bir hatayla kapanirsa kendiliginden yeniden acilir.
timeout /t 3 /nobreak >nul
node "%~dp0sunucu.mjs"
goto yine
