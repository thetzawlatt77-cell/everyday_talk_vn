import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../services/database_service.dart';
import 'category_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import '../services/data_initialization_service.dart';
import '../services/update_service.dart';
import '../services/feature_data_service.dart';
import '../models/festival.dart';
import '../models/food.dart';
import '../models/exchange_service.dart';
import '../models/tour_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/admob_service.dart';
import '../services/audio_service.dart';
import '../widgets/google_exchange_rate_widget.dart';
import '../services/exchange_rate_service.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List<Category> _categories = [];
  bool _isLoading = true;
  bool _isDownloading = false;
  String _downloadStatus = '';
  bool _hasInternetConnection = false;
  int _currentCarouselIndex = 0;
  late PageController _pageController;
  Timer? _autoPlayTimer;
  
  // Connection state management
  StreamSubscription<bool>? _connectionSubscription;
  Timer? _connectionCheckTimer;
  bool _isCheckingConnection = false;

  // Bottom navigation state
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  


  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _startAutoPlay();
    _initializeConnectionMonitoring();
    _checkNetworkAndLoadCategories();
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _autoPlayTimer?.cancel();
    _connectionSubscription?.cancel();
    _connectionCheckTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && _pageController.hasClients) {
        final nextPage = (_currentCarouselIndex + 1) % 3;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _pauseAutoPlay() {
    _autoPlayTimer?.cancel();
  }

  void _resumeAutoPlay() {
    _startAutoPlay();
  }



  void _initializeConnectionMonitoring() {
    // Start periodic connection checking
    _connectionCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!_isCheckingConnection) {
        _checkConnectionStatus();
      }
    });
    
    // Initial connection check
    _checkConnectionStatus();
  }

  // Method to manually trigger connection check (for user-initiated checks)
  Future<void> _manualConnectionCheck() async {
    if (_isCheckingConnection) return;
    
    // Show immediate feedback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 12),
            Text('Checking internet connection...'),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
    
    await _checkConnectionStatus(isManualCheck: true);
  }

  // Method to handle connection state changes
  void _onConnectionStateChanged(bool newConnectionState) {
    if (mounted && newConnectionState != _hasInternetConnection) {
      setState(() {
        _hasInternetConnection = newConnectionState;
      });
      
      // Trigger UI updates based on connection state
      if (newConnectionState) {
        _onConnectionRestored();
      } else {
        _onConnectionLost();
      }
    }
  }

  void _onConnectionRestored() {
    if (mounted) {
      // Show connection restored notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.wifi, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('✅ Internet connection restored'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      // Offer to refresh data if we have categories
      if (_categories.isNotEmpty) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _offerDataRefresh();
          }
        });
      }
    }
  }

  void _onConnectionLost() {
    if (mounted) {
      // Show connection lost notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('⚠️ Internet connection lost'),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _checkConnectionStatus({bool isManualCheck = false}) async {
    if (_isCheckingConnection) return;
    
    setState(() {
      _isCheckingConnection = true;
    });

    try {
      final updateService = context.read<UpdateService>();
      final hasInternet = await updateService.hasInternetConnection();
      
      if (mounted) {
        final wasConnected = _hasInternetConnection;
        
        // Only update state and show notifications if connection status actually changed
        if (wasConnected != hasInternet) {
          // Use the connection state change handler
          _onConnectionStateChanged(hasInternet);
        } else {
          // Just update the state without showing notifications
          setState(() {
            _hasInternetConnection = hasInternet;
          });
          
          // For manual checks, show current status even if no change
          if (isManualCheck) {
            _showCurrentConnectionStatus(hasInternet);
          }
        }
      }
    } catch (e) {
      print('Error checking connection status: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('❌ Error checking connection: $e'),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingConnection = false;
        });
      }
    }
  }

  // Show current connection status for manual checks
  void _showCurrentConnectionStatus(bool hasInternet) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              hasInternet ? Icons.wifi : Icons.wifi_off,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              hasInternet 
                ? '✅ Internet connection is working'
                : '⚠️ No internet connection available',
            ),
          ],
        ),
        backgroundColor: hasInternet ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _offerDataRefresh() {
    if (!mounted) return;
    
    // Show a subtle offer to refresh data
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.refresh, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Connection restored! Tap refresh to update data.'),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                _refreshData();
              },
              child: const Text(
                'REFRESH',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  Future<void> _refreshData() async {
    if (!_hasInternetConnection) return;
    
    try {
      setState(() {
        _isLoading = true;
      });

      final dataInitService = context.read<DataInitializationService>();
      await dataInitService.forceRefreshDatabase();
      await _loadCategories();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Data refreshed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error refreshing data: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _checkNetworkAndLoadCategories() async {
    try {
      final updateService = context.read<UpdateService>();
      _hasInternetConnection = await updateService.hasInternetConnection();
      await _loadCategories();
    } catch (e) {
      print('Error checking network: $e');
      await _loadCategories();
    }
  }

  Future<void> _loadCategories() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final dbService = context.read<DatabaseService>();
      final dataInitService = context.read<DataInitializationService>();
      
      // Check if we need to download initial data
      final isFirstLaunch = await context.read<UpdateService>().isFirstLaunch();
      
      if (isFirstLaunch) {
        setState(() {
          _isDownloading = true;
          _downloadStatus = 'Downloading data from GitHub...';
        });
        
        try {
          await dataInitService.initializeDatabase();
          setState(() {
            _downloadStatus = 'Data downloaded successfully!';
          });
          
          // Wait a moment to show success message
          await Future.delayed(const Duration(seconds: 1));
        } catch (e) {
          setState(() {
            _downloadStatus = 'Error downloading data: $e';
          });
          // Wait a moment to show error message
          await Future.delayed(const Duration(seconds: 2));
          
          // Show error dialog with retry option
          if (mounted) {
            _showErrorDialog(e.toString());
          }
        }
      }
      
      // Load categories from database
      final categories = await dbService.getCategories();
      
      // Check if database is empty and show warning
      if (categories.isEmpty) {
        print('⚠️ Database is empty after loading categories');
        if (mounted) {
          _showEmptyDatabaseWarning();
        }
      } else {
        print('✅ Loaded ${categories.length} categories from database');
        // Debug: Print each category
        for (final category in categories) {
          print('📱 Category: ID ${category.id}, Name: ${category.name}');
        }
      }
      
      setState(() {
        _categories = categories;
        _isLoading = false;
        _isDownloading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isDownloading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading categories: $e')),
        );
      }
    }
  }

  void _showErrorDialog(String error) {
    String title = 'Download Error';
    String content = 'Failed to download data from GitHub:\n\n$error\n\nPlease check your internet connection and try again.';
    
    // Check if it's a network connectivity issue
    if (error.contains('No internet connection') || error.contains('Failed host lookup')) {
      title = 'No Internet Connection';
      content = 'This app requires an internet connection for the first launch to download phrase data.\n\n'
          'Please:\n'
          '• Check your Wi-Fi or mobile data connection\n'
          '• Make sure you can access websites in your browser\n'
          '• Try again when you have a stable connection';
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _loadCategories(); // Retry
              },
              child: const Text('Retry'),
            ),
          ],
        );
      },
    );
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    
    // Animate the transition
    _animationController.reset();
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Print current categories state
    print('🏗️ Building home screen with ${_categories.length} categories');
    for (final category in _categories) {
      print('🏗️ Building category: ID ${category.id}, Name: ${category.name}');
    }
    
    return Scaffold(
      body: Stack(
        children: [
          _buildCurrentTab(),
          // Glass bottom navigation overlay
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildGlassBottomNavigationBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildMoneyTab();
      case 2:
        return _buildFoodTab();
      case 3:
        return _buildToursTab();
      case 4:
        return _buildFavoritesTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Everyday Talk Vietnam',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
          ),
          actions: [
            // Connection status indicator with animation
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _hasInternetConnection 
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.orange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _hasInternetConnection 
                    ? Colors.green.withValues(alpha: 0.5)
                    : Colors.orange.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      _hasInternetConnection ? Icons.wifi : Icons.wifi_off,
                      key: ValueKey(_hasInternetConnection),
                      color: _hasInternetConnection ? Colors.green[700] : Colors.orange[700],
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _hasInternetConnection ? 'Online' : 'Offline',
                      key: ValueKey(_hasInternetConnection),
                      style: TextStyle(
                        color: _hasInternetConnection ? Colors.green[700] : Colors.orange[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  // Connection checking indicator
                  if (_isCheckingConnection) ...[
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _hasInternetConnection ? Colors.green[700]! : Colors.orange[700]!,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Refresh button - only show when internet is available
            if (_hasInternetConnection)
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.red),
                onPressed: _isLoading ? null : _refreshData,
              ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _isDownloading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        SizedBox(height: 16.h),
                        const Text('Downloading data from GitHub...'),
                        SizedBox(height: 8.h),
                        Text('This may take a few moments...'),
                      ],
                    ),
                  )
                : _buildHomeContent(),
      ),
    );
  }

  Widget _buildMoneyTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildMoneyContent(),
    );
  }

  Widget _buildFoodTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildFoodContent(),
    );
  }

  Widget _buildToursTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildToursContent(),
    );
  }

  Widget _buildFavoritesTab() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: const FavoritesScreen(),
    );
  }

  Widget _buildGlassBottomNavigationBar() {
    return Container(
      height: 90.h,
      margin: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 20.h),
      constraints: BoxConstraints(maxWidth: 1.sw - 24.w), // Ensure it doesn't exceed screen width
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 25,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.25),
                  Colors.white.withValues(alpha: 0.15),
                  Colors.white.withValues(alpha: 0.05),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 1.5,
              ),
              // Inner glow effect for more realistic glass
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Flexible(child: _buildNavItem(0, Icons.home, 'Home')),
                Flexible(child: _buildNavItem(1, Icons.attach_money, 'Money')),
                Flexible(child: _buildNavItem(2, Icons.restaurant, 'Food')),
                Flexible(child: _buildNavItem(3, Icons.explore, 'Tours')),
                Flexible(child: _buildNavItem(4, Icons.favorite, 'Favorites')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => _onTabChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected 
            ? Colors.white.withValues(alpha: 0.35)
            : Colors.transparent,
          borderRadius: BorderRadius.circular(25.r),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.2),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ] : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              transform: Matrix4.identity()
                ..scale(isSelected ? 1.2 : 1.0),
              child: Icon(
                icon,
                color: isSelected ? Colors.indigo[700] : Colors.grey[600],
                size: isSelected ? 28.w : 24.w,
              ),
            ),
            SizedBox(height: 6.h),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: isSelected ? Colors.indigo[700] : Colors.grey[600],
                fontSize: isSelected ? 13.sp : 11.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: isSelected ? 0.5 : 0.0,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showUpdatedDebugInfo() async {
    try {
      final dbService = context.read<DatabaseService>();
      final debugInfo = await dbService.getDatabaseDebugInfo();
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Updated Database Info'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Categories: ${debugInfo['categories'].length}'),
                  Text('Subcategories: ${debugInfo['subcategories'].length}'),
                  Text('Items: ${debugInfo['items'].length}'),
                  SizedBox(height: 16.h),
                  const Text('Category Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...debugInfo['categories'].map<Widget>((cat) => 
                    Text('  ID ${cat['id']}: ${cat['name']}')
                  ),
                  SizedBox(height: 8.h),
                  const Text('Subcategory Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...debugInfo['subcategories'].map<Widget>((sub) => 
                    Text('  ID ${sub['id']}: ${sub['name']} (Category: ${sub['category_id']})')
                  ),
                  SizedBox(height: 8.h),
                  const Text('Item Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...debugInfo['items'].take(10).map<Widget>((item) => 
                    Text('  ID ${item['id']}: ${item['en']} (Subcategory: ${item['subcategory_id']})')
                  ),
                  if (debugInfo['items'].length > 10)
                    Text('  ... and ${debugInfo['items'].length - 10} more items'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting updated debug info: $e')),
        );
      }
    }
  }

  void _showEmptyDatabaseWarning() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Database Warning'),
          content: const Text(
            'The database appears to be empty. This might indicate an issue with data loading or initialization.\n\n'
            'Please ensure you have a stable internet connection and try refreshing the app.\n\n'
            'If the problem persists, you might need to reinstall the app or contact support.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _loadCategories(); // Retry loading categories
              },
              child: const Text('Retry'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCarouselItem(String imagePath, String title, String description) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: Icon(
                    Icons.image_not_supported,
                    size: 50.w,
                    color: Colors.grey,
                  ),
                );
              },
            ),
            // Gradient overlay for better text readability
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.0),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                                  colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7),
                ],
                ),
              ),
            ),
            // Text overlay
            Positioned(
              bottom: 16.0,
              left: 16.0,
              right: 16.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 3,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14.sp,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 3,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 130.h), // Add bottom padding for floating nav bar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Network status message
          if (!_hasInternetConnection)
            Container(
              width: double.infinity,
            padding: EdgeInsets.all(16.w),
            color: Colors.orange.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.orange.shade800),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No internet connection',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isCheckingConnection ? null : _manualConnectionCheck,
                      icon: _isCheckingConnection 
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange.shade800),
                            ),
                          )
                        : const Icon(Icons.refresh, size: 16),
                      label: Text(
                        _isCheckingConnection ? 'Checking...' : 'Check Connection',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontSize: 12.sp,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'App will work offline with previously downloaded data. Tap "Check Connection" to test your internet connection.',
                  style: TextStyle(
                    color: Colors.orange.shade700,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        
        // Search bar
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchScreen(),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(25.r),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: Colors.grey[600]),
                  SizedBox(width: 12.w),
                  Text(
                    'Search phrases...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // Image Carousel
        Container(
          margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.explore,
                      color: Colors.indigo,
                      size: 20.w,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Discover Vietnam',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 180.h,
                child: GestureDetector(
                  onTapDown: (_) => _pauseAutoPlay(),
                  onTapUp: (_) => _resumeAutoPlay(),
                  onPanStart: (_) => _pauseAutoPlay(),
                  onPanEnd: (_) => _resumeAutoPlay(),
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentCarouselIndex = index;
                      });
                    },
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      final images = [
                        ('assets/images/golden.jpg', 'Golden Bridge', 'Famous bridge in Da Nang'),
                        ('assets/images/bana.jpg', 'Ba Na Hills', 'Mountain resort in Da Nang'),
                        ('assets/images/halong.jpg', 'Ha Long Bay', 'UNESCO World Heritage site'),
                      ];
                      
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: _buildCarouselItem(
                          images[index].$1,
                          images[index].$2,
                          images[index].$3,
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Carousel indicators
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return Container(
                    width: 8.w,
                    height: 8.h,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentCarouselIndex == index
                          ? Colors.indigo
                          : Colors.grey.withValues(alpha: 0.4),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        
        // New Features Preview
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🚀 New Features',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: _buildFeaturePreviewCard(
                      icon: Icons.attach_money,
                      title: 'Money',
                      subtitle: 'Exchange & Rates',
                      color: Colors.green,
                      onTap: () => _onTabChanged(1),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildFeaturePreviewCard(
                      icon: Icons.restaurant,
                      title: 'Food',
                      subtitle: 'Culture & Festivals',
                      color: Colors.orange,
                      onTap: () => _onTabChanged(2),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildFeaturePreviewCard(
                      icon: Icons.explore,
                      title: 'Tours',
                      subtitle: 'Services & Guides',
                      color: Colors.purple,
                      onTap: () => _onTabChanged(3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),


        // Categories grid
          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 13.w),
            child: Text(
              '🚀 Learning Common Phrases',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),

        Container(
          margin: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
          child: GridView.builder(
            shrinkWrap: true, // Important: makes GridView take only needed space
            physics: const NeverScrollableScrollPhysics(), // Disable GridView scrolling since parent scrolls
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              childAspectRatio: 1.6,
            ),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              return _CategoryCard(category: category);
            },
          ),
        ),
        
            // Banner Ad
    Container(
      margin: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
      child: BannerAdWidget(
        adUnitId: AdMobService.bannerAdUnitId,
        height: 60,
        screenName: 'HomeScreen',
      ),
    ),
      ],
    ));
  }


  // Money Tab Content
  Widget _buildMoneyContent() {
    final featureService = FeatureDataService();
    final exchangeServices = featureService.getExchangeServices();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '💰 Money & Exchange',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,

      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 16.w,
          bottom: 130.h, // Add bottom padding for floating nav bar
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Exchange Rate Display
            // Container(
            //   width: double.infinity,
            //   padding: EdgeInsets.all(16.w),
            //   decoration: BoxDecoration(
            //     gradient: LinearGradient(
            //       colors: [Colors.green[400]!, Colors.green[600]!],
            //     ),
            //     borderRadius: BorderRadius.circular(16.r),
            //   ),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Text(
            //         '💱 Current Exchange Rate',
            //         style: TextStyle(
            //           color: Colors.white,
            //           fontSize: 18.sp,
            //           fontWeight: FontWeight.bold,
            //         ),
            //       ),
            //       SizedBox(height: 8.h),
            //                          // Google Exchange Rate Widget
            //
            //     ],
            //   ),
            // ),
            GoogleExchangeRateWidget(
              height: 200.h,
            ),
            SizedBox(height: 24.h),
            
            // Quick Actions
            Text(
              '🚀For Da Nang',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
                  _buildQuickActionCard(
                    icon: Icons.currency_exchange,
                    title: 'Hiệu vàng Thịnh Nguyên',
                    subtitle: 'Best rates nearby',
                    color: Colors.blue,
                    onTap: () => _showExchangeOffices(),
                  ),

            // Row(
            //   children: [
            //     Expanded(
            //       child: _buildQuickActionCard(
            //         icon: Icons.atm,
            //         title: 'Find ATM',
            //         subtitle: 'Locate nearby ATMs',
            //         color: Colors.blue,
            //         onTap: () => _showAtmLocations(),
            //       ),
            //     ),
            //     SizedBox(width: 12.w),
            //     Expanded(
            //       child: _buildQuickActionCard(
            //         icon: Icons.currency_exchange,
            //         title: 'Exchange Office',
            //         subtitle: 'Best rates nearby',
            //         color: Colors.orange,
            //         onTap: () => _showExchangeOffices(),
            //       ),
            //     ),
            //   ],
            // ),
            
            SizedBox(height: 24.h),
            
            // Essential Phrases
            Text(
              '🗣️ Essential Money Phrases',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            _buildPhraseCard(
              'Where can I exchange money?',
              'Tôi có thể đổi tiền ở đâu?',
              'ငါငွေလဲလို့ရတဲ့နေရာက ဘယ်မှာလဲ?',
            ),
            _buildPhraseCard(
              'What\'s the exchange rate?',
              'Tỷ giá hối đoái là bao nhiêu?',
              'ငွေလဲနှုန်းက ဘယ်လောက်လဲ?',
            ),
            _buildPhraseCard(
              'I want to exchange dollars',
              'Tôi muốn đổi đô la',
              'ငါဒေါ်လာလဲချင်တယ်',
            ),
            
            SizedBox(height: 24.h),
            
            // Exchange Services
            // Text(
            //   '🏦 Exchange Services',
            //   style: TextStyle(
            //     fontSize: 20.sp,
            //     fontWeight: FontWeight.bold,
            //     color: Colors.grey[800],
            //   ),
            // ),
            // SizedBox(height: 16.h),
            //
            // ...exchangeServices.map((service) => _buildExchangeServiceCard(service)),
          ],
        ),
      ),
    );
  }

  // Food Tab Content
  Widget _buildFoodContent() {
    final featureService = FeatureDataService();
    final foods = featureService.getFoods();
    final currentFestival = featureService.getCurrentFestival();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '🍜 Food & Culture',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 16.w,
          bottom: 130.h, // Add bottom padding for floating nav bar
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Festival Highlight
            if (currentFestival != null) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange[400]!, Colors.orange[600]!],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🎉 ${currentFestival.name}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      currentFestival.vietnameseName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      currentFestival.statusText,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
            ],
            
            // Food Categories
            Text(
              '🍽️ Food Categories',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.2,
              children: [
                _buildFoodCategoryCard('noodles', '🍜 Noodles', Colors.orange),
                _buildFoodCategoryCard('bread', '🥖 Bread', Colors.brown),
                _buildFoodCategoryCard('rice', '🍚 Rice', Colors.green),
                _buildFoodCategoryCard('drinks', '🥤 Drinks', Colors.blue),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // Popular Foods
            Text(
              '⭐ Popular Foods',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            ...foods.map((food) => _buildFoodCard(food)),
            
            SizedBox(height: 24.h),
            
            // Essential Food Phrases
            Text(
              '🗣️ Essential Food Phrases',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            _buildPhraseCard(
              'I\'m vegetarian',
              'Tôi ăn chay',
              'ငါသက်သတ်လွတ်စားတယ်',
            ),
            _buildPhraseCard(
              'Not too spicy, please',
              'Đừng cay quá',
              'အရမ်းစပ်မနေနဲ့',
            ),
            _buildPhraseCard(
              'How much is this?',
              'Cái này bao nhiêu tiền?',
              'ဒါဘယ်လောက်လဲ?',
            ),
          ],
        ),
      ),
    );
  }

  // Tours Tab Content
  Widget _buildToursContent() {
    final featureService = FeatureDataService();
    final tourServices = featureService.getTourServices();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '🚌 Tours & Services',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        backgroundColor: Colors.purple[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 16.w,
          bottom: 130.h, // Add bottom padding for floating nav bar
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Featured Tours
            Text(
              '🌟 Featured Tours',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            ...tourServices.where((tour) => tour.isFeatured).map((tour) => _buildTourCard(tour)),
            
            SizedBox(height: 24.h),
            
            // Tour Categories
            Text(
              '🎯 Tour Categories',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.2,
              children: [
                _buildTourCategoryCard('cultural', '🏛️ Cultural', Colors.purple),
                _buildTourCategoryCard('adventure', '🏔️ Adventure', Colors.orange),
                _buildTourCategoryCard('food', '🍜 Food', Colors.red),
                _buildTourCategoryCard('transport', '🚌 Transport', Colors.blue),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // All Tours
            Text(
              '📋 All Tours',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            ...tourServices.map((tour) => _buildTourCard(tour)),
            
            SizedBox(height: 24.h),
            
            // Essential Tour Phrases
            Text(
              '🗣️ Essential Tour Phrases',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 16.h),
            
            _buildPhraseCard(
              'How much does this tour cost?',
              'Tour này giá bao nhiêu?',
              'ဒီခရီးစဉ်က ဘယ်လောက်လဲ?',
            ),
            _buildPhraseCard(
              'What time does the tour start?',
              'Tour bắt đầu lúc mấy giờ?',
              'ခရီးစဉ်က ဘယ်အချိန်မှာ စမလဲ?',
            ),
            _buildPhraseCard(
              'Is lunch included?',
              'Bữa trưa có bao gồm không?',
              'နေ့လည်စာ ပါပါသလား?',
            ),
            _buildPhraseCard(
              'Can I book this tour?',
              'Tôi có thể đặt tour này không?',
              'ဒီခရီးစဉ်ကို ငါကြိုတင်မှာလို့ရလား?',
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widgets
  Widget _buildFeaturePreviewCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.6)],
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 24.w, color: Colors.white),
              SizedBox(height: 6.h),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 10.sp,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
         // padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.6)],
            ),
          ),
          child: Column(
            children: [
              //Icon(icon, size: 32.w, color: Colors.white),
              ClipRRect(
                  borderRadius: BorderRadius.only(topLeft:Radius.circular(12.r),topRight: Radius.circular(12.r)),
                  child: Image.asset('assets/images/img.png',fit: BoxFit.contain,)),
              SizedBox(height: 8.h),
              Padding(
                padding:  EdgeInsets.all(10.w),
                child: Row(

                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal:15.w,vertical: 3.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.white
                      ),
                      child: InkWell(

                        child: Row(
                          children: [
                            Text('See Map',style: TextStyle(color: Colors.blue,fontSize: 12.sp),),
                            SizedBox(width: 5.w,),
                            Icon(
                              Icons.directions,
                              color: Colors.blue,
                              size: 20.sp,
                            ),
                          ],
                        ),
                        onTap: () async {
                          // Open Google Maps with directions
                          final url = 'https://maps.app.goo.gl/nXyUSRueauBwZHmp8?g_st=ipc';
                          final uri = Uri.parse(url);

                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          } else {
                            print('Could not launch: $url');
                          }
                        },

                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhraseCard(String english, String vietnamese, String myanmar) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    english,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
                // TTS Button for English
                IconButton(
                  icon: Icon(Icons.volume_up, color: Colors.blue),
                  onPressed: () => _playTTS(english, 'en'),
                  tooltip: 'Listen in English',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.blue.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    vietnamese,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                // TTS Button for Vietnamese
                IconButton(
                  icon: Icon(Icons.volume_up, color: Colors.orange),
                  onPressed: () => _playTTS(vietnamese, 'vi'),
                  tooltip: 'Listen in Vietnamese',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.orange.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    myanmar,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.green[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                // TTS Button for Myanmar
                IconButton(
                  icon: Icon(Icons.volume_up, color: Colors.green),
                  onPressed: () => _playTTS(myanmar, 'my'),
                  tooltip: 'Listen in Myanmar',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.green.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExchangeServiceCard(ExchangeService service) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(service.typeIcon, style: TextStyle(fontSize: 24.sp)),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        service.address,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(service.safetyIcon),
                    Text(service.priceIcon),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 16.w),
                Text(' ${service.rating} (${service.reviewCount})'),
                Spacer(),
                Text(
                  service.statusText,
                  style: TextStyle(
                    color: Colors.green[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodCategoryCard(String category, String title, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: () => _showFoodCategory(category, title),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.6)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: TextStyle(fontSize: 20.sp)),
              SizedBox(height: 8.h),
              Text(
                'Tap to explore',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFoodCard(Food food) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.displayName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        food.description,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(food.priceIcon),
                    Text(food.regionIcon),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              food.dietaryInfo,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[500],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTourCategoryCard(String category, String title, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: () => _showTourCategory(category, title),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.6)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: TextStyle(fontSize: 20.sp)),
              SizedBox(height: 8.h),
              Text(
                'Tap to explore',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTourCard(TourService tour) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(tour.typeIcon, style: TextStyle(fontSize: 24.sp)),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tour.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        tour.vietnameseName,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(tour.priceIcon),
                    Text(tour.regionIcon),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              tour.description,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 16.w),
                Text(' ${tour.rating} (${tour.reviewCount})'),
                Spacer(),
                Text(
                  tour.durationText,
                  style: TextStyle(
                    color: Colors.purple[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Interactive functionality methods
  void _showAtmLocations() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🏧 ATM Locations'),
        content: const Text(
          'ATM locations feature coming soon!\n\n'
          'This will show nearby ATMs with:\n'
          '• Real-time locations\n'
          '• Operating hours\n'
          '• Supported cards\n'
          '• Fee information',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showExchangeOffices() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('💱 Exchange Offices'),
        content: const Text(
          'Exchange office locations coming soon!\n\n'
          'This will show nearby exchange offices with:\n'
          '• Current rates\n'
          '• Operating hours\n'
          '• Supported currencies\n'
          '• Safety ratings',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showFoodCategory(String category, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('🍽️ $title'),
        content: Text(
          'Food category exploration coming soon!\n\n'
          'This will show:\n'
          '• Popular dishes in $title\n'
          '• Restaurant recommendations\n'
          '• Cooking tips\n'
          '• Cultural background',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTourCategory(String category, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('🎯 $title'),
        content: Text(
          'Tour category exploration coming soon!\n\n'
          'This will show:\n'
          '• Available tours in $title\n'
          '• Pricing information\n'
          '• Booking options\n'
          '• Customer reviews',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }



  // TTS functionality for phrase cards
  Future<void> _playTTS(String text, String language) async {
    try {
      final audioService = context.read<AudioService>();
      await audioService.playAudio(text, language);
      
      // Show success feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🔊 Playing ${language.toUpperCase()} pronunciation'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Show error feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error playing audio: $e'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryScreen(
                categoryName: category.name,
                categoryId: category.id,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _getCategoryColor(category.id).withValues(alpha: 0.8),
                _getCategoryColor(category.id).withValues(alpha: 0.6),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getCategoryIcon(category.id),
                size: 43,
                color: Colors.white,
              ),
              const SizedBox(height: 10),
              Text(
                category.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(int categoryId) {
    switch (categoryId) {
      case 1: // Restaurant
        return Colors.orange;
      case 2: // Shopping
        return Colors.green;
      case 3: // Transport
        return Colors.blue;
      case 4: // Emergency
        return Colors.red;
      case 5: // Greetings
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(int categoryId) {
    switch (categoryId) {
      case 1: // Restaurant
        return Icons.restaurant;
      case 2: // Shopping
        return Icons.shopping_bag;
      case 3: // Transport
        return Icons.directions_car;
      case 4: // Emergency
        return Icons.emergency;
      case 5: // Greetings
        return Icons.waving_hand;
      default:
        return Icons.category;
    }
  }
}
