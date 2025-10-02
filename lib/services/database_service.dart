import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/phrase.dart';
import '../models/category.dart';
import '../models/subcategory.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'phrasebook.db';
  static const int _databaseVersion = 4; // Increment version for schema change

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    // Create subcategories table
    await db.execute('''
      CREATE TABLE subcategories (
        id INTEGER PRIMARY KEY,
        category_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    // Create items table with proper column names
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY,
        subcategory_id INTEGER NOT NULL,
        image TEXT,
        english TEXT NOT NULL,
        vietnamese TEXT NOT NULL,
        myanmar TEXT NOT NULL,
        audio_en TEXT,
        audio_vi TEXT,
        audio_my TEXT,
        isFavorite INTEGER DEFAULT 0,
        lastUsed INTEGER NOT NULL,
        FOREIGN KEY (subcategory_id) REFERENCES subcategories (id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Drop old tables and recreate with new schema
      await db.execute('DROP TABLE IF EXISTS phrases');
      await db.execute('DROP TABLE IF EXISTS categories');
      
      // Recreate with new schema
      await _onCreate(db, newVersion);
    }
    
    if (oldVersion < 3) {
      // For version 3, clear all data to ensure proper category IDs
      await db.execute('DELETE FROM items');
      await db.execute('DELETE FROM subcategories');
      await db.execute('DELETE FROM categories');
      
      // After clearing data, we need to ensure it gets reloaded
      // This will be handled by the DataInitializationService
      print('Database upgraded to version 3. Data cleared and will be reloaded.');
    }
    
    if (oldVersion < 4) {
      // For version 4, update column names to match the model
      print('Upgrading to version 4: Updating column names...');
      
      // Create temporary table with new schema
      await db.execute('''
        CREATE TABLE items_new (
          id INTEGER PRIMARY KEY,
          subcategory_id INTEGER NOT NULL,
          image TEXT,
          english TEXT NOT NULL,
          vietnamese TEXT NOT NULL,
          myanmar TEXT NOT NULL,
          audio_en TEXT,
          audio_vi TEXT,
          audio_my TEXT,
          isFavorite INTEGER DEFAULT 0,
          lastUsed INTEGER NOT NULL,
          FOREIGN KEY (subcategory_id) REFERENCES subcategories (id)
        )
      ''');
      
      // Copy data from old table to new table
      await db.execute('''
        INSERT INTO items_new (id, subcategory_id, image, english, vietnamese, myanmar, audio_en, audio_vi, audio_my, isFavorite, lastUsed)
        SELECT id, subcategory_id, image, en, vi, my, audio_en, audio_vi, audio_my, isFavorite, lastUsed
        FROM items
      ''');
      
      // Drop old table and rename new table
      await db.execute('DROP TABLE items');
      await db.execute('ALTER TABLE items_new RENAME TO items');
      
      print('Database upgraded to version 4. Column names updated successfully.');
    }
  }

  // Category operations
  Future<void> insertCategories(List<Category> categories) async {
    final db = await database;
    final batch = db.batch();
    
    print('🗄️ Inserting ${categories.length} categories into database');
    for (final category in categories) {
      print('🗄️ Inserting category: ID ${category.id}, Name: ${category.name}');
      batch.insert('categories', category.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    await batch.commit(noResult: true);
    print('🗄️ Categories inserted successfully');
  }

  Future<List<Category>> getCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    print('🗄️ Retrieved ${maps.length} categories from database');
    for (final map in maps) {
      print('🗄️ Raw category data: $map');
    }
    final categories = List.generate(maps.length, (i) => Category.fromMap(maps[i]));
    print('🗄️ Converted to ${categories.length} Category objects');
    for (final category in categories) {
      print('🗄️ Category object: ID ${category.id}, Name: ${category.name}');
    }
    return categories;
  }

  // Subcategory operations
  Future<void> insertSubcategories(List<Subcategory> subcategories) async {
    final db = await database;
    final batch = db.batch();
    
    for (final subcategory in subcategories) {
      batch.insert('subcategories', subcategory.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    await batch.commit(noResult: true);
  }

  Future<List<Subcategory>> getSubcategoriesByCategory(int categoryId) async {
    final db = await database;
    print('🗄️ Querying subcategories for category ID: $categoryId');
    
    final List<Map<String, dynamic>> maps = await db.query(
      'subcategories',
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
    
    print('🗄️ Found ${maps.length} subcategories for category $categoryId');
    for (final map in maps) {
      print('🗄️ Subcategory: ID ${map['id']}, Name: ${map['name']}, Category: ${map['category_id']}');
    }
    
    final subcategories = List.generate(maps.length, (i) => Subcategory.fromMap(maps[i]));
    return subcategories;
  }

  // Item/Phrase operations
  Future<void> insertItems(List<Phrase> items) async {
    final db = await database;
    final batch = db.batch();
    
    print('🗄️ Inserting ${items.length} items into database');
    for (final item in items.take(3)) { // Show first 3 for debugging
      print('🗄️ Inserting item: ID ${item.id}, English: ${item.english}, Subcategory: ${item.subcategoryId}');
      print('🗄️ Item map: ${item.toMap()}');
    }
    
    for (final item in items) {
      batch.insert('items', item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    try {
      await batch.commit(noResult: true);
      print('🗄️ Items inserted successfully');
      
      // Verify insertion by counting items
      final count = await db.rawQuery('SELECT COUNT(*) as count FROM items');
      print('🗄️ Total items in database after insertion: ${count.first['count']}');
    } catch (e) {
      print('🗄️ Error inserting items: $e');
      rethrow;
    }
  }

  Future<List<Phrase>> getItemsBySubcategory(int subcategoryId) async {
    final db = await database;
    print('🗄️ Querying items for subcategory ID: $subcategoryId');
    
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'subcategory_id = ?',
      whereArgs: [subcategoryId],
      orderBy: 'english ASC',  // Changed from 'en' to 'english'
    );
    
    print('🗄️ Found ${maps.length} items for subcategory $subcategoryId');
    for (final map in maps.take(3)) { // Show first 3 for debugging
      print('🗄️ Item: ID ${map['id']}, English: ${map['english']}, Vietnamese: ${map['vietnamese']}');  // Changed from 'en'/'vi' to 'english'/'vietnamese'
    }
    
    final items = List.generate(maps.length, (i) => Phrase.fromMap(maps[i]));
    return items;
  }

  Future<List<Phrase>> searchItems(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'english LIKE ? OR vietnamese LIKE ? OR myanmar LIKE ?',  // Changed from 'en'/'vi'/'my' to 'english'/'vietnamese'/'myanmar'
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Phrase.fromMap(maps[i]));
  }

  Future<List<Phrase>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'lastUsed DESC',
    );
    return List.generate(maps.length, (i) => Phrase.fromMap(maps[i]));
  }

  Future<List<Phrase>> getRecentlyUsed() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      orderBy: 'lastUsed DESC',
      limit: 20,
    );
    return List.generate(maps.length, (i) => Phrase.fromMap(maps[i]));
  }

  Future<void> toggleFavorite(int itemId) async {
    final db = await database;
    final item = await db.query(
      'items',
      where: 'id = ?',
      whereArgs: [itemId],
    );
    
    if (item.isNotEmpty) {
      final currentFavorite = item.first['isFavorite'] == 1;
      await db.update(
        'items',
        {'isFavorite': currentFavorite ? 0 : 1},
        where: 'id = ?',
        whereArgs: [itemId],
      );
    }
  }

  Future<void> updateLastUsed(int itemId) async {
    final db = await database;
    await db.update(
      'items',
      {'lastUsed': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  /// Clear all data (useful for testing or complete refresh)
  Future<void> clearAllData() async {
    final db = await database;
    await db.execute('DELETE FROM items');
    await db.execute('DELETE FROM subcategories');
    await db.execute('DELETE FROM categories');
  }

  /// Get total count of items
  Future<int> getTotalItemsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM items');
    return result.first['count'] as int;
  }

  /// Get total count of categories
  Future<int> getTotalCategoriesCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM categories');
    return result.first['count'] as int;
  }

  /// Get total count of subcategories
  Future<int> getTotalSubcategoriesCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM subcategories');
    return result.first['count'] as int;
  }

  /// Get available data packs (categories)
  Future<List<String>> getAvailableDataPacks() async {
    final db = await database;
    final results = await db.query('categories', columns: ['name']);
    return results.map((row) => row['name'] as String).toList();
  }

  /// Debug method: Get all database contents for troubleshooting
  Future<Map<String, dynamic>> getDatabaseDebugInfo() async {
    final db = await database;
    
    // Get all categories
    final categories = await db.query('categories');
    
    // Get all subcategories
    final subcategories = await db.query('subcategories');
    
    // Get all items
    final items = await db.query('items');
    
    // Get subcategories for each category
    final categorySubcategoryMap = <int, List<Map<String, dynamic>>>{};
    for (final category in categories) {
      final categoryId = category['id'] as int;
      final subcats = await db.query(
        'subcategories',
        where: 'category_id = ?',
        whereArgs: [categoryId],
      );
      categorySubcategoryMap[categoryId] = subcats;
    }
    
    // Get items for each subcategory
    final subcategoryItemMap = <int, List<Map<String, dynamic>>>{};
    for (final subcategory in subcategories) {
      final subcategoryId = subcategory['id'] as int;
      final items = await db.query(
        'items',
        where: 'subcategory_id = ?',
        whereArgs: [subcategoryId],
      );
      subcategoryItemMap[subcategoryId] = items;
    }
    
    return {
      'categories': categories,
      'subcategories': subcategories,
      'items': items,
      'categorySubcategoryMap': categorySubcategoryMap,
      'subcategoryItemMap': subcategoryItemMap,
    };
  }

  /// Check if database has actual data
  Future<bool> hasData() async {
    final db = await database;
    
    // Check categories
    final categoryCount = await db.rawQuery('SELECT COUNT(*) as count FROM categories');
    final categories = categoryCount.first['count'] as int;
    
    // Check subcategories
    final subcategoryCount = await db.rawQuery('SELECT COUNT(*) as count FROM subcategories');
    final subcategories = subcategoryCount.first['count'] as int;
    
    // Check items
    final itemCount = await db.rawQuery('SELECT COUNT(*) as count FROM items');
    final items = itemCount.first['count'] as int;
    
    print('🗄️ Database contents check:');
    print('🗄️   Categories: $categories');
    print('🗄️   Subcategories: $subcategories');
    print('🗄️   Items: $items');
    
    return categories > 0 && subcategories > 0 && items > 0;
  }

  /// Force database refresh by clearing and reloading
  Future<void> forceRefresh() async {
    print('🔄 Force refreshing database...');
    await clearAllData();
    print('🔄 Database cleared, ready for fresh data');
  }

  /// Check current database contents (for debugging)
  Future<void> debugDatabaseContents() async {
    final db = await database;
    
    // Check categories
    final categoryCount = await db.rawQuery('SELECT COUNT(*) as count FROM categories');
    final categories = categoryCount.first['count'] as int;
    
    // Check subcategories
    final subcategoryCount = await db.rawQuery('SELECT COUNT(*) as count FROM subcategories');
    final subcategories = subcategoryCount.first['count'] as int;
    
    // Check items
    final itemCount = await db.rawQuery('SELECT COUNT(*) as count FROM items');
    final items = itemCount.first['count'] as int;
    
    print('🗄️ Database contents check:');
    print('🗄️   Categories: $categories');
    print('🗄️   Subcategories: $subcategories');
    print('🗄️   Items: $items');
    
    // Show some sample items
    if (items > 0) {
      final sampleItems = await db.query('items', limit: 3);
      print('🗄️ Sample items:');
      for (final item in sampleItems) {
        print('🗄️     ID: ${item['id']}, English: ${item['english']}, Subcategory: ${item['subcategory_id']}');  // Changed from 'en' to 'english'
      }
    }
  }
}
