@echo off
echo ============================================
echo  QLBA - Setup moi truong Python (Windows)
echo ============================================

cd /d "%~dp0"

REM Tao thu muc upload neu chua co
if not exist "assets\uploads\faces" (
    mkdir "assets\uploads\faces"
    echo [OK] Da tao thu muc assets\uploads\faces
) else (
    echo [OK] Thu muc assets\uploads\faces da ton tai
)

REM Kiem tra Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [LOI] Khong tim thay Python. Hay cai Python 3.9+ tu python.org
    pause
    exit /b 1
)

REM Tao .venv neu chua co
if not exist ".venv" (
    echo [..] Dang tao virtual environment .venv ...
    python -m venv .venv
    if errorlevel 1 (
        echo [LOI] Khong tao duoc .venv
        pause
        exit /b 1
    )
    echo [OK] Da tao .venv
) else (
    echo [OK] .venv da ton tai
)

REM Cai dat thu vien Python
echo [..] Dang cai dat thu vien Python (co the mat vai phut)...
.venv\Scripts\pip install -r scripts\requirements.txt --quiet
if errorlevel 1 (
    echo [LOI] Cai thu vien that bai. Kiem tra ket noi mang.
    pause
    exit /b 1
)

echo [OK] Da cai dat xong tat ca thu vien

echo.
echo ============================================
echo  Hoan tat! Gio co the chay XAMPP va dung app.
echo ============================================
pause
