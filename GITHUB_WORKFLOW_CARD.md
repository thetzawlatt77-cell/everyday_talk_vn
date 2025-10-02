# 🚀 **GitHub Workflow Quick Reference**

## 📝 **Daily Content Update Process**

### **1. Add New Phrases**
```bash
# Clone your repo (if not already done)
git clone https://github.com/thetzawlatt77-cell/phrasepacks.git
cd phrasepacks

# Edit your JSON files (add new phrases)
# Example: Add "Juice" to restaurant.json
```

### **2. Update Version Numbers**
```json
// In restaurant.json
{
  "id": "restaurant",
  "version": 3,  // Increment this!
  "items": [
    // ... existing items ...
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

### **3. Upload New Assets**
```
📁 phrasepacks/
├── 📁 images/
│   └── 🖼️ juice.png          # New image
└── 📁 audio/
    ├── 🔊 juice_en.mp3        # New audio
    ├── 🔊 juice_vi.mp3        # New audio
    └── 🔊 juice_my.mp3        # New audio
```

### **4. Commit and Push**
```bash
git add .
git commit -m "Add juice phrases to restaurant pack (v3)"
git push origin main
```

### **5. Test Your Update**
```bash
# Run the test script
python test_github_urls.py

# Or manually test in browser:
# https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/restaurant.json
```

## 🔄 **Update Triggers**

### **Automatic (App Startup)**
- App checks for updates when launched
- Compares local vs remote versions
- Downloads new content silently

### **Manual (User Requested)**
- User taps "Check for Updates" in Settings
- App shows progress indicator
- User gets feedback on success/failure

## 📱 **What Users See**

### **Before Update**
- Restaurant category shows 10 phrases
- No "Juice" option available

### **After Update**
- App detects version change (2 → 3)
- Downloads new restaurant.json
- Downloads juice.png and audio files
- Restaurant category now shows 11 phrases
- "Juice" appears automatically

## ⚡ **Pro Tips**

### **1. Batch Updates**
```bash
# Update multiple packs at once
git add restaurant.json shopping.json
git commit -m "Update restaurant (v3) and shopping (v2) packs"
git push origin main
```

### **2. Rollback if Needed**
```bash
# If something goes wrong
git log --oneline  # Find commit hash
git revert <commit-hash>
git push origin main
```

### **3. Content Validation**
```bash
# Validate JSON syntax
python -m json.tool restaurant.json

# Check file sizes
ls -lh images/ audio/
```

### **4. Monitor Usage**
- Check GitHub repository insights
- Monitor download statistics
- Track user engagement

## 🎯 **Success Checklist**

- [ ] Repository is public
- [ ] Files are in correct folders
- [ ] Version numbers are incremented
- [ ] URLs use raw.githubusercontent.com
- [ ] All assets (images/audio) are uploaded
- [ ] JSON syntax is valid
- [ ] Changes are committed and pushed
- [ ] Test script passes
- [ ] App detects updates correctly

## 🚨 **Common Issues**

### **404 Errors**
- Repository not public
- File path incorrect
- File not committed

### **JSON Parse Errors**
- Invalid JSON syntax
- Missing commas/brackets
- Special characters not escaped

### **Update Not Detected**
- Version number not incremented
- App cache needs clearing
- Network connectivity issues

---

**Remember**: Just commit to GitHub and your users get new content instantly! 🎉
