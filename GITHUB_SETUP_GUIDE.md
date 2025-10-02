# 🚀 **GitHub Setup Guide - Free Backend for Your Phrase App**

## 📋 **Step-by-Step Setup**

### **1. Create GitHub Repository**

1. Go to [GitHub.com](https://github.com) and sign in
2. Click the **"+"** button → **"New repository"**
3. Repository name: `phrasepacks`
4. Description: `Vietnamese phrase packs for mobile app`
5. Make it **Public** (so raw URLs work)
6. Click **"Create repository"**

### **2. Upload Your Files**

#### **Option A: Web Interface (Easiest)**
1. In your new repository, click **"uploading an existing file"**
2. Drag and drop these files:

```
📁 phrasepacks/
├── 📄 version.json
├── 📄 restaurant.json
├── 📄 shopping.json
├── 📁 images/
│   ├── 🖼️ soft_drink.png
│   ├── 🖼️ coffee.png
│   ├── 🖼️ tea.png
│   ├── 🖼️ water.png
│   ├── 🖼️ rice.png
│   ├── 🖼️ noodles.png
│   ├── 🖼️ pho.png
│   ├── 🖼️ menu.png
│   ├── 🖼️ bill.png
│   └── 🖼️ delicious.png
└── 📁 audio/
    ├── 🔊 soft_drink_en.mp3
    ├── 🔊 soft_drink_vi.mp3
    ├── 🔊 soft_drink_my.mp3
    ├── 🔊 coffee_en.mp3
    ├── 🔊 coffee_vi.mp3
    ├── 🔊 coffee_my.mp3
    ├── 🔊 tea_en.mp3
    ├── 🔊 tea_vi.mp3
    ├── 🔊 tea_my.mp3
    ├── 🔊 water_en.mp3
    ├── 🔊 water_vi.mp3
    ├── 🔊 water_my.mp3
    ├── 🔊 rice_en.mp3
    ├── 🔊 rice_vi.mp3
    ├── 🔊 rice_my.mp3
    ├── 🔊 noodles_en.mp3
    ├── 🔊 noodles_vi.mp3
    ├── 🔊 noodles_my.mp3
    ├── 🔊 pho_en.mp3
    ├── 🔊 pho_vi.mp3
    ├── 🔊 pho_my.mp3
    ├── 🔊 menu_en.mp3
    ├── 🔊 menu_vi.mp3
    ├── 🔊 menu_my.mp3
    ├── 🔊 bill_en.mp3
    ├── 🔊 bill_vi.mp3
    ├── 🔊 bill_my.mp3
    ├── 🔊 delicious_en.mp3
    ├── 🔊 delicious_vi.mp3
    └── 🔊 delicious_my.mp3
```

#### **Option B: Git Commands (Advanced)**
```bash
git clone https://github.com/thetzawlatt77-cell/phrasepacks.git
cd phrasepacks
# Copy all your files here
git add .
git commit -m "Initial phrase pack upload"
git push origin main
```

### **3. Update Your App Configuration**

In your `lib/services/update_service.dart`, change:
```dart
static const String _baseUrl = 'https://raw.githubusercontent.com/YOUR_ACTUAL_USERNAME/phrasepacks/main';
```

Replace `YOUR_ACTUAL_USERNAME` with your real GitHub username.

### **4. Test Your Setup**

Your app will now fetch from:
- **Version check**: `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/version.json`
- **Restaurant pack**: `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/restaurant.json`
- **Images**: `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/images/coffee.png`
- **Audio**: `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/audio/coffee_vi.mp3`

## 🔄 **How Updates Work**

### **1. App Startup**
```
App Launch → Check GitHub → Compare Versions → Download New Content
     ↓           ↓           ↓              ↓
  Internet    GET version.json  Local vs Remote  Sync Database
  Available   Parse versions    Version check    Cache assets
```

### **2. Content Update Process**
```
1. You update restaurant.json on GitHub
2. Change version from 2 to 3
3. Add new phrases (Juice, Beer, etc.)
4. Commit and push
5. App detects version change
6. Downloads new restaurant.json
7. Downloads new images/audio
8. Updates local database
9. New content appears in UI
```

### **3. Example Update**
```json
// Before (version 2)
{
  "id": "restaurant",
  "version": 2,
  "items": [/* 10 items */]
}

// After (version 3)
{
  "id": "restaurant", 
  "version": 3,
  "items": [
    /* 10 existing items */,
    {
      "id": 11,
      "subcategory_id": 1,
      "image": "https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/images/juice.png",
      "translations": {
        "en": "Juice",
        "vi": "Nước ép",
        "my": "ဖျော်ရည်"
      },
      "audio": {
        "en": "https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/audio/juice_en.mp3",
        "vi": "https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/audio/juice_vi.mp3",
        "my": "https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/audio/juice_my.mp3"
      }
    }
  ]
}
```

## 📱 **App Integration**

### **1. Automatic Updates**
Your app already checks for updates on startup:
```dart
// In main.dart
dataInitService.checkForUpdates(); // Background check
```

### **2. Manual Updates**
Users can force update check in Settings:
```dart
// In settings_screen.dart
await dataInitService.checkForUpdates();
```

### **3. Offline Fallback**
- App works 100% offline with cached content
- Updates happen silently when internet available
- No app restart needed for new content

## 🎯 **Benefits of This Setup**

✅ **Completely Free**: GitHub hosting is free forever
✅ **Reliable**: GitHub has 99.9%+ uptime
✅ **Fast**: CDN-powered global delivery
✅ **Easy Updates**: Just commit new JSON files
✅ **No Server**: No backend code to maintain
✅ **Scalable**: Handle thousands of users
✅ **Version Control**: Track all content changes
✅ **Collaboration**: Multiple people can contribute

## 🔧 **Advanced Features**

### **1. Branch-Based Testing**
```bash
# Create test branch
git checkout -b test-new-phrases

# Test your changes
# If working, merge to main
git checkout main
git merge test-new-phrases
```

### **2. Automated Updates**
You could set up GitHub Actions to:
- Validate JSON syntax
- Generate audio files from text
- Auto-deploy to CDN
- Send notifications when content updates

### **3. Content Management**
- Use GitHub Issues for content requests
- Use Pull Requests for content reviews
- Use GitHub Projects for content planning

## 🚨 **Important Notes**

### **1. File Size Limits**
- GitHub has 100MB file size limit per file
- Keep audio files under 10MB each
- Use MP3 compression for smaller files
- Consider using GitHub LFS for large files

### **2. Rate Limits**
- GitHub has rate limits for raw file access
- Your app won't hit these limits in normal use
- If you have 1000+ users, consider CDN

### **3. Security**
- Repository is public (required for raw URLs)
- Only upload content, never sensitive data
- Use GitHub's security features (2FA, etc.)

## 🎉 **You're Ready!**

Your app now has a **completely free, reliable backend** that:
- Updates automatically
- Works offline
- Scales infinitely
- Costs nothing
- Requires no maintenance

Just commit new JSON files to GitHub and your users get new content instantly! 🚀
