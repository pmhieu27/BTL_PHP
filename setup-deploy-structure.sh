#!/bin/bash
# QLBA - Deploy Script to Separate Frontend/Backend
# For Linux/Mac users
# Usage: bash setup-deploy-structure.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
QLBA_PATH="$SCRIPT_DIR"

echo "🚀 Creating folder structure..."

# Create folders
mkdir -p "$QLBA_PATH/backend"
mkdir -p "$QLBA_PATH/frontend"

echo "✓ Created backend/ and frontend/ folders"

# ============================================
# Copy Backend Files
# ============================================
echo ""
echo "📦 Copying backend files..."

for folder in api database logs scripts uploads; do
    if [ -d "$QLBA_PATH/$folder" ]; then
        cp -r "$QLBA_PATH/$folder" "$QLBA_PATH/backend/"
        echo "✓ Copied $folder"
    fi
done

# Copy backend files
for file in .env .env.example DEPLOYMENT.md EMAIL_SETUP_GUIDE.md; do
    if [ -f "$QLBA_PATH/$file" ]; then
        cp "$QLBA_PATH/$file" "$QLBA_PATH/backend/"
        echo "✓ Copied $file"
    fi
done

# ============================================
# Copy Frontend Files
# ============================================
echo ""
echo "🎨 Copying frontend files..."

for folder in assets auth employee; do
    if [ -d "$QLBA_PATH/$folder" ]; then
        cp -r "$QLBA_PATH/$folder" "$QLBA_PATH/frontend/"
        echo "✓ Copied $folder"
    fi
done

# Copy frontend HTML files
html_files=(
    "index.html"
    "admin_dashboard.html"
    "admin_report.html"
    "admin_reports.html"
    "employee_dashboard.html"
    "employee_face_register.html"
    "face_management.html"
    "kitchen_face_checkin.html"
    "kitchen_reports.html"
    "kitchen_staff_dashboard.html"
    "notice_detail.html"
    "signup.html"
)

for file in "${html_files[@]}"; do
    if [ -f "$QLBA_PATH/$file" ]; then
        cp "$QLBA_PATH/$file" "$QLBA_PATH/frontend/"
        echo "✓ Copied $file"
    fi
done

# Copy JS files
for file in footer.js navbar.js; do
    if [ -f "$QLBA_PATH/$file" ]; then
        cp "$QLBA_PATH/$file" "$QLBA_PATH/frontend/"
        echo "✓ Copied $file"
    fi
done

# Copy README
if [ -f "$QLBA_PATH/README.md" ]; then
    cp "$QLBA_PATH/README.md" "$QLBA_PATH/frontend/"
    echo "✓ Copied README.md"
fi

# ============================================
# Create Configuration Files
# ============================================
echo ""
echo "⚙️  Creating configuration files..."

# Create backend/.env.production
cat > "$QLBA_PATH/backend/.env.production" << 'EOF'
# Production Environment - Google Cloud
DB_HOST=/cloudsql/your-project:us-central1:meal-db-instance
DB_NAME=meal_db
DB_USER=root
DB_PASS=your-secure-password
API_BASE_URL=https://api.yourdomain.com
APP_ENV=production
APP_DEBUG=false
UPLOAD_MAX_SIZE=10000000
SESSION_TIMEOUT=3600
EOF
echo "✓ Created .env.production"

# Create frontend/.env.production
cat > "$QLBA_PATH/frontend/.env.production" << 'EOF'
# Production Environment - Vercel
NEXT_PUBLIC_APP_ENV=production
NEXT_PUBLIC_API_BASE_URL=https://api.yourdomain.com
NEXT_PUBLIC_APP_NAME=Hệ Thống Quản Lý Bếp Ăn CPC1
EOF
echo "✓ Created frontend/.env.production"

# Create vercel.json
cat > "$QLBA_PATH/frontend/vercel.json" << 'EOF'
{
  "buildCommand": "true",
  "outputDirectory": ".",
  "headers": [
    {
      "source": "/(.*)",
      "headers": [
        {
          "key": "Cache-Control",
          "value": "public, max-age=3600"
        }
      ]
    }
  ]
}
EOF
echo "✓ Created vercel.json"

# Create backend/Dockerfile
cat > "$QLBA_PATH/backend/Dockerfile" << 'EOF'
FROM php:8.1-apache

RUN apt-get update && apt-get install -y \
    libpq-dev \
    && docker-php-ext-install pdo_mysql pdo_pgsql

RUN a2enmod rewrite

COPY . /var/www/html
WORKDIR /var/www/html

RUN sed -i 's/Listen 80/Listen 8080/' /etc/apache2/ports.conf && \
    echo '<VirtualHost *:8080>' > /etc/apache2/sites-available/000-default.conf && \
    echo '  DocumentRoot /var/www/html/public' >> /etc/apache2/sites-available/000-default.conf && \
    echo '  <Directory /var/www/html/public>' >> /etc/apache2/sites-available/000-default.conf && \
    echo '    AllowOverride All' >> /etc/apache2/sites-available/000-default.conf && \
    echo '    Require all granted' >> /etc/apache2/sites-available/000-default.conf && \
    echo '  </Directory>' >> /etc/apache2/sites-available/000-default.conf && \
    echo '</VirtualHost>'

EXPOSE 8080
CMD ["apache2-foreground"]
EOF
echo "✓ Created Dockerfile"

# Create backend/app.yaml
cat > "$QLBA_PATH/backend/app.yaml" << 'EOF'
runtime: custom
env: flex

env_variables:
  DB_HOST: "your-cloudsql-instance-ip"
  DB_NAME: "meal_db"
  DB_USER: "root"
  DB_PASS: "your-secure-password"
  API_BASE_URL: "https://api.yourdomain.com"
  APP_ENV: "production"
  APP_DEBUG: "false"

handlers:
- url: /.*
  script: auto
EOF
echo "✓ Created app.yaml"

# Create public folder
mkdir -p "$QLBA_PATH/backend/public"
echo "✓ Created backend/public/"

# Copy index.php
if [ -f "$QLBA_PATH/api-entry-point-index.php" ]; then
    cp "$QLBA_PATH/api-entry-point-index.php" "$QLBA_PATH/backend/public/index.php"
    echo "✓ Created backend/public/index.php"
else
    echo "⚠  api-entry-point-index.php not found. Please copy manually."
fi

# Create .gitignore files
cat > "$QLBA_PATH/backend/.gitignore" << 'EOF'
.env
.env.*.local
*.env.production
.DS_Store
*.log
uploads/
logs/
EOF
echo "✓ Created backend/.gitignore"

cat > "$QLBA_PATH/frontend/.gitignore" << 'EOF'
.env.local
.env.production.local
.DS_Store
node_modules/
dist/
build/
*.log
EOF
echo "✓ Created frontend/.gitignore"

# ============================================
# Summary
# ============================================
echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║       Frontend/Backend Structure Created!          ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""
echo "📁 Folder structure:"
echo "  $QLBA_PATH/backend/"
echo "  $QLBA_PATH/frontend/"
echo ""
echo "📋 Next steps:"
echo "1. Update .env.production files with your actual values"
echo "2. Read VERCEL_GCP_DEPLOYMENT.md for detailed instructions"
echo "3. Setup Google Cloud project and Vercel account"
echo "4. Deploy!"
echo ""
echo "📚 Documentation:"
echo "• Backend Guide: backend/DEPLOYMENT.md"
echo "• Full Guide: VERCEL_GCP_DEPLOYMENT.md"
echo ""
