import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class ExchangeRateService {
  // Google search URL for USD to VND conversion
  static const String _googleSearchUrl = 'https://www.google.com/search?q=usd+to+vnd';
  
  // Fallback APIs for when Google search fails
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest/USD';
  static const String _fallbackUrl = 'https://open.er-api.com/v6/latest/USD';
  
  static ExchangeRate? _cachedRate;
  static DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(minutes: 15); // Cache for 15 minutes
  
  static Future<ExchangeRate> getExchangeRate() async {
    // Check if we have a valid cached rate
    if (_cachedRate != null && _lastFetchTime != null) {
      final timeSinceLastFetch = DateTime.now().difference(_lastFetchTime!);
      if (timeSinceLastFetch < _cacheDuration) {
        print('📊 Using cached exchange rate: ${_cachedRate!.usdToVnd}');
        return _cachedRate!;
      }
    }
    
    try {
      // Try Google search first (most accurate - same as your screenshot)
      final googleRate = await _fetchFromGoogleSearch();
      if (googleRate != null) {
        _cachedRate = googleRate;
        _lastFetchTime = DateTime.now();
        print('✅ Using Google search rate: ${googleRate.usdToVnd}');
        return googleRate;
      }
      
      // Try primary API as fallback
      final rate = await _fetchFromPrimaryAPI();
      if (rate != null) {
        _cachedRate = rate;
        _lastFetchTime = DateTime.now();
        print('✅ Using ExchangeRate-API rate: ${rate.usdToVnd}');
        return rate;
      }
      
      // Fallback to secondary API
      final fallbackRate = await _fetchFromFallbackAPI();
      if (fallbackRate != null) {
        _cachedRate = fallbackRate;
        _lastFetchTime = DateTime.now();
        print('✅ Using Open Exchange Rates: ${fallbackRate.usdToVnd}');
        return fallbackRate;
      }
      
      // Return cached rate if available, otherwise throw error
      if (_cachedRate != null) {
        print('⚠️ Using stale cached rate due to API failure');
        return _cachedRate!;
      }
      
      throw Exception('Unable to fetch exchange rates from all sources');
      
    } catch (e) {
      print('❌ Error fetching exchange rate: $e');
      
      // Return cached rate if available
      if (_cachedRate != null) {
        print('⚠️ Using stale cached rate due to error');
        return _cachedRate!;
      }
      
      // Return a default rate as last resort
      return ExchangeRate(
        usdToVnd: 24500.0,
        lastUpdated: DateTime.now(),
        source: 'Default',
        isLive: false,
      );
    }
  }
  
  static Future<ExchangeRate?> _fetchFromGoogleSearch() async {
    try {
      print('🌍 Fetching exchange rate from Google search...');
      
      // Try multiple approaches to get Google's exchange rate
      
      // Approach 1: Try Google Finance API (more reliable)
      try {
        final financeResponse = await http.get(
          Uri.parse('https://www.google.com/finance/quote/USD-VND'),
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
            'Accept-Language': 'en-US,en;q=0.5',
            'Referer': 'https://www.google.com/',
          },
        ).timeout(const Duration(seconds: 10));
        
        if (financeResponse.statusCode == 200) {
          final html = financeResponse.body;
          print('📄 Google Finance HTML received, parsing for exchange rate...');
          
          // Look for exchange rate in Google Finance
          final patterns = [
            RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d+)?)\s*VND', caseSensitive: false),
            RegExp(r'USD/VND[^>]*>([\d,]+\.?\d*)', caseSensitive: false),
            RegExp(r'data-last-price="([\d,]+\.?\d*)"', caseSensitive: false),
          ];
          
          for (int i = 0; i < patterns.length; i++) {
            final pattern = patterns[i];
            final match = pattern.firstMatch(html);
            
            if (match != null) {
              final rateString = match.group(1)?.replaceAll(',', '');
              if (rateString != null) {
                final rate = double.tryParse(rateString);
                if (rate != null && rate >= 20000 && rate <= 30000) {
                  print('🎯 Google Finance rate found (pattern ${i + 1}): $rate');
                  return ExchangeRate(
                    usdToVnd: rate,
                    lastUpdated: DateTime.now(),
                    source: 'Google Finance',
                    isLive: true,
                  );
                }
              }
            }
          }
        }
      } catch (e) {
        print('⚠️ Google Finance approach failed: $e');
      }
      
      // Approach 2: Try Yahoo Finance (more reliable than Google search)
      try {
        final yahooResponse = await http.get(
          Uri.parse('https://query1.finance.yahoo.com/v8/finance/chart/USDVND=X'),
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          },
        ).timeout(const Duration(seconds: 10));
        
        if (yahooResponse.statusCode == 200) {
          final data = json.decode(yahooResponse.body);
          final chart = data['chart'] as Map<String, dynamic>;
          final result = chart['result'] as List<dynamic>;
          
          if (result.isNotEmpty) {
            final firstResult = result[0] as Map<String, dynamic>;
            final meta = firstResult['meta'] as Map<String, dynamic>;
            final regularMarketPrice = meta['regularMarketPrice'] as double;
            
            if (regularMarketPrice >= 20000 && regularMarketPrice <= 30000) {
              print('🎯 Yahoo Finance rate found: $regularMarketPrice');
              return ExchangeRate(
                usdToVnd: regularMarketPrice,
                lastUpdated: DateTime.now(),
                source: 'Yahoo Finance (Google Data)',
                isLive: true,
              );
            }
          }
        }
      } catch (e) {
        print('⚠️ Yahoo Finance approach failed: $e');
      }
      
      // Approach 3: Try Google search with different headers
      try {
        final response = await http.get(
          Uri.parse(_googleSearchUrl),
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'Accept-Language': 'en-US,en;q=0.9',
            'Accept-Encoding': 'gzip, deflate, br',
            'DNT': '1',
            'Connection': 'keep-alive',
            'Upgrade-Insecure-Requests': '1',
            'Sec-Fetch-Dest': 'document',
            'Sec-Fetch-Mode': 'navigate',
            'Sec-Fetch-Site': 'none',
            'Cache-Control': 'max-age=0',
          },
        ).timeout(const Duration(seconds: 15));
        
        if (response.statusCode == 200) {
          final html = response.body;
          print('📄 Google search HTML received, parsing for exchange rate...');
          
          // Check if we got a bot challenge page
          if (html.contains('JavaScript') || html.contains('Enable JavaScript') || html.contains('captcha')) {
            print('⚠️ Google detected bot request, showing challenge page');
            return null;
          }
          
          // Look for exchange rate patterns
          final patterns = [
            RegExp(r'1\s+United\s+States\s+Dollar\s+equals\s+([\d,]+\.?\d*)\s+Vietnamese\s+dong', caseSensitive: false),
            RegExp(r'1\s+USD\s*=\s*([\d,]+\.?\d*)\s*VND', caseSensitive: false),
            RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d+)?)\s*VND', caseSensitive: false),
          ];
          
          for (int i = 0; i < patterns.length; i++) {
            final pattern = patterns[i];
            final match = pattern.firstMatch(html);
            
            if (match != null) {
              final rateString = match.group(1)?.replaceAll(',', '');
              if (rateString != null) {
                final rate = double.tryParse(rateString);
                if (rate != null && rate >= 20000 && rate <= 30000) {
                  print('🎯 Google search rate found (pattern ${i + 1}): $rate');
                  return ExchangeRate(
                    usdToVnd: rate,
                    lastUpdated: DateTime.now(),
                    source: 'Google Search',
                    isLive: true,
                  );
                }
              }
            }
          }
          
          print('⚠️ Could not parse rate from Google search HTML');
        } else {
          print('❌ Google search failed with status: ${response.statusCode}');
        }
      } catch (e) {
        print('⚠️ Google search approach failed: $e');
      }
      
      print('❌ All Google approaches failed, will use fallback APIs');
      return null;
      
    } catch (e) {
      print('❌ Google search API failed: $e');
      return null;
    }
  }
  
  static Future<ExchangeRate?> _fetchFromPrimaryAPI() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl))
          .timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        final vndRate = rates['VND'] as double;
        
        return ExchangeRate(
          usdToVnd: vndRate,
          lastUpdated: DateTime.parse(data['time_last_updated_utc']),
          source: 'ExchangeRate-API',
          isLive: true,
        );
      }
    } catch (e) {
      print('❌ Primary API failed: $e');
    }
    return null;
  }
  
  static Future<ExchangeRate?> _fetchFromFallbackAPI() async {
    try {
      final response = await http.get(Uri.parse(_fallbackUrl))
          .timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        final vndRate = rates['VND'] as double;
        
        return ExchangeRate(
          usdToVnd: vndRate,
          lastUpdated: DateTime.now(),
          source: 'Open Exchange Rates',
          isLive: true,
        );
      }
    } catch (e) {
      print('❌ Fallback API failed: $e');
    }
    return null;
  }
  
  static String formatCurrency(double amount, String currency) {
    if (currency == 'VND') {
      return '${amount.toStringAsFixed(0)} VND';
    } else if (currency == 'USD') {
      return '\$${amount.toStringAsFixed(2)}';
    }
    return amount.toStringAsFixed(2);
  }
  
  static String formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    }
  }
}

class ExchangeRate {
  final double usdToVnd;
  final DateTime lastUpdated;
  final String source;
  final bool isLive;
  
  ExchangeRate({
    required this.usdToVnd,
    required this.lastUpdated,
    required this.source,
    required this.isLive,
  });
  
  // Convenience getters
  double get vndToUsd => 1 / usdToVnd;
  
  // Format methods
  String get formattedUsdToVnd => ExchangeRateService.formatCurrency(usdToVnd, 'VND');
  String get formattedVndToUsd => ExchangeRateService.formatCurrency(vndToUsd, 'USD');
  String get formattedLastUpdated => ExchangeRateService.formatLastUpdated(lastUpdated);
  
  // Status indicator
  String get statusText => isLive ? 'Live' : 'Cached';
  Color get statusColor => isLive ? Colors.green : Colors.orange;
}
