@echo off
setlocal enabledelayedexpansion

cd /d C:\xampp\htdocs\QLBA

echo.
echo QLBA Face Recognition - Install & Start
echo.

set PYTHON=C:\xampp\htdocs\QLBA\.venv\Scripts\python.exe
set SCRIPTS_DIR=C:\xampp\htdocs\QLBA\scripts
set REQUIREMENTS=C:\xampp\htdocs\QLBA\scripts\requirements.txt

echo [*] Python version:
"%PYTHON%" --version
echo.

echo [*] Installing dependencies...
"%PYTHON%" -m pip install -r "%REQUIREMENTS%"

echo.
echo [*] Verifying imports...
"%PYTHON%" -c "import cv2, face_recognition, fastapi; print('OK')"

if !errorlevel! equ 0 (
    echo.
    echo [SUCCESS] All dependencies installed
    echo.
    echo [*] Starting Face Service...
    echo Bind Host: 0.0.0.0:8001
    echo Press Ctrl+C to stop
    echo.
    
    cd /d "%SCRIPTS_DIR%"
    "%PYTHON%" face_service.py
) else (
    echo.
    echo [ERROR] Import verification failed
    pause
)
