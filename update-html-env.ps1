# Update HTML files to include environment configuration scripts
# This script adds env-loader.js and config.js to all HTML files
# Usage: .\update-html-env.ps1

Write-Host "🔧 Updating HTML files with environment configuration..." -ForegroundColor Cyan
Write-Host ""

# HTML files to update
$htmlFiles = @(
    "index.html",
    "admin_dashboard.html",
    "kitchen_staff_dashboard.html",
    "employee_dashboard.html",
    "employee_face_register.html",
    "face_management.html",
    "kitchen_face_checkin.html",
    "kitchen_reports.html",
    "admin_report.html",
    "admin_reports.html",
    "notice_detail.html"
)

# Scripts to add (goes in <head> section before </head>)
$envScripts = @"
    <!-- API Configuration Meta Tags -->
    <meta name="api-url" content="">
    <meta name="app-env" content="">
    
    <!-- Environment & API Configuration (must be first) -->
    <script src="assets/env-loader.js"></script>
    <script src="assets/config.js"></script>
"@

$count = 0

foreach ($file in $htmlFiles) {
    if (Test-Path $file) {
        # Check if env-loader.js is already in the file
        $content = Get-Content $file -Raw
        if ($content -match "env-loader\.js") {
            Write-Host "⊘ $file" -ForegroundColor Yellow -NoNewline
            Write-Host " - Already has env-loader (skipped)" -ForegroundColor Yellow
        } else {
            # Find </head> and insert before it
            $updated = $content -replace "(</head>)", "$envScripts`n`$1"
            Set-Content $file $updated
            
            Write-Host "✓ $file" -ForegroundColor Green -NoNewline
            Write-Host " - Updated with env configuration" -ForegroundColor Green
            $count++
        }
    } else {
        Write-Host "⊘ $file" -ForegroundColor Yellow -NoNewline
        Write-Host " - File not found (skipped)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "═════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "✓ Updated $count HTML files" -ForegroundColor Green
Write-Host "═════════════════════════════════════════" -ForegroundColor Cyan

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Update API calls in HTML files to use AppConfig.apiUrl"
Write-Host "2. Create .env.local for local development (optional)"
Write-Host "3. Set VITE_API_URL in Vercel dashboard for production"
Write-Host "4. Test the configuration in browser console:"
Write-Host "   console.log(window.ENV)"
Write-Host "   console.log(AppConfig.apiUrl)"
Write-Host ""
Write-Host "📚 See FRONTEND_ENV_SETUP.md for detailed instructions" -ForegroundColor Cyan
