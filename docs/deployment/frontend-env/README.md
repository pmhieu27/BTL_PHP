# 🌍 Frontend Environment Setup Guides

Configuration guides for frontend API and environment management.

---

## 📚 Files in This Folder

### 1. `01-ENVIRONMENT_CONFIG.md` (Start Here!)
Complete guide to environment variables and configuration.

**Topics:**
- Quick setup (3 steps)
- Configuration methods (meta tags, env vars, local storage)
- Priority order
- Verification checklist
- Debugging tips
- Troubleshooting

**Read when:** Setting up frontend API URL and environment variables

---

### 2. `API_MIGRATION.md` (Copy from root)
How to update existing API calls to use new configuration.

**Topics:**
- Update from hardcoded paths to AppConfig
- Use apiCall() helper
- Migration patterns
- Before/after examples

**Read when:** Want to update existing code to use environment variables

---

### 3. `ENV_LOADER.md` (Copy from root)
Technical documentation for env-loader.js.

**Topics:**
- How env-loader.js works
- Priority sources (Vercel → meta → localStorage → defaults)
- Integration with config.js
- Debugging configuration loading

**Read when:** Need to understand the configuration system

---

## 🚀 Quick Start

### 1. Setup Vercel Variables
```
Go to Vercel Dashboard
Settings → Environment Variables
Add VITE_API_URL with your Cloud Run URL
Redeploy
```

### 2. Verify Configuration
```javascript
// In browser console
console.log(AppConfig.apiUrl)  // Should show your API URL
```

### 3. Test API Call
```javascript
// In browser console
await apiCall('db_status.php')  // Should work
```

---

## 🎯 Use Cases

| Scenario | Guide | Steps |
|----------|-------|-------|
| Setting API URL | 01-ENVIRONMENT_CONFIG.md | Add to Vercel, redeploy |
| Using API in code | API_MIGRATION.md | Replace fetch with apiCall() |
| Debug config | ENV_LOADER.md | Check console.log(window.ENV) |
| Local testing | 01-ENVIRONMENT_CONFIG.md | Use meta tags or localStorage |
| Production API | 01-ENVIRONMENT_CONFIG.md | Vercel environment variables |

---

## 🔗 Related Documentation

### Main Guides
- [Quick Start](../01-QUICK_START.md) - Deployment overview
- [Frontend Setup](../02-FRONTEND_SETUP.md) - Full Vercel setup
- [Backend Setup](../03-BACKEND_SETUP.md) - Google Cloud setup
- [Deployment Checklist](../04-DEPLOYMENT_CHECKLIST.md) - Verification
- [Troubleshooting](../05-TROUBLESHOOTING.md) - Fix issues

### Configuration Files
- [.env.example](../configs/.env.example) - Backend example
- [.env.production](../configs/.env.production) - Production backend
- [vercel.json](../configs/vercel.json) - Frontend build config

---

## 📋 Configuration Checklist

- [ ] Vercel environment variables set
- [ ] Frontend redployed
- [ ] env-loader.js in HTML
- [ ] config.js in HTML
- [ ] API URL verified in console
- [ ] Test API call works
- [ ] No CORS errors

---

## 🆘 Common Issues

| Issue | Solution |
|-------|----------|
| API URL shows default | Redeploy frontend in Vercel |
| CORS error | Check backend CORS headers |
| API returns 404 | Check API_URL is correct |
| env-loader.js not loading | Verify file in assets/, check HTML <script> |
| Configuration not updating | Hard refresh browser, clear cache |

---

## 💡 Pro Tips

1. **Use Vercel variables** for production (most secure)
2. **Use meta tags** for testing (easy to change)
3. **Test in console** before using in code
4. **Check browser Network tab** for API requests
5. **Look at Source tab** to see actual values

---

## 📞 Quick Commands

```javascript
// Check configuration
console.log(window.ENV)
console.log(AppConfig.apiUrl)

// Test API
await apiCall('db_status.php')

// Override at runtime (testing only)
localStorage.setItem('API_URL', 'https://test-api.com')
location.reload()

// Check meta tags
document.querySelector('meta[name="api-url"]')?.content
```

---

## 🎓 Learning Path

**Beginner:**
1. Start with 01-ENVIRONMENT_CONFIG.md
2. Follow "Quick Setup" section
3. Verify using browser console

**Intermediate:**
1. Read full 01-ENVIRONMENT_CONFIG.md
2. Understand priority order
3. Learn debugging techniques

**Advanced:**
1. Read ENV_LOADER.md
2. Read API_MIGRATION.md
3. Modify env-loader.js for custom needs

---

## ✅ Success Indicators

- ✅ Vercel shows environment variables
- ✅ Frontend deployed and builds successfully
- ✅ Browser console shows correct API_URL
- ✅ API calls return data (no 404)
- ✅ No CORS errors
- ✅ Can switch between environments without rebuilding

---

**Need Help?** See [Troubleshooting](../05-TROUBLESHOOTING.md)
