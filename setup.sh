#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

echo "============================================"
echo " QLBA - Setup môi trường Python (macOS/Linux)"
echo "============================================"

# Tạo thư mục upload
mkdir -p assets/uploads/faces
echo "[OK] assets/uploads/faces tồn tại"

# Kiểm tra Python
if ! command -v python3 &>/dev/null; then
    echo "[LỖI] Không tìm thấy python3. Hãy cài Python 3.9+."
    exit 1
fi

# Tạo .venv
if [ ! -d ".venv" ]; then
    echo "[..] Đang tạo virtual environment .venv..."
    python3 -m venv .venv
    echo "[OK] Đã tạo .venv"
else
    echo "[OK] .venv đã tồn tại"
fi

# Cài thư viện
echo "[..] Đang cài đặt thư viện Python..."
.venv/bin/pip install -r scripts/requirements.txt --quiet

echo ""
echo "============================================"
echo " Hoàn tất! Khởi động XAMPP/Apache và dùng app."
echo "============================================"
