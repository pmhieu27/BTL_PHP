#!/bin/bash
# Face Recognition Service Launcher (Linux/macOS)

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/scripts" && pwd )"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║                                                      ║"
echo "║   QLBA Face Recognition Service                    ║"
echo "║   Binding on 0.0.0.0:8001                          ║"
echo "║                                                      ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""

# Check Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 not found"
    echo "Install: sudo apt-get install python3 python3-pip"
    exit 1
fi

echo "[✓] Python 3 found"
python3 --version
echo ""

# Check pip
if ! python3 -m pip --version &> /dev/null; then
    echo "❌ pip not found"
    exit 1
fi

echo "[✓] pip is available"
echo ""

# Install dependencies if needed
echo "[*] Checking dependencies..."
if ! python3 -c "import face_recognition" 2>/dev/null; then
    echo "⚠️  Installing dependencies..."
    python3 -m pip install -r "$SCRIPT_DIR/requirements.txt"
fi

echo "[✓] All dependencies are installed"
echo ""
echo "════════════════════════════════════════════════════════"
echo ""
echo "Starting Face Service..."
echo ""
echo "📍 Bind Host: 0.0.0.0:8001"
echo "📍 Health Check: http://127.0.0.1:8001/health"
echo "📍 Embedding API: http://127.0.0.1:8001/embed"
echo ""
echo "⏹️  Press Ctrl+C to stop the service"
echo ""
echo "════════════════════════════════════════════════════════"
echo ""

cd "$SCRIPT_DIR"
python3 face_service.py
