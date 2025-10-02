import '../services/database_service.dart';
import '../services/json_data_service.dart';
import '../services/update_service.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';

import '../models/category.dart';
import '../models/subcategory.dart';
import '../models/phrase.dart';


class DataInitializationService {
  final DatabaseService _databaseService;
  final JsonDataService _jsonDataService;
  final UpdateService _updateService;

  DataInitializationService({
    required DatabaseService databaseService,
    required JsonDataService jsonDataService,
    required UpdateService updateService,
  })  : _databaseService = databaseService,
        _jsonDataService = jsonDataService,
        _updateService = updateService;

  /// Initialize the database with all available data packs
  Future<void> initializeDatabase() async {
    try {
      // Check if this is the first launch
      final isFirstLaunch = await _updateService.isFirstLaunch();
      
      if (isFirstLaunch) {
        print('First launch detected. Checking internet connection...');
        
        // Check if we have internet connection
        if (await _updateService.hasInternetConnection()) {
          print('Internet connection available. Downloading data from GitHub...');
          await _updateService.downloadInitialData();
        } else {
          print('No internet connection available. Cannot download initial data.');
          throw Exception('Internet connection required for first launch. Please connect to the internet and try again.');
        }
      } else {
        print('App has been used before. Checking for updates...');
        // Check for updates in the background
        _updateService.checkForUpdates();
      }
      
      // Verify that data was actually loaded
      final categories = await _databaseService.getCategories();
      if (categories.isEmpty) {
        print('Warning: Database is empty after initialization. Attempting to reload data...');
        if (await _updateService.hasInternetConnection()) {
          await _updateService.downloadInitialData();
        } else {
          print('Cannot reload data - no internet connection available.');
        }
      }
      
      print('Database initialization completed successfully!');
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  /// Check for updates and sync if available
  Future<void> checkForUpdates() async {
    try {
      print('Checking for updates...');
      
      final updateInfo = await _updateService.checkForUpdatesInfo();
      if (updateInfo == null) {
        print('No updates available or no internet connection');
        return;
      }

      if (updateInfo.hasNewPacks) {
        print('Found ${updateInfo.packs.length} new/updated packs');
        
        // Get current pack IDs to determine what needs updating
        final currentPackIds = _jsonDataService.getAvailablePacks();
        final packsToUpdate = updateInfo.getPacksToUpdate(currentPackIds);
        
        if (packsToUpdate.isNotEmpty) {
          print('Updating ${packsToUpdate.length} packs...');
          await _updateService.syncAllPacks(packsToUpdate);
          
          // Update the last update timestamp
          await _updateService.setLastUpdateTime(DateTime.now());
          
          print('Update completed successfully!');
        } else {
          print('All packs are up to date');
        }
      } else {
        print('No new packs available');
      }
    } catch (e) {
      print('Error checking for updates: $e');
      // Don't rethrow - updates are optional
    }
  }

  /// Update the database with new data packs
  Future<void> updateDatabase() async {
    try {
      print('Updating database with latest data packs...');
      
      // Clear existing data
      await _databaseService.clearAllData();
      
      // Reload all data packs
      await initializeDatabase();
      
      print('Database update completed successfully!');
    } catch (e) {
      print('Error updating database: $e');
      rethrow;
    }
  }

  /// Force refresh the database (useful for development/testing)
  Future<void> forceRefreshDatabase() async {
    try {
      print('Force refreshing database...');
      await _databaseService.clearAllData();
      await _updateService.downloadInitialData();
      print('Database force refresh completed successfully!');
    } catch (e) {
      print('Error force refreshing database: $e');
      rethrow;
    }
  }

  /// Manually refresh database from GitHub (for debugging)
  Future<void> manualRefreshFromGitHub() async {
    try {
      print('Manually refreshing database from GitHub...');
      
      if (!await _updateService.hasInternetConnection()) {
        throw Exception('No internet connection available');
      }
      
      await _updateService.downloadInitialData();
      print('Manual refresh completed successfully!');
    } catch (e) {
      print('Error during manual refresh: $e');
      rethrow;
    }
  }

  /// Load data from local assets (for testing)
  Future<void> loadFromLocalAssets() async {
    try {
      print('Loading data from local assets...');
      
      // Clear existing data first
      await _databaseService.clearAllData();
      
      // Load each pack from local assets
      final packs = ['restaurant', 'shopping', 'transport', 'emergency', 'greetings'];
      
      for (final packName in packs) {
        print('Loading pack: $packName');
        
        // Load JSON from assets
        final jsonString = await rootBundle.loadString('assets/data/$packName.json');
        final jsonData = json.decode(jsonString);
        
        // Parse and store in database
        await _syncPackData(jsonData, packName);
        
        // Debug: Check database contents after each pack
        await _databaseService.debugDatabaseContents();
        
        print('Successfully loaded pack: $packName');
      }
      
      print('All local assets loaded successfully!');
    } catch (e) {
      print('Error loading from local assets: $e');
      rethrow;
    }
  }

  /// Sync pack data with local database
  Future<void> _syncPackData(Map<String, dynamic> jsonData, String packId) async {
    try {
      print('Syncing pack $packId with data: ${jsonData.keys.join(', ')}');
      
      // Parse categories, subcategories, and items
      final categories = _jsonDataService.parseCategories(jsonData, packId);
      final subcategories = _jsonDataService.parseSubcategories(jsonData, packId);
      final items = _jsonDataService.parseItems(jsonData);
      
      print('Parsed $packId: ${categories.length} categories, ${subcategories.length} subcategories, ${items.length} items');

      // Insert/update in database
      await _databaseService.insertCategories(categories);
      print('Inserted ${categories.length} categories for $packId');
      
      await _databaseService.insertSubcategories(subcategories);
      print('Inserted ${subcategories.length} subcategories for $packId');
      
      await _databaseService.insertItems(items);
      print('Inserted ${items.length} items for $packId');
      
      print('Synced $packId: ${categories.length} categories, ${subcategories.length} subcategories, ${items.length} items');
    } catch (e) {
      print('Error syncing pack $packId: $e');
      rethrow;
    }
  }
}
