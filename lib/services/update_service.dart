import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../services/json_data_service.dart';
import '../models/update_info.dart';

class UpdateService {
  // GitHub-based update system
  static const String _baseUrl = 'https://raw.githubusercontent.com/thetzawlatt77-cell/phrasepacks/main';
  static const String _versionEndpoint = '/version.json';
  
  final DatabaseService _databaseService;
  final JsonDataService _jsonDataService;

  UpdateService({
    required DatabaseService databaseService,
    required JsonDataService jsonDataService,
  })  : _databaseService = databaseService,
        _jsonDataService = jsonDataService;

  /// Check if this is the first time the app is launched
  Future<bool> isFirstLaunch() async {
    try {
      final categories = await _databaseService.getCategories();
      return categories.isEmpty;
    } catch (e) {
      return true; // Assume first launch if there's an error
    }
  }

  /// Check if internet connection is available
  Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  /// Download all JSON data from GitHub on first launch
  Future<void> downloadInitialData() async {
    try {
      // Check internet connection first
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection available. Please check your network settings and try again.');
      }

      print('Downloading initial data from GitHub...');
      
      final availablePacks = _jsonDataService.getAvailablePacks();
      
      for (final packName in availablePacks) {
        await _downloadAndProcessPack(packName);
      }
      
      print('Initial data download completed successfully!');
    } catch (e) {
      print('Error downloading initial data: $e');
      rethrow;
    }
  }

  /// Download and process a single data pack
  Future<void> _downloadAndProcessPack(String packName) async {
    try {
      print('Downloading pack: $packName');
      
      // Download JSON from GitHub
      final jsonData = await _downloadJsonFromGitHub(packName);
      print('Downloaded JSON for $packName: ${jsonData.keys.join(', ')}');
      
      // Parse and store in database
      await _syncPackData(jsonData, packName);
      
      print('Successfully processed pack: $packName');
    } catch (e) {
      print('Error processing pack $packName: $e');
      rethrow;
    }
  }

  /// Download JSON file from GitHub
  Future<Map<String, dynamic>> _downloadJsonFromGitHub(String packName) async {
    final url = '$_baseUrl/$packName.json';
    print('Downloading from: $url');
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final jsonString = response.body;
      return json.decode(jsonString) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to download $packName.json: ${response.statusCode}');
    }
  }

  /// Check for updates and sync if available
  Future<void> checkForUpdates() async {
    try {
      print('Checking for updates...');
      
      final updateInfo = await _checkForUpdates();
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
          await _syncAllPacks(packsToUpdate);
          
          // Update the last update timestamp
          await _setLastUpdateTime(DateTime.now());
          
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

  /// Check for updates by comparing with GitHub (returns UpdateInfo for external use)
  Future<UpdateInfo?> checkForUpdatesInfo() async {
    return await _checkForUpdates();
  }

  /// Check for updates by comparing with GitHub
  Future<UpdateInfo?> _checkForUpdates() async {
    try {
      // For now, we'll implement a simple version check
      // In the future, you could check commit hashes or version files
      final versionResponse = await http.get(Uri.parse('$_baseUrl/version.json'));
      
      if (versionResponse.statusCode == 200) {
        final versionData = json.decode(versionResponse.body) as Map<String, dynamic>;
        // Implement version comparison logic here
        return UpdateInfo(
          dbVersion: 1, // For now, assume version 1
          packs: [], // No new packs for now
          lastUpdated: DateTime.now(),
        );
      }
    } catch (e) {
      print('Error checking for updates: $e');
    }
    return null;
  }

  /// Sync all packs with the database
  Future<void> _syncAllPacks(List<DataPackInfo> packs) async {
    for (final pack in packs) {
      try {
        await _downloadAndProcessPack(pack.id);
        print('Successfully synced pack: ${pack.id}');
      } catch (e) {
        print('Error syncing pack ${pack.id}: $e');
        // Continue with other packs even if one fails
      }
    }
  }

  /// Public method to sync all packs (used by DataInitializationService)
  Future<void> syncAllPacks(List<DataPackInfo> packs) async {
    await _syncAllPacks(packs);
  }

  /// Set the last update time
  Future<void> _setLastUpdateTime(DateTime time) async {
    // Store in shared preferences or database
    print('Last update time set to: $time');
  }

  /// Public method to set last update time (used by DataInitializationService)
  Future<void> setLastUpdateTime(DateTime time) async {
    await _setLastUpdateTime(time);
  }

  /// Download and sync a specific data pack
  Future<bool> downloadAndSyncPack(DataPackInfo packInfo) async {
    try {
      print('Downloading pack: ${packInfo.id} (v${packInfo.version})');
      
      // Download the JSON pack
      final response = await http.get(Uri.parse(packInfo.url));
      if (response.statusCode != 200) {
        print('Failed to download pack ${packInfo.id}');
        return false;
      }

      final jsonData = json.decode(response.body);
      
      // Parse and insert the data
      await _syncPackData(jsonData, packInfo.id);
      
      // Download associated assets (audio, images)
      await _downloadPackAssets(jsonData, packInfo.id);
      
      print('Successfully synced pack: ${packInfo.id}');
      return true;
    } catch (e) {
      print('Error downloading pack ${packInfo.id}: $e');
      return false;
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
      print('Error syncing pack data: $e');
      rethrow;
    }
  }

  /// Download pack assets (audio, images)
  Future<void> _downloadPackAssets(Map<String, dynamic> jsonData, String packId) async {
    try {
      final items = jsonData['items'] as List?;
      if (items == null) return;

      for (final item in items) {
        // Download audio files
        final audio = item['audio'] as Map<String, dynamic>?;
        if (audio != null) {
          await _downloadAudioFile(audio['vi'], 'vi'); // Vietnamese audio
          await _downloadAudioFile(audio['en'], 'en'); // English audio
          await _downloadAudioFile(audio['my'], 'my'); // Myanmar audio
        }

        // Download image files
        final image = item['image'] as String?;
        if (image != null) {
          await _downloadImageFile(image);
        }
      }
    } catch (e) {
      print('Error downloading pack assets: $e');
      // Continue even if some assets fail to download
    }
  }

  /// Download a single audio file
  Future<void> _downloadAudioFile(String? audioUrl, String language) async {
    if (audioUrl == null || audioUrl.isEmpty) return;
    
    try {
      final response = await http.get(Uri.parse(audioUrl));
      if (response.statusCode == 200) {
        // Save to local cache directory
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${language}.mp3';
        final file = File('${await _getCacheDirectory()}/audio/$fileName');
        await file.create(recursive: true);
        await file.writeAsBytes(response.bodyBytes);
        print('Downloaded audio: $fileName');
      }
    } catch (e) {
      print('Error downloading audio file: $e');
    }
  }

  /// Download a single image file
  Future<void> _downloadImageFile(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return;
    
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        // Save to local cache directory
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${await _getCacheDirectory()}/images/$fileName');
        await file.create(recursive: true);
        await file.writeAsBytes(response.bodyBytes);
        print('Downloaded image: $fileName');
      }
    } catch (e) {
      print('Error downloading image file: $e');
    }
  }

  /// Get the app's cache directory
  Future<String> _getCacheDirectory() async {
    // For now, use a simple cache directory
    // In production, you'd use path_provider package
    return './cache';
  }

  /// Get last update timestamp
  Future<DateTime?> getLastUpdateTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = prefs.getInt('last_update_timestamp');
      return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
    } catch (e) {
      print('Error getting last update time: $e');
      return null;
    }
  }
}
