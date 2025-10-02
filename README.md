# Everyday Talk Vietnam

A trilingual phrasebook app for daily life in Vietnam, supporting English, Vietnamese, and Myanmar languages with offline audio playback.

## Features

🎯 **Multi-language Support**
- English, Vietnamese, and Myanmar translations
- Perfect for Myanmar workers in Vietnam, tourists, and language learners

🔊 **Offline Audio**
- Pre-recorded pronunciation for Vietnamese phrases
- Works without internet connection
- High-quality audio files for accurate pronunciation

📱 **User-Friendly Interface**
- Category-based organization (Greetings, Food, Shopping, Transport, Emergency, Numbers)
- Beautiful card-based design with gradient colors
- Intuitive navigation between screens

🔍 **Smart Search**
- Search across all three languages
- Real-time search results
- Quick phrase lookup

❤️ **Personalization**
- Favorite phrases for quick access
- Recently used phrases tracking
- Customizable phrase collections

💾 **Offline-First**
- All data stored locally on device
- No internet required for basic functionality
- Fast performance and reliable access

## Screenshots

The app features:
- **Home Screen**: Category grid with search bar
- **Category Screen**: Phrases within each category
- **Search Screen**: Multi-language phrase search
- **Favorites Screen**: Saved favorite phrases

## Getting Started

### Prerequisites
- Flutter SDK 3.7.2 or higher
- Android Studio / VS Code
- Android device or emulator

### Installation

1. Clone the repository:
```bash
git clone https://github.com/mike14082025/everyday_talk_vn.git
cd everyday_talk_vn
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── phrase.dart          # Phrase model
│   └── category.dart        # Category model
├── screens/                  # UI screens
│   ├── home_screen.dart     # Main home screen
│   ├── category_screen.dart # Category phrases
│   ├── search_screen.dart   # Search functionality
│   └── favorites_screen.dart # Favorites management
├── services/                 # Business logic
│   ├── database_service.dart # SQLite database operations
│   └── audio_service.dart   # Audio playback
└── widgets/                  # Reusable UI components
    └── phrase_card.dart     # Phrase display card
```

## Dependencies

- **audioplayers**: Audio playback functionality
- **sqflite**: Local SQLite database
- **provider**: State management
- **flutter_staggered_grid_view**: Grid layout components
- **cached_network_image**: Image caching (for future use)

## Usage

1. **Browse Categories**: Tap on any category card to see related phrases
2. **Search Phrases**: Use the search bar to find specific phrases in any language
3. **Play Audio**: Tap the play button to hear Vietnamese pronunciation
4. **Add to Favorites**: Tap the heart icon to save phrases for quick access
5. **View Favorites**: Access your saved phrases from the heart icon in the app bar

## Future Enhancements

🚀 **Planned Features**
- Additional language packs (Thai, Khmer, Lao)
- Text-to-speech for Myanmar language
- Phrase pack downloads
- Offline image support
- Quiz/learning mode
- User phrase contributions

💰 **Monetization Options**
- Free base pack with ads
- Pro version without ads
- Premium phrase packs
- Business/travel specific content

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, email support@everydaytalkvn.com or create an issue in this repository.

---

**Made with ❤️ for the Vietnam community**
