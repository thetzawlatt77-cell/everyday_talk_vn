import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/admob_service.dart';

class BannerAdWidget extends StatefulWidget {
  final String adUnitId;
  final double? height;
  final AdSize? adSize;
  final String? screenName; // Add screen name for debugging

  const BannerAdWidget({
    super.key,
    required this.adUnitId,
    this.height,
    this.adSize,
    this.screenName,
  });

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadAd() {
    try {
      final screenInfo = widget.screenName != null ? ' on ${widget.screenName}' : '';
      print('🚀 Loading banner ad with ID: ${widget.adUnitId}$screenInfo');
      _bannerAd = BannerAd(
        adUnitId: widget.adUnitId,
        size: widget.adSize ?? AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            final screenInfo = widget.screenName != null ? ' on ${widget.screenName}' : '';
            print('✅ Banner ad loaded successfully for ID: ${widget.adUnitId}$screenInfo');
            setState(() {
              _isLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            print('❌ Banner ad failed to load for ID: ${widget.adUnitId}');
            print('❌ Error details: $error');
            ad.dispose();
          },
          onAdOpened: (ad) {
            print('🔓 Banner ad opened for ID: ${widget.adUnitId}');
          },
          onAdClosed: (ad) {
            print('🔒 Banner ad closed for ID: ${widget.adUnitId}');
          },
        ),
      );

      print('📱 Starting to load banner ad...');
      _bannerAd!.load();
    } catch (e) {
      print('❌ Error creating banner ad for ID: ${widget.adUnitId}');
      print('❌ Exception: $e');
      // Don't crash the app if ad creation fails
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return Container(
        height: widget.height ?? 50,
        color: Colors.grey[200],
        child: const Center(
          child: Text(
            'Loading Ad...',
            style: TextStyle(fontSize: 12),
          ),
        ),
      );
    }

    return Container(
      height: widget.height ?? 50,
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
