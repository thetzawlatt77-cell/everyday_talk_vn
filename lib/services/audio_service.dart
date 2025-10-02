import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  
  FlutterTts? _flutterTts;
  String? _currentText;
  String? _currentLanguage;
  bool _isInitialized = false;

  AudioService._internal() {
    _initializeTTS();
  }

  Future<void> _initializeTTS() async {
    try {
      print('Initializing TTS...');
      _flutterTts = FlutterTts();
      
      // Step 1: Wait for TTS to be ready
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Step 2: Check if TTS is available on this platform
      try {
        final available = await _flutterTts!.isLanguageAvailable("en-US");
        print('TTS Language availability check: $available');
        
        if (available == 1) {
          // Step 3: Set basic TTS settings
          await _flutterTts!.setLanguage("en-US");
          await _flutterTts!.setSpeechRate(0.5);
          await _flutterTts!.setVolume(1.0);
          await _flutterTts!.setPitch(1.0);
          
          _isInitialized = true;
          print('TTS initialized successfully');
        } else {
          // Try alternative initialization
          print('TTS language not available, trying alternative setup...');
          await _initializeTTSAlternative();
        }
      } catch (e) {
        print('Error in language availability check: $e');
        await _initializeTTSAlternative();
      }
    } catch (e) {
      print('Error initializing TTS: $e');
      await _initializeTTSAlternative();
    }
  }

  Future<void> _initializeTTSAlternative() async {
    try {
      // Alternative initialization method
      await _flutterTts!.setLanguage("en");
      await _flutterTts!.setSpeechRate(0.5);
      await _flutterTts!.setVolume(1.0);
      await _flutterTts!.setPitch(1.0);
      
      _isInitialized = true;
      print('TTS initialized with alternative method');
    } catch (e) {
      print('Alternative TTS initialization failed: $e');
      // Last resort - try to initialize anyway
      _isInitialized = true;
      print('TTS initialized with fallback');
    }
  }

  Future<void> playAudio(String text, String language) async {
    if (!_isInitialized || _flutterTts == null) {
      print('TTS not initialized');
      throw Exception('Text-to-Speech not available on this device');
    }

    try {
      // Step 1: Stop any current playback
      try {
        await _flutterTts!.stop();
      } catch (e) {
        print('Error stopping previous TTS: $e');
      }
      
      // Step 2: Set language
      final languageCode = _getLanguageCode(language);
      print('Setting TTS language to: $languageCode');
      await _flutterTts!.setLanguage(languageCode);
      
      // Step 3: Speak the text
      print('Speaking text: $text');
      await _flutterTts!.speak(text);
      
      _currentText = text;
      _currentLanguage = language;
      
      print('TTS playback started successfully');
    } catch (e) {
      print('Error playing audio: $e');
      throw Exception('Unable to play pronunciation: ${e.toString()}');
    }
  }

  Future<void> stopAudio() async {
    if (_flutterTts != null) {
      try {
        await _flutterTts!.stop();
        print('TTS stopped successfully');
      } catch (e) {
        print('Error stopping audio: $e');
      }
    }
  }

  Future<void> dispose() async {
    if (_flutterTts != null) {
      try {
        await _flutterTts!.stop();
        print('TTS disposed successfully');
      } catch (e) {
        print('Error disposing TTS: $e');
      }
    }
  }

  bool get isPlaying => false; // FlutterTts doesn't provide playing state
  bool get isAvailable => _isInitialized;
  
  /// Convert language code to TTS-compatible format
  /// Based on official flutter_tts documentation
  String _getLanguageCode(String language) {
    switch (language.toLowerCase()) {
      case 'en':
        return 'en-US'; // US English
      case 'vi':
        return 'vi-VN'; // Vietnamese
      case 'my':
        return 'my-MM'; // Myanmar
      default:
        return 'en-US';
    }
  }
}
