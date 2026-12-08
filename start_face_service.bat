@echo off
REM ╔════════════════════════════════════════════════════════════╗
REM ║     QLBA Face Recognition Service Launcher                ║
REM ║     Start this before using face recognition features     ║
REM ╚════════════════════════════════════════════════════════════╝

chcp 65001 > nul
setlocal enabledelayedexpansion

title Face Recognition Service - QLBA
color 0A

echo.
echo ╔══════════════════════════════════════════════════════╗
echo ║                                                      ║
echo ║   QLBA Face Recognition Service                    ║
echo ║   Binding on 0.0.0.0:8001                          ║
echo ║                                                      ║
echo ╚══════════════════════════════════════════════════════╝
echo.

REM Change to scripts directory
cd /d "%~dp0scripts"

if !errorlevel! neq 0 (
    color 0C
    echo ❌ ERROR: Cannot change directory to scripts folder
    pause
    exit /b 1
)

set "PYTHON_EXE=%~dp0.venv\Scripts\python.exe"
if exist "%PYTHON_EXE%" (
    echo [✓] Using virtual environment Python
) else (
    set "PYTHON_EXE=py -3.10"
    echo [!] .venv not found, falling back to Python 3.10 launcher
)

%PYTHON_EXE% --version
if !errorlevel! neq 0 (
    color 0C
    echo.
    echo ❌ Python 3.10 not available.
    echo.
    echo Install Python 3.10, then create the venv again:
    echo   py -3.10 -m venv .venv
    echo.
    pause
    exit /b 1
)
echo.

REM Check if pip is available in the selected interpreter
%PYTHON_EXE% -m pip --version >nul 2>nul
if !errorlevel! neq 0 (
    color 0C
    echo ❌ pip not found in selected Python environment.
    pause
    exit /b 1
)

echo [✓] pip is available
echo.

REM Check if face_recognition is installed
echo [*] Checking dependencies...
%PYTHON_EXE% -m pip show face-recognition >nul 2>nul
if !errorlevel! neq 0 (
    color 0E
    echo.
    echo ⚠️  Missing dependencies! Installing from requirements.txt...
    echo.
    
    %PYTHON_EXE% -m pip install -r requirements.txt
    
    if !errorlevel! neq 0 (
        color 0C
        echo.
        echo ❌ Failed to install dependencies
        echo    Check your Python version and internet connection.
        echo.
        pause
        exit /b 1
    )
    
    color 0A
    echo.
    echo ✓ Dependencies installed successfully
    echo.
)

echo [✓] All dependencies are installed
echo.
echo ════════════════════════════════════════════════════════
echo.
echo Starting Face Service...
echo.
echo 📍 Bind Host: 0.0.0.0:8001
echo 📍 Health Check: http://127.0.0.1:8001/health
echo 📍 Embedding API: http://127.0.0.1:8001/embed
echo.
echo ⏹️  Press Ctrl+C to stop the service
echo.
echo ════════════════════════════════════════════════════════
echo.

REM Start the face service
%PYTHON_EXE% face_service.py

REM If we get here, the service exited
color 0C
echo.
echo ❌ Face service has stopped unexpectedly
echo.
pause
exit /b 1
