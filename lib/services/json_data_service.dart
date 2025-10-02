import 'dart:convert';
import '../models/category.dart';
import '../models/subcategory.dart';
import '../models/phrase.dart';

class JsonDataService {
  /// Parse categories from JSON data
  List<Category> parseCategories(Map<String, dynamic> jsonData, String packName) {
    print('Parsing categories for pack: $packName');
    print('JSON data keys: ${jsonData.keys.join(', ')}');
    
    final List<Category> categories = [];
    
    // Create a category based on the pack name
    final categoryName = jsonData['category'] as String? ?? 'General';
    print('Category name: $categoryName');
    
    // Assign unique ID based on pack name
    int categoryId;
    switch (packName) {
      case 'restaurant':
        categoryId = 1;
        break;
      case 'shopping':
        categoryId = 2;
        break;
      case 'transport':
        categoryId = 3;
        break;
      case 'emergency':
        categoryId = 4;
        break;
      case 'greetings':
        categoryId = 5;
        break;
      default:
        categoryId = 1; // fallback
    }
    
    final category = Category(
      id: categoryId,
      name: categoryName,
    );
    categories.add(category);
    
    print('Created category: ID $categoryId, Name: $categoryName');
    return categories;
  }

  /// Parse subcategories from JSON data
  List<Subcategory> parseSubcategories(Map<String, dynamic> jsonData, String packName) {
    print('Parsing subcategories for pack: $packName');
    
    final List<Subcategory> subcategories = [];
    
    // Get the category ID for this pack
    int categoryId;
    switch (packName) {
      case 'restaurant':
        categoryId = 1;
        break;
      case 'shopping':
        categoryId = 2;
        break;
      case 'transport':
        categoryId = 3;
        break;
      case 'emergency':
        categoryId = 4;
        break;
      case 'greetings':
        categoryId = 5;
        break;
      default:
        categoryId = 1; // fallback
    }
    
    print('Category ID for $packName: $categoryId');
    
    if (jsonData.containsKey('subcategories')) {
      final subcategoriesList = jsonData['subcategories'] as List;
      print('Found ${subcategoriesList.length} subcategories in JSON');
      
      for (final subcategoryData in subcategoriesList) {
        // Use the JSON ID directly since it's already unique
        final subcategoryId = subcategoryData['id'] as int;
        
        // Create subcategory with the correct category ID
        final subcategory = Subcategory(
          id: subcategoryId,  // Use JSON ID directly
          name: subcategoryData['name'] as String,
          categoryId: categoryId,
        );
        subcategories.add(subcategory);
        print('Created subcategory: ID ${subcategory.id}, Name: ${subcategory.name}, Category: ${subcategory.categoryId}');
      }
    } else {
      print('No subcategories found in JSON data');
    }
    
    return subcategories;
  }

  /// Parse items/phrases from JSON data
  List<Phrase> parseItems(Map<String, dynamic> jsonData) {
    print('Parsing items from JSON data');
    print('JSON data keys: ${jsonData.keys.join(', ')}');
    
    final List<Phrase> items = [];
    
    if (jsonData.containsKey('subcategories')) {
      final subcategoriesList = jsonData['subcategories'] as List;
      print('Found ${subcategoriesList.length} subcategories for items parsing');
      
      for (final subcategoryData in subcategoriesList) {
        final subcategoryId = subcategoryData['id'] as int;
        
        print('Processing subcategory ID: $subcategoryId');
        
        if (subcategoryData.containsKey('items')) {
          final itemsList = subcategoryData['items'] as List;
          print('Found ${itemsList.length} items in subcategory $subcategoryId');
          
          for (final itemData in itemsList) {
            try {
              // Use the JSON ID directly since it's already unique
              final itemId = itemData['id'] as int;
              
              // Convert the new JSON format to our Phrase model
              final phrase = Phrase(
                id: itemId,  // Use JSON ID directly
                subcategoryId: subcategoryId,
                image: null, // No images in new format
                english: itemData['translations']['en'] as String,
                vietnamese: itemData['translations']['vi'] as String,
                myanmar: itemData['translations']['my'] as String,
                audioEn: null, // No audio files in new format
                audioVi: null,
                audioMy: null,
              );
              items.add(phrase);
              print('Created phrase: ID ${phrase.id}, English: ${phrase.english}, Subcategory: ${phrase.subcategoryId}');
            } catch (e) {
              print('Error parsing item: $e');
              print('Item data: $itemData');
            }
          }
        } else {
          print('No items found in subcategory $subcategoryId');
        }
      }
    } else {
      print('No subcategories found in JSON data for items parsing');
    }
    
    print('Total items parsed: ${items.length}');
    return items;
  }

  /// Get available data pack names
  List<String> getAvailablePacks() {
    return [
      'restaurant',
      'shopping',
      'transport',
      'emergency',
      'greetings',
    ];
  }
}
