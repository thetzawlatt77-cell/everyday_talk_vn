import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class AdMobService {
  // Test ad unit IDs for development (replace with real ones for production)
  static const String _testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111'; // Google's test banner ad
  
  // Platform-specific banner ad unit IDs
  static const String _androidBannerAdUnitId = 'ca-app-pub-7326763160413413/6195480828';
  static const String _iosBannerAdUnitId = 'ca-app-pub-7326763160413413/6401727904';
  
  // Platform-specific app IDs
  static const String _androidAppId = 'ca-app-pub-7326763160413413~5926536442';
  static const String _iosAppId = 'ca-app-pub-7326763160413413~5624635186';
  
  static bool _isInitialized = false;
  static bool _useTestAds = true; // Set to false for production

  // Initialize AdMob
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      print('✅ AdMob initialized successfully');
    } catch (e) {
      print('❌ Error initializing AdMob: $e');
      // Don't rethrow the error to prevent app crash
      // The app can still function without ads
    }
  }

  // Get banner ad unit ID based on platform
  static String get bannerAdUnitId {
    if (_useTestAds) {
      print('🧪 Using TEST banner ad unit ID: $_testBannerAdUnitId');
      return _testBannerAdUnitId;
    }
    
    final platform = Platform.isAndroid ? 'Android' : Platform.isIOS ? 'iOS' : 'Other';
    final adUnitId = Platform.isAndroid ? _androidBannerAdUnitId : Platform.isIOS ? _iosBannerAdUnitId : _androidBannerAdUnitId;
    print('🌍 Platform detected: $platform');
    print('🎯 Using PRODUCTION banner ad unit ID: $adUnitId');
    return adUnitId;
  }
  
  // Get app ID based on platform
  static String get appId {
    if (Platform.isAndroid) {
      return _androidAppId;
    } else if (Platform.isIOS) {
      return _iosAppId;
    }
    // Fallback for web/other platforms
    return _androidAppId;
  }
  
  // Check if AdMob is initialized
  static bool get isInitialized => _isInitialized;
  
  // Toggle between test and production ads
  static void setUseTestAds(bool useTestAds) {
    _useTestAds = useTestAds;
    print('🔄 AdMob test mode: ${_useTestAds ? "ON" : "OFF"}');
  }
  
  // Check if using test ads
  static bool get isUsingTestAds => _useTestAds;
}
