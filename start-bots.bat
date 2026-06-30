@echo off
title Discord Bots - Sonneries v2
echo Lancement des 4 bots...

start "SonBot-1" cmd /k "cd /d %~dp0 && set BOT_ID=1 && node bot.js"
timeout /t 2 /nobreak >nul
start "SonBot-2" cmd /k "cd /d %~dp0 && set BOT_ID=2 && node bot.js"
timeout /t 2 /nobreak >nul
start "SonBot-3" cmd /k "cd /d %~dp0 && set BOT_ID=3 && node bot.js"
timeout /t 2 /nobreak >nul
start "SonBot-4" cmd /k "cd /d %~dp0 && set BOT_ID=4 && node bot.js"

echo Tous les bots sont lances !
