@echo off
REM ╔════════════════════════════════════════════════════════════╗
REM ║     QLBA Face Recognition - System Check & Setup          ║
REM ║     Run this to verify all prerequisites are ready        ║
REM ╚════════════════════════════════════════════════════════════╝

chcp 65001 > nul
setlocal enabledelayedexpansion

title QLBA Face Recognition - System Setup Check
color 0F

echo.
echo ╔════════════════════════════════════════════════════════╗
echo ║                                                        ║
echo ║   QLBA Face Recognition System - Setup Check         ║
echo ║                                                        ║
echo ╚════════════════════════════════════════════════════════╝
echo.

set "PASS=0"
set "FAIL=0"

REM ═══════════════════════════════════════════════════════════
echo [1/7] Checking Python Installation...
echo ───────────────────────────────────────────────────────

where python >nul 2>nul
if !errorlevel! equ 0 (
    for /f "tokens=*" %%i in ('python --version 2^>^&1') do set "PYVERSION=%%i"
    color 0A
    echo ✓ PASS: Python found (!PYVERSION!)
    set /a PASS+=1
    color 0F
) else (
    color 0C
    echo ✗ FAIL: Python not found in PATH
    echo   Action: Install from https://www.python.org/downloads/
    echo   Make sure to check "Add Python to PATH"
    set /a FAIL+=1
    color 0F
)
echo.

REM ═══════════════════════════════════════════════════════════
echo [2/7] Checking pip...
echo ───────────────────────────────────────────────────────

python -m pip --version >nul 2>nul
if !errorlevel! equ 0 (
    color 0A
    echo ✓ PASS: pip is available
    set /a PASS+=1
    color 0F
) else (
    color 0C
    echo ✗ FAIL: pip not found
    echo   Action: Reinstall Python with pip
    set /a FAIL+=1
    color 0F
)
echo.

REM ═══════════════════════════════════════════════════════════
echo [3/7] Checking face_recognition module...
echo ───────────────────────────────────────────────────────

python -c "import face_recognition" >nul 2>nul
if !errorlevel! equ 0 (
    color 0A
    echo ✓ PASS: face_recognition module found
    set /a PASS+=1
    color 0F
) else (
    color 0E
    echo ⚠ WARNING: face_recognition not installed
    echo   Action: Run: pip install -r scripts/requirements.txt
    set /a FAIL+=1
    color 0F
)
echo.

REM ═══════════════════════════════════════════════════════════
echo [4/7] Checking required files...
echo ───────────────────────────────────────────────────────

set "FILES_OK=1"

if not exist "scripts\face_service.py" (
    color 0C
    echo ✗ Missing: scripts\face_service.py
    set "FILES_OK=0"
    set /a FAIL+=1
    color 0F
)

if not exist "scripts\requirements.txt" (
    color 0C
    echo ✗ Missing: scripts\requirements.txt
    set "FILES_OK=0"
    set /a FAIL+=1
    color 0F
)

if not exist "api\register_face.php" (
    color 0C
    echo ✗ Missing: api\register_face.php
    set "FILES_OK=0"
    set /a FAIL+=1
    color 0F
)

if not exist "api\recognize_face.php" (
    color 0C
    echo ✗ Missing: api\recognize_face.php
    set "FILES_OK=0"
    set /a FAIL+=1
    color 0F
)

if not exist "employee_face_register.html" (
    color 0C
    echo ✗ Missing: employee_face_register.html
    set "FILES_OK=0"
    set /a FAIL+=1
    color 0F
)

if not exist "kitchen_face_checkin.html" (
    color 0C
    echo ✗ Missing: kitchen_face_checkin.html
    set "FILES_OK=0"
    set /a FAIL+=1
    color 0F
)

if !FILES_OK! equ 1 (
    color 0A
    echo ✓ PASS: All required files present
    set /a PASS+=1
    color 0F
)
echo.

REM ═══════════════════════════════════════════════════════════
echo [5/7] Checking folder structure...
echo ───────────────────────────────────────────────────────

if not exist "assets\uploads\faces" (
    color 0E
    echo ⚠ WARNING: assets\uploads\faces folder not found
    echo   Creating folder...
    mkdir "assets\uploads\faces" >nul 2>nul
    if !errorlevel! equ 0 (
        echo   ✓ Created successfully
    ) else (
        echo   ✗ Failed to create
        set /a FAIL+=1
        color 0F
        goto skip_folder_pass
    )
)
color 0A
echo ✓ PASS: Upload folder ready
set /a PASS+=1
color 0F
:skip_folder_pass
echo.

REM ═══════════════════════════════════════════════════════════
echo [6/7] Checking documentation...
echo ───────────────────────────────────────────────────────

set "DOCS_OK=1"

if not exist "QUICK_START_FACE_RECOGNITION.md" (
    color 0C
    echo ✗ Missing: QUICK_START_FACE_RECOGNITION.md
    set "DOCS_OK=0"
    set /a FAIL+=1
    color 0F
)

if not exist "FACE_RECOGNITION_SETUP.md" (
    color 0C
    echo ✗ Missing: FACE_RECOGNITION_SETUP.md
    set "DOCS_OK=0"
    set /a FAIL+=1
    color 0F
)

if !DOCS_OK! equ 1 (
    color 0A
    echo ✓ PASS: Documentation files present
    set /a PASS+=1
    color 0F
)
echo.

REM ═══════════════════════════════════════════════════════════
echo [7/7] Checking network ports...
echo ───────────────────────────────────────────────────────

netstat -ano | findstr :8001 >nul 2>nul
if !errorlevel! equ 0 (
    color 0E
    echo ⚠ WARNING: Port 8001 already in use
    echo   Action: Kill other process or use different port
    set /a FAIL+=1
    color 0F
) else (
    color 0A
    echo ✓ PASS: Port 8001 is available
    set /a PASS+=1
    color 0F
)
echo.

REM ═══════════════════════════════════════════════════════════
echo ╔════════════════════════════════════════════════════════╗
echo ║                    SUMMARY REPORT                     ║
echo ╚════════════════════════════════════════════════════════╝
echo.

echo Passed: !PASS!/7
echo Failed: !FAIL!/7
echo.

if !FAIL! equ 0 (
    color 0A
    echo ✓ ALL CHECKS PASSED!
    echo.
    echo Ready to use Face Recognition system.
    echo.
    echo Next step: Double-click start_face_service.bat
    echo.
    color 0F
) else (
    color 0E
    echo ⚠ SOME CHECKS FAILED
    echo.
    echo Please fix the issues above, then run this script again.
    echo.
    color 0F
)

echo.
echo ╔════════════════════════════════════════════════════════╗
echo ║                   QUICK START                         ║
echo ╚════════════════════════════════════════════════════════╝
echo.
echo 1. Read: QUICK_START_FACE_RECOGNITION.md
echo 2. Install dependencies: pip install -r scripts/requirements.txt
echo 3. Start service: start_face_service.bat
echo 4. Register face: http://localhost/QLBA/employee_face_register.html
echo 5. Check-in: http://localhost/QLBA/kitchen_face_checkin.html
echo.

pause
