@echo off
REM LOERA ORNELAS ROSA ANGELA - GRUPO 952 - 15/11/2026
REM Arranque del proyecto: prepara Python, MySQL y MongoDB portables, carga la base de datos
REM tijuana_rentals y abre la app del migrador de MySQL a MongoDB.
REM La primera vez descarga lo necesario dentro de la carpeta portable\ (no se instala nada en Windows).

chcp 65001 > nul
cd /d "%~dp0"

set PYTHON=portable\python\python.exe
set PYTHON_URL=https://github.com/astral-sh/python-build-standalone/releases/download/20261110/cpython-3.13.18%%2B20261110-x86_64-pc-windows-msvc-install_only.tar.gz

if not exist portable\descargas mkdir portable\descargas

if not exist %PYTHON% (
    echo ===== Descargando Python portable =====
    if not exist portable\descargas\python.tar.gz curl -L --fail -o portable\descargas\python.tar.gz "%PYTHON_URL%"
    tar -xf portable\descargas\python.tar.gz -C portable
)

if not exist %PYTHON% (
    echo No se pudo preparar Python. Revisa tu conexion a internet.
    pause
    exit /b 1
)

if not exist portable\librerias.ok (
    echo ===== Instalando librerias =====
    %PYTHON% -m pip install --disable-pip-version-check --no-warn-script-location -r requirements.txt
    if errorlevel 1 (
        echo No se pudieron instalar las librerias.
        pause
        exit /b 1
    )
    echo ok> portable\librerias.ok
)

echo ===== Preparando MySQL y MongoDB =====
%PYTHON% portable.py iniciar
if errorlevel 1 (
    pause
    exit /b 1
)

echo ===== Abriendo el migrador en http://localhost:5050 =====
echo Para cerrar: Ctrl + C en esta ventana y despues detener.bat
start "" cmd /c "timeout /t 4 > nul & start http://localhost:5050"
%PYTHON% migrador\app.py
