# Everyday Talk Vietnam - Architecture

## 🏗️ **New Data Architecture**

The app has been refactored to use a more scalable and maintainable data structure:

### **📊 Data Flow**

```
JSON Data Packs → SQLite Database → App UI
     ↓                    ↓         ↓
  Initial Load      Offline Use   User Interface
```

### **🗂️ Data Structure**

#### **Categories** (Top Level)
- Restaurant
- Shopping  
- Transport
- Emergency
- Numbers
- Greetings

#### **Subcategories** (Second Level)
- **Restaurant**: Drinks, Food, Common Phrases
- **Shopping**: Clothing, Electronics, Common Phrases
- **Transport**: Public Transport, Taxi, Directions
- **Emergency**: Medical, Police, Help
- **Numbers**: Basic Numbers, Time, Money
- **Greetings**: Basic Greetings, Polite Phrases

#### **Items/Phrases** (Third Level)
Each item contains:
- Translations in 3 languages (EN, VI, MY)
- Audio files for each language
- Optional images
- Favorite status
- Usage tracking

### **🔧 Technical Implementation**

#### **Services**
- **`JsonDataService`**: Loads and parses JSON data packs
- **`DatabaseService`**: Manages SQLite database operations
- **`DataInitializationService`**: Initializes database with JSON data
- **`AudioService`**: Handles audio playback

#### **Models**
- **`Category`**: Simple category with id and name
- **`Subcategory`**: Links to parent category
- **`Phrase`**: Contains translations, audio, and metadata

#### **Database Schema**
```sql
-- Categories table
CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL
);

-- Subcategories table  
CREATE TABLE subcategories (
    id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- Items table
CREATE TABLE items (
    id INTEGER PRIMARY KEY,
    subcategory_id INTEGER NOT NULL,
    image TEXT,
    en TEXT NOT NULL,
    vi TEXT NOT NULL,
    my TEXT NOT NULL,
    audio_en TEXT,
    audio_vi TEXT,
    audio_my TEXT,
    isFavorite INTEGER DEFAULT 0,
    lastUsed INTEGER NOT NULL,
    FOREIGN KEY (subcategory_id) REFERENCES subcategories(id)
);
```

### **📱 User Experience**

1. **Home Screen**: Shows all categories in a grid
2. **Category Screen**: Shows subcategories and items
3. **Search**: Searches across all languages
4. **Favorites**: Saves frequently used phrases
5. **Audio**: Plays pronunciation for each language

### **🚀 Benefits of New Architecture**

#### **Scalability**
- Easy to add new categories and content
- JSON packs can be downloaded separately
- Database handles large amounts of data efficiently

#### **Maintainability**
- Clear separation of concerns
- Easy to update content without code changes
- Structured data format

#### **Offline-First**
- All data stored locally
- Works without internet connection
- Fast performance

#### **Content Management**
- Content creators can work with JSON files
- Easy to add new languages
- Simple to create new data packs

### **📋 Adding New Content**

#### **1. Create JSON Data Pack**
```json
{
  "categories": [...],
  "subcategories": [...],
  "items": [...]
}
```

#### **2. Add to Assets**
- Place JSON file in `assets/data/`
- Update `JsonDataService.getAvailablePacks()`

#### **3. Add Audio Files**
- Place MP3 files in `assets/audio/`
- Follow naming convention: `item_language.mp3`

#### **4. Add Images (Optional)**
- Place images in `assets/images/`
- Reference in JSON data

### **🔮 Future Enhancements**

- **Dynamic Content**: Download new packs from server
- **User Contributions**: Allow users to add phrases
- **More Languages**: Easy to add Thai, Khmer, Lao
- **Advanced Search**: Search by category, difficulty, etc.
- **Learning Features**: Quiz mode, progress tracking
- **Offline Updates**: Sync when internet available

### **💡 Development Notes**

- Database version is incremented when schema changes
- JSON parsing handles missing audio/image gracefully
- Error handling ensures app works even with missing data
- All database operations use batch processing for efficiency
