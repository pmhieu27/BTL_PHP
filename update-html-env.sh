#!/bin/bash
# Update HTML files to include environment configuration scripts
# This script adds env-loader.js and config.js to all HTML files

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔧 Updating HTML files with environment configuration...${NC}\n"

# HTML files to update
HTML_FILES=(
    "index.html"
    "admin_dashboard.html"
    "kitchen_staff_dashboard.html"
    "employee_dashboard.html"
    "employee_face_register.html"
    "face_management.html"
    "kitchen_face_checkin.html"
    "kitchen_reports.html"
    "admin_report.html"
    "admin_reports.html"
    "notice_detail.html"
)

# Script to add (goes in <head> section)
ENV_SCRIPTS='    <!-- API Configuration Meta Tags -->
    <meta name="api-url" content="">
    <meta name="app-env" content="">
    
    <!-- Environment & API Configuration (must be first) -->
    <script src="assets/env-loader.js"><\/script>
    <script src="assets/config.js"><\/script>'

count=0

for file in "${HTML_FILES[@]}"; do
    if [ -f "$file" ]; then
        # Check if env-loader.js is already in the file
        if grep -q "env-loader.js" "$file"; then
            echo -e "${YELLOW}⊘ $file${NC} - Already has env-loader (skipped)"
        else
            # Find the closing </head> tag and insert before it
            # Use a temporary file for safer editing
            temp_file="${file}.tmp"
            
            # Read file and insert scripts before </head>
            sed "/<\/head>/i\\${ENV_SCRIPTS}" "$file" > "$temp_file"
            
            # Replace original with updated file
            mv "$temp_file" "$file"
            
            echo -e "${GREEN}✓ $file${NC} - Updated with env configuration"
            ((count++))
        fi
    else
        echo -e "${YELLOW}⊘ $file${NC} - File not found (skipped)"
    fi
done

echo ""
echo -e "${BLUE}═════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Updated $count HTML files${NC}"
echo -e "${BLUE}═════════════════════════════════════════${NC}"

echo -e "\n${YELLOW}Next steps:${NC}"
echo "1. Update API calls in HTML files to use AppConfig.apiUrl"
echo "2. Create .env.local for local development (optional)"
echo "3. Set VITE_API_URL in Vercel dashboard for production"
echo "4. Test the configuration in browser console:"
echo "   console.log(window.ENV)"
echo "   console.log(AppConfig.apiUrl)"
echo ""
echo -e "📚 See FRONTEND_ENV_SETUP.md for detailed instructions"
