# QLBA - Deploy Script to Separate Frontend/Backend
# This script organizes your QLBA files into frontend and backend folders

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$qrbaPath = $scriptPath

# Create folders
Write-Host "Creating folder structure..." -ForegroundColor Green

# Backend folder
$backendPath = Join-Path $scriptPath "backend"
if (-not (Test-Path $backendPath)) {
    New-Item -ItemType Directory -Path $backendPath | Out-Null
    Write-Host "✓ Created $backendPath" -ForegroundColor Green
}

# Frontend folder
$frontendPath = Join-Path $scriptPath "frontend"
if (-not (Test-Path $frontendPath)) {
    New-Item -ItemType Directory -Path $frontendPath | Out-Null
    Write-Host "✓ Created $frontendPath" -ForegroundColor Green
}

# ============================================
# Copy Backend Files
# ============================================
Write-Host "`nCopying backend files..." -ForegroundColor Cyan

$backendFolders = @("api", "database", "logs", "scripts", "uploads")
foreach ($folder in $backendFolders) {
    $source = Join-Path $qrbaPath $folder
    $dest = Join-Path $backendPath $folder
    if (Test-Path $source) {
        Copy-Item -Path $source -Destination $dest -Recurse -Force
        Write-Host "✓ Copied $folder" -ForegroundColor Green
    }
}

# Copy backend files
$backendFiles = @(".env", ".env.example", "DEPLOYMENT.md", "EMAIL_SETUP_GUIDE.md")
foreach ($file in $backendFiles) {
    $source = Join-Path $qrbaPath $file
    $dest = Join-Path $backendPath $file
    if (Test-Path $source) {
        Copy-Item -Path $source -Destination $dest -Force
        Write-Host "✓ Copied $file" -ForegroundColor Green
    }
}

# ============================================
# Copy Frontend Files
# ============================================
Write-Host "`nCopying frontend files..." -ForegroundColor Cyan

$frontendFolders = @("assets", "auth", "employee")
foreach ($folder in $frontendFolders) {
    $source = Join-Path $qrbaPath $folder
    $dest = Join-Path $frontendPath $folder
    if (Test-Path $source) {
        Copy-Item -Path $source -Destination $dest -Recurse -Force
        Write-Host "✓ Copied $folder" -ForegroundColor Green
    }
}

# Copy frontend HTML files
$htmlFiles = @(
    "index.html",
    "admin_dashboard.html",
    "admin_report.html",
    "admin_reports.html",
    "employee_dashboard.html",
    "employee_face_register.html",
    "face_management.html",
    "kitchen_face_checkin.html",
    "kitchen_reports.html",
    "kitchen_staff_dashboard.html",
    "notice_detail.html",
    "signup.html"
)

foreach ($file in $htmlFiles) {
    $source = Join-Path $qrbaPath $file
    $dest = Join-Path $frontendPath $file
    if (Test-Path $source) {
        Copy-Item -Path $source -Destination $dest -Force
        Write-Host "✓ Copied $file" -ForegroundColor Green
    }
}

# Copy frontend JS files
$jsFiles = @("footer.js", "navbar.js")
foreach ($file in $jsFiles) {
    $source = Join-Path $qrbaPath $file
    $dest = Join-Path $frontendPath $file
    if (Test-Path $source) {
        Copy-Item -Path $source -Destination $dest -Force
        Write-Host "✓ Copied $file" -ForegroundColor Green
    }
}

# Copy readme
$source = Join-Path $qrbaPath "README.md"
$dest = Join-Path $frontendPath "README.md"
if (Test-Path $source) {
    Copy-Item -Path $source -Destination $dest -Force
    Write-Host "✓ Copied README.md" -ForegroundColor Green
}

# ============================================
# Create Configuration Files
# ============================================
Write-Host "`nCreating configuration files..." -ForegroundColor Cyan

# Create backend/.env.production
$envProd = @"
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
"@
$envProdPath = Join-Path $backendPath ".env.production"
Set-Content -Path $envProdPath -Value $envProd
Write-Host "✓ Created .env.production" -ForegroundColor Green

# Create frontend/.env.production
$frontendEnv = @"
# Production Environment - Vercel
NEXT_PUBLIC_APP_ENV=production
NEXT_PUBLIC_API_BASE_URL=https://api.yourdomain.com
NEXT_PUBLIC_APP_NAME=Hệ Thống Quản Lý Bếp Ăn CPC1
"@
$frontendEnvPath = Join-Path $frontendPath ".env.production"
Set-Content -Path $frontendEnvPath -Value $frontendEnv
Write-Host "✓ Created frontend/.env.production" -ForegroundColor Green

# Create vercel.json
$vercelJson = @"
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
"@
$vercelJsonPath = Join-Path $frontendPath "vercel.json"
Set-Content -Path $vercelJsonPath -Value $vercelJson
Write-Host "✓ Created vercel.json" -ForegroundColor Green

# Create backend/Dockerfile
$dockerfile = @"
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
"@
$dockerfilePath = Join-Path $backendPath "Dockerfile"
Set-Content -Path $dockerfilePath -Value $dockerfile
Write-Host "✓ Created Dockerfile" -ForegroundColor Green

# Create backend/app.yaml for App Engine
$appYaml = @"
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
"@
$appYamlPath = Join-Path $backendPath "app.yaml"
Set-Content -Path $appYamlPath -Value $appYaml
Write-Host "✓ Created app.yaml" -ForegroundColor Green

# ============================================
# Create public folder for backend
# ============================================
$publicPath = Join-Path $backendPath "public"
if (-not (Test-Path $publicPath)) {
    New-Item -ItemType Directory -Path $publicPath | Out-Null
    Write-Host "✓ Created backend/public/" -ForegroundColor Green
}

# Copy index.php to public folder
$indexPath = Join-Path $scriptPath "api-entry-point-index.php"
$destIndexPath = Join-Path $publicPath "index.php"
if (Test-Path $indexPath) {
    Copy-Item -Path $indexPath -Destination $destIndexPath -Force
    Write-Host "✓ Created backend/public/index.php" -ForegroundColor Green
} else {
    Write-Host "⚠ api-entry-point-index.php not found. Please copy manually." -ForegroundColor Yellow
}

# ============================================
# Create .gitignore files
# ============================================
$gitignoreBackend = @"
.env
.env.*.local
*.env.production
.DS_Store
*.log
uploads/
logs/
"@
Set-Content -Path (Join-Path $backendPath ".gitignore") -Value $gitignoreBackend
Write-Host "✓ Created backend/.gitignore" -ForegroundColor Green

$gitignoreFrontend = @"
.env.local
.env.production.local
.DS_Store
node_modules/
dist/
build/
*.log
"@
Set-Content -Path (Join-Path $frontendPath ".gitignore") -Value $gitignoreFrontend
Write-Host "✓ Created frontend/.gitignore" -ForegroundColor Green

# ============================================
# Summary
# ============================================
Write-Host "`n" -ForegroundColor Green
Write-Host "╔════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║       Frontend/Backend Structure Created!          ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════╝" -ForegroundColor Green

Write-Host "`nFolder structure:" -ForegroundColor Cyan
Write-Host "  $backendPath/" -ForegroundColor White
Write-Host "  $frontendPath/" -ForegroundColor White

Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "1. Update .env.production files with your actual values" -ForegroundColor Yellow
Write-Host "2. Read VERCEL_GCP_DEPLOYMENT.md for detailed instructions" -ForegroundColor Yellow
Write-Host "3. Setup Google Cloud project and Vercel account" -ForegroundColor Yellow
Write-Host "4. Deploy!" -ForegroundColor Yellow

Write-Host "`nDocumentation:" -ForegroundColor Cyan
Write-Host "• Backend Guide: backend/DEPLOYMENT.md" -ForegroundColor White
Write-Host "• Full Guide: VERCEL_GCP_DEPLOYMENT.md" -ForegroundColor White

Write-Host ""
