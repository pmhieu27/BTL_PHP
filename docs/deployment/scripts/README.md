# 🔧 Deployment Scripts

This folder contains automation scripts for deployment.

---

## 📋 Scripts Available

### 1. `setup-deploy-structure.ps1` (Windows)
Separates frontend and backend files into organized folders.

**Usage:**
```powershell
cd c:\xampp\htdocs\QLBA
.\setup-deploy-structure.ps1
```

**Does:**
- Creates `backend/` folder
- Creates `frontend/` folder
- Copies all relevant files
- Generates config templates
- Creates .gitignore files

**Result:** Frontend and backend ready for deployment

---

### 2. `setup-deploy-structure.sh` (Mac/Linux)
Same as PowerShell version but for Unix systems.

**Usage:**
```bash
cd QLBA
bash setup-deploy-structure.sh
```

---

### 3. `update-html-env.ps1` (Windows)
Adds environment configuration scripts to HTML files.

**Usage:**
```powershell
cd c:\xampp\htdocs\QLBA
.\update-html-env.ps1
```

**Does:**
- Adds env-loader.js to <head>
- Adds config.js to <head>
- Adds meta tags for API URL

**Result:** All HTML files ready for environment variables

---

### 4. `update-html-env.sh` (Mac/Linux)
Same as PowerShell version but for Unix systems.

**Usage:**
```bash
cd QLBA
bash update-html-env.sh
```

---

## 🚀 Quick Start

### Windows Users:
```powershell
# 1. Organize files
.\setup-deploy-structure.ps1

# 2. Update HTML
.\update-html-env.ps1
```

### Mac/Linux Users:
```bash
# 1. Organize files
bash setup-deploy-structure.sh

# 2. Update HTML
bash update-html-env.sh
```

---

## 📍 Where Are These Scripts?

These scripts are located in the root QLBA folder:
- `c:\xampp\htdocs\QLBA\setup-deploy-structure.ps1`
- `c:\xampp\htdocs\QLBA\setup-deploy-structure.sh`
- `c:\xampp\htdocs\QLBA\update-html-env.ps1`
- `c:\xampp\htdocs\QLBA\update-html-env.sh`

Or copy them from here if needed.

---

## ✅ What Each Script Does

### setup-deploy-structure

**Before:**
```
QLBA/
├── api/
├── assets/
├── auth/
├── index.html
└── kitchen_staff_dashboard.html
```

**After:**
```
QLBA/
├── backend/
│   ├── api/
│   └── .env.production
├── frontend/
│   ├── index.html
│   ├── assets/
│   └── vercel.json
└── (original files still here)
```

### update-html-env

**Before:**
```html
<head>
    <link rel="stylesheet" href="style.css">
</head>
```

**After:**
```html
<head>
    <!-- API Configuration Meta Tags -->
    <meta name="api-url" content="">
    <meta name="app-env" content="">
    
    <!-- Environment & API Configuration -->
    <script src="assets/env-loader.js"></script>
    <script src="assets/config.js"></script>
    
    <link rel="stylesheet" href="style.css">
</head>
```

---

## 🔄 Running Scripts in Order

### First Time Setup:
1. **setup-deploy-structure** - Organize files
2. **update-html-env** - Update HTML
3. **setup-production** - (if applicable)

### For Subsequent Deployments:
- No need to run scripts again
- Just update code and redeploy

---

## 🆘 Script Issues

### Permission Denied (Mac/Linux)
```bash
chmod +x setup-deploy-structure.sh
bash setup-deploy-structure.sh
```

### PowerShell Execution Policy (Windows)
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\setup-deploy-structure.ps1
```

### Script Not Found
```bash
# Make sure you're in the right directory
cd c:\xampp\htdocs\QLBA
.\setup-deploy-structure.ps1
```

---

## 📝 Script Output

### Success Example:
```
✓ Created backend/ folder
✓ Created frontend/ folder
✓ Copied api/ folder
✓ Copied assets/ folder
✓ Created .env.production
✓ Created vercel.json
✓ Created Dockerfile
✓ Updated 10 HTML files with env configuration

═════════════════════════════════════════
✓ Setup Complete!
═════════════════════════════════════════
```

---

## 🎯 Next Steps After Scripts

1. Edit `.env.production` files with your values
2. Update vercel.json if needed
3. Commit to GitHub
4. Deploy to Vercel and Google Cloud

See main deployment guide: [01-QUICK_START.md](../01-QUICK_START.md)

---

## 💡 Pro Tips

1. Run scripts from root QLBA folder
2. Check output for any warnings
3. Review generated files before committing
4. Don't modify scripts unless you know what you're doing
5. Keep backup before running

---

## 🔗 Related Guides

- [Quick Start](../01-QUICK_START.md) - Deployment overview
- [Frontend Setup](../02-FRONTEND_SETUP.md) - Vercel configuration
- [Backend Setup](../03-BACKEND_SETUP.md) - Google Cloud configuration
