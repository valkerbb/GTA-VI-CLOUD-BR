@echo off
title GTA VI CLOUD BR - INICIAR HOST
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File ""%~dp0iniciar-host.ps1""'"
