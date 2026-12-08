# 🌍 Frontend Environment Configuration

Complete guide to configuring frontend API and environment variables.

---

## 📋 Overview

Frontend environment configuration happens in multiple layers:
1. **Meta Tags** - HTML configuration
2. **Environment Variables** - Vercel/build-time config
3. **Local Storage** - Runtime overrides
4. **JavaScript** - Code-based defaults

---

## 🚀 Quick Setup (3 Steps)

### Step 1: Set Environment Variables in Vercel

1. Go to https://vercel.com/dashboard
2. Click project → Settings → Environment Variables
3. Add:
   ```
   VITE_API_URL = https://YOUR-CLOUD-RUN-URL
   VITE_APP_ENV = production
   VITE_APP_NAME = Hệ Thống Quản Lý Bếp Ăn
   ```
4. Apply to: Production, Preview, Development
5. Save

### Step 2: Redeploy Frontend

```
Vercel Dashboard → Deployments → click "Redeploy"
```

### Step 3: Verify

In browser console:
```javascript
console.log(AppConfig.apiUrl)
// Should show your Cloud Run URL
```

---

## 📝 Configuration Methods

### Method 1: Vercel Environment Variables (Recommended)

**Highest Priority** - Used in production

**Setup:**
1. Vercel Dashboard → Settings → Environment Variables
2. Add variable: `VITE_API_URL`
3. Value: `https://api.yourdomain.com`
4. Scope: Production
5. Save and redeploy

**Access in Code:**
```javascript
console.log(process.env.VITE_API_URL)
console.log(AppConfig.apiUrl)  // Automatically loaded
```

### Method 2: HTML Meta Tags

**Medium Priority** - Used if Vercel vars not set

**Setup in HTML:**
```html
<meta name="api-url" content="https://api.yourdomain.com">
<meta name="app-env" content="production">
<meta name="app-name" content="QLBA">
```

**Good for:**
- Static hosting without env vars
- Local testing
- Non-Vercel deployments

### Method 3: Local Storage

**Lower Priority** - Runtime override

**Usage:**
```javascript
localStorage.setItem('API_URL', 'https://api.yourdomain.com')
location.reload()
```

**Good for:**
- Testing different APIs
- User switching environments
- Development debugging

### Method 4: Code Defaults

**Lowest Priority** - Fallback values

**In config.js:**
```javascript
static getApiUrl() {
    return window.ENV?.API_URL ||
           document.querySelector('meta[name="api-url"]')?.content ||
           localStorage.getItem('API_URL') ||
           '/QLBA/api';  // DEFAULT
}
```

---

## 🔧 Configuration Priority Order

```
1. window.ENV (from Vercel)
   ↓
2. Meta Tags (<meta name="api-url">)
   ↓
3. Local Storage (localStorage.API_URL)
   ↓
4. Code Defaults ('/QLBA/api')
```

First available value wins!

---

## ✅ Verification Checklist

### In Vercel Dashboard
- [ ] Environment variables defined
- [ ] Variables applied to Production
- [ ] Deployment completed
- [ ] Build log shows no errors

### In Browser Console
```javascript
// Check 1: env-loader loaded
console.log(window.ENV)
// Output: {API_URL: "https://...", APP_ENV: "production"}

// Check 2: config.js loaded
console.log(AppConfig)
// Output: AppConfig class

// Check 3: API URL correct
console.log(AppConfig.apiUrl)
// Output: https://your-cloud-run-url

// Check 4: Test API call
await apiCall('db_status.php')
// Should return {status: 'success', message: '...'}
```

### In HTML Source
```
Right-click → View Page Source
Ctrl+F → "env-loader.js"
```
Should see:
```html
<script src="assets/env-loader.js"></script>
<script src="assets/config.js"></script>
```

---

## 🐛 Debugging Environment Configuration

### Check What's Loaded
```javascript
// In browser console
console.log('ENV object:', window.ENV)
console.log('Meta tags:', {
    apiUrl: document.querySelector('meta[name="api-url"]')?.content,
    appEnv: document.querySelector('meta[name="app-env"]')?.content
})
console.log('Local Storage:', {
    apiUrl: localStorage.getItem('API_URL')
})
console.log('AppConfig:', AppConfig)
```

### Find the Source of Value
```javascript
// Which source provided API_URL?
if (window.ENV?.API_URL) {
    console.log('Source: Vercel environment variable')
} else if (document.querySelector('meta[name="api-url"]')?.content) {
    console.log('Source: HTML meta tag')
} else if (localStorage.getItem('API_URL')) {
    console.log('Source: Local storage')
} else {
    console.log('Source: Code default')
}
```

### Test API Endpoint
```javascript
// Test the configured endpoint
const url = new URL(AppConfig.apiUrl + '/db_status.php')
console.log('Testing endpoint:', url.toString())

const response = await fetch(url)
const data = await response.json()
console.log('Response:', data)
```

---

## 🔄 Changing Configuration at Runtime

### Temporarily (Session Only)
```javascript
// Set in console
localStorage.setItem('API_URL', 'https://different-api.com')
location.reload()
```

### Permanently
1. Update Vercel environment variables
2. Redeploy frontend
3. Clear browser cache

---

## 📊 Environment Variables Reference

| Variable | Purpose | Example |
|----------|---------|---------|
| VITE_API_URL | Backend API endpoint | https://api.yourdomain.com |
| VITE_APP_ENV | Current environment | production, staging, development |
| VITE_APP_NAME | Application name | Hệ Thống Quản Lý Bếp Ăn |
| VITE_API_TIMEOUT | API timeout (ms) | 30000 |

---

## 🚀 Common Scenarios

### Scenario 1: Local Development
```env
VITE_API_URL=http://localhost/QLBA/api
VITE_APP_ENV=development
```

### Scenario 2: Testing with Production API
```env
VITE_API_URL=https://api.yourdomain.com
VITE_APP_ENV=development
```

### Scenario 3: Staging
```env
VITE_API_URL=https://staging-api.yourdomain.com
VITE_APP_ENV=staging
```

### Scenario 4: Production
```env
VITE_API_URL=https://api.yourdomain.com
VITE_APP_ENV=production
```

---

## 🆘 Troubleshooting

### API URL Not Changing
1. Check Vercel variables updated
2. Verify redeploy completed
3. Hard refresh browser (Ctrl+Shift+R)
4. Clear browser cache
5. Use incognito window

### env-loader.js Not Loading
1. Check `<script src="assets/env-loader.js">` in HTML
2. Verify file exists in assets/
3. Check browser console for 404 errors
4. Network tab → look for env-loader.js request

### MetaTags Not Working
1. Verify meta tags in HTML <head>:
   ```html
   <meta name="api-url" content="YOUR_URL">
   ```
2. Check spelling: `name="api-url"` (not api-URL)
3. Inspect element to see meta tag in DOM

### Still Wrong Value
Check priority order:
1. Is it in Vercel environment variables?
2. Is it in HTML meta tags?
3. Is it in local storage?
4. What's the code default?

---

## 📝 Quick Copy-Paste

### Vercel Environment Variable
```
Name: VITE_API_URL
Value: https://YOUR-CLOUD-RUN-URL
Scope: Production, Preview, Development
```

### HTML Meta Tags
```html
<meta name="api-url" content="https://YOUR-CLOUD-RUN-URL">
<meta name="app-env" content="production">
<meta name="app-name" content="Hệ Thống Quản Lý Bếp Ăn">
```

### Local Storage Test
```javascript
localStorage.setItem('API_URL', 'https://YOUR-CLOUD-RUN-URL')
location.reload()
```

---

## ✅ Success Indicators

- [ ] `console.log(AppConfig.apiUrl)` shows correct URL
- [ ] Browser can access API: `await apiCall('db_status.php')`
- [ ] No CORS errors in console
- [ ] Frontend displays data from API
- [ ] Different environments work correctly

---

## 🔗 Related Guides

- [Frontend Setup](../02-FRONTEND_SETUP.md) - Full Vercel setup
- [Backend Setup](../03-BACKEND_SETUP.md) - Cloud Run setup
- [API Migration](./API_MIGRATION.md) - Update API calls in code
- [Troubleshooting](../05-TROUBLESHOOTING.md) - Fix issues
