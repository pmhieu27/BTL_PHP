#!/usr/bin/env powershell
# QLBA Face Recognition - Quick Setup & Start

$QLBA_ROOT = "C:\xampp\htdocs\QLBA"
$VENV_PYTHON = "$QLBA_ROOT\.venv\Scripts\python.exe"
$REQUIREMENTS = "$QLBA_ROOT\scripts\requirements.txt"

Write-Host ""
Write-Host "QLBA Face Recognition - Setup & Start Service"
Write-Host ""

if (-not (Test-Path $VENV_PYTHON)) {
    Write-Host "[!] Creating venv with Python 3.10..."
    py -3.10 -m venv "$QLBA_ROOT\.venv"
}

Write-Host "[*] Python version:"
& $VENV_PYTHON --version
Write-Host ""

Write-Host "[*] Installing dependencies..."
& $VENV_PYTHON -m pip install --upgrade pip -q
& $VENV_PYTHON -m pip install -r "$REQUIREMENTS"

Write-Host "[*] Verifying imports..."
& $VENV_PYTHON -c "import cv2, face_recognition, fastapi; print('OK')"
Write-Host ""

Write-Host "=========================================="
Write-Host "[*] Starting Face Service..."
Write-Host ""
Write-Host "Bind Host: 0.0.0.0:8001"
Write-Host "Health: http://127.0.0.1:8001/health"
Write-Host "Press Ctrl+C to stop"
Write-Host ""
Write-Host "=========================================="
Write-Host ""

Set-Location "$QLBA_ROOT\scripts"
& $VENV_PYTHON face_service.py

