@echo off
REM LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 15/11/2026
REM Detiene el MySQL y el MongoDB portables del proyecto.

chcp 65001 > nul
cd /d "%~dp0"

if not exist portable\python\python.exe (
    echo No hay nada que detener, primero ejecuta ejecutar.bat
    pause
    exit /b 0
)

portable\python\python.exe portable.py detener
pause
