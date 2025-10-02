# 🚀 Complete GitHub Setup Guide for Vietnam Phrasebook App

## 📋 Overview
This guide will help you set up a GitHub repository to serve as a "poor man's backend" for your Vietnam Phrasebook app. The app will download phrase packs and images from this repository, and use Text-to-Speech (TTS) for pronunciation.

## 🗂️ Repository Structure
Create a GitHub repository called `phrasepacks` with this structure:

```
phrasepacks/
├── README.md
├── version.json
├── restaurant.json
├── shopping.json
├── transport.json
├── emergency.json
└── greetings.json
```

**Note**: This app now uses **Material Design Icons** instead of image files, making it much more efficient and easier to maintain!

## 🔧 Step-by-Step Setup

### 1. Create GitHub Repository
1. Go to [GitHub.com](https://github.com)
2. Click "New repository"
3. Name it `phrasepacks`
4. Make it **Public** (required for raw URLs to work)
5. Don't initialize with README (we'll add files manually)

### 2. Upload JSON Files
1. Upload all the JSON files from `assets/data/` folder
2. Make sure they're in the root directory of the repository

### 3. Create Images Folder
1. Create a folder called `images/`
2. Upload all PNG image files for the phrases
3. Use descriptive names like `soft_drink.png`, `coffee.png`, etc.

### 4. Update App Configuration
Once your repository is set up, update the app:

1. **Update `UpdateService._baseUrl`** in `lib/services/update_service.dart`:
   ```dart
   static const String _baseUrl = 'https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main';
   ```

2. **Uncomment the update code** in `UpdateService.checkForUpdates()`:
   ```dart
   // Remove this line:
   // return null;
   
   // Uncomment the HTTP code block
   ```

## 📱 How It Works

### App Startup Flow
1. App starts and loads local data from SQLite
2. App checks internet connection
3. If online, app fetches `version.json` from GitHub
4. App compares local versions with remote versions
5. If updates available, app downloads new JSON packs
6. App parses JSON and updates local SQLite database
7. App downloads new images to local cache
8. **Audio is generated on-demand using TTS** (no files needed)

### Update Process
1. **Version Check**: App calls `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/version.json`
2. **Pack Download**: App downloads updated JSON packs
3. **Image Download**: App downloads new images
4. **Database Sync**: App updates local SQLite with new data
5. **UI Refresh**: New content appears automatically

## 🎯 Benefits of This Approach

### ✅ **Free Backend**
- GitHub provides free hosting for public repositories
- No server costs or maintenance required
- Reliable CDN with global distribution

### ✅ **Easy Updates**
- Just commit new files to GitHub
- App automatically detects and downloads updates
- No need to republish the entire app

### ✅ **Scalable**
- Add new phrase packs easily
- Support more languages in the future
- Version control for all content

### ✅ **Offline-First**
- App works without internet
- Updates downloaded when online
- Local cache for all assets

### ✅ **TTS Integration**
- **No audio files needed** - pronunciation generated on-demand
- **Always up-to-date** - pronunciation improves with TTS updates
- **Free forever** - no API costs or limits
- **Works offline** - TTS works without internet

## 🚨 Important Notes

### **Repository Must Be Public**
- GitHub raw URLs only work with public repositories
- Private repositories require authentication tokens

### **File Naming Convention**
- Use lowercase with underscores: `soft_drink.png`
- Images: `phrase.png`

### **File Size Limits**
- GitHub has file size limits (100MB per file)
- Images should be optimized PNGs

### **Update Frequency**
- GitHub has rate limits for API calls
- Don't check for updates too frequently
- Consider caching strategies

### **TTS Language Support**
- **English**: Excellent
- **Vietnamese**: Good
- **Myanmar**: Limited (may need fallback)

## 🔄 Content Update Workflow

### Adding New Phrases
1. **Create JSON**: Add new items to existing JSON files
2. **Update Version**: Increment version number in `version.json`
3. **Commit & Push**: Push changes to GitHub

**Note**: No images needed! The app automatically generates meaningful icons based on the English text.

### Adding New Categories
1. **Create New JSON**: Create new category file (e.g., `business.json`)
2. **Update Version**: Add new pack to `version.json`
3. **Commit & Push**: Push all changes

**Note**: Icons are automatically generated from the English text, so no asset management is required!

## 🧪 Testing

### Test URLs
Test these URLs in your browser to ensure they work:
- `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/version.json`
- `https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main/restaurant.json`

**Note**: No image URLs to test since we're using Material Design Icons!

### App Testing
1. Set up the repository with all files
2. Update the app's `_baseUrl`
3. Uncomment the update code
4. Test "Check for Updates" in settings
5. Verify new content appears
6. Test TTS pronunciation for all languages

## 🎉 Success Indicators

- ✅ App successfully downloads `version.json`
- ✅ App downloads updated phrase packs
- ✅ New categories appear in the UI
- ✅ Meaningful icons display for all phrases
- ✅ Local database updates with new content
- ✅ App works offline with updated content
- ✅ TTS pronunciation works for all languages

## 🆘 Troubleshooting

### Common Issues
1. **404 Errors**: Check repository is public and URLs are correct
2. **File Not Found**: Verify file names match exactly (case-sensitive)
3. **Download Failures**: Check file sizes and GitHub limits
4. **Parse Errors**: Validate JSON syntax
5. **TTS Issues**: Check language codes and text content

### Debug Steps
1. Check GitHub repository is public
2. Verify file paths in JSON files
3. Test raw URLs in browser
4. Check app logs for specific error messages
5. Verify internet connectivity
6. Test TTS with simple text first

---

## 📞 Support
If you encounter issues:
1. Check this guide first
2. Verify repository setup matches exactly
3. Test raw URLs manually
4. Check app logs for specific errors
5. Test TTS functionality

**Happy coding! 🚀**
