import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../services/data_initialization_service.dart';
import '../services/update_service.dart';
import '../services/database_service.dart';
import '../services/audio_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/admob_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isCheckingUpdates = false;
  DateTime? _lastUpdateTime;
  int _totalPhrases = 0;
  int _totalCategories = 0;
  List<String> _availablePacks = [];
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    try {
      setState(() {
        _isLoadingData = true;
      });

      // Get services before async operations
      final updateService = context.read<UpdateService>();
      final dbService = context.read<DatabaseService>();

      // Load last update time
      final lastUpdate = await updateService.getLastUpdateTime();

      // Load database statistics
      final totalPhrases = await dbService.getTotalItemsCount();
      final totalCategories = await dbService.getTotalCategoriesCount();
      final availablePacks = await dbService.getAvailableDataPacks();

      if (mounted) {
        setState(() {
          _lastUpdateTime = lastUpdate;
          _totalPhrases = totalPhrases;
          _totalCategories = totalCategories;
          _availablePacks = availablePacks;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      print('Error loading data: $e');
      if (mounted) {
        setState(() {
          _isLoadingData = false;
        });
      }
    }
  }

  Future<void> _loadLastUpdateTime() async {
    try {
      final updateService = context.read<UpdateService>();
      final lastUpdate = await updateService.getLastUpdateTime();
      if (mounted) {
        setState(() {
          _lastUpdateTime = lastUpdate;
        });
      }
    } catch (e) {
      print('Error loading last update time: $e');
    }
  }

  Future<void> _checkForUpdates() async {
    setState(() {
      _isCheckingUpdates = true;
    });

    try {
      final dataInitService = context.read<DataInitializationService>();
      await dataInitService.checkForUpdates();

      // Reload last update time
      await _loadLastUpdateTime();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Updates checked successfully!'),
            duration: Duration(seconds: 4),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking for updates: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingUpdates = false;
        });
      }
    }
  }

  Future<void> _manualRefreshFromGitHub() async {
    setState(() {
      _isCheckingUpdates = true;
    });

    try {
      final dataInitService = context.read<DataInitializationService>();
      await dataInitService.manualRefreshFromGitHub();

      // Reload all data to show updated statistics
      await _loadAllData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Data refreshed successfully from GitHub!'),
            duration: Duration(seconds: 4),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refreshing data: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingUpdates = false;
        });
      }
    }
  }

  Future<void> _showDatabaseDebugInfo() async {
    try {
      final dbService = context.read<DatabaseService>();
      final debugInfo = await dbService.getDatabaseDebugInfo();

      if (mounted) {
        _showDebugDialog(debugInfo);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting debug info: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _clearAndReloadData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Clear All Data?'),
            content: const Text(
              'This will clear all data from the database and reload from GitHub. '
                  'This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Clear & Reload'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      setState(() {
        _isCheckingUpdates = true;
      });

      try {
        final dataInitService = context.read<DataInitializationService>();
        await dataInitService.forceRefreshDatabase();

        // Reload all data to show updated statistics
        await _loadAllData();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Database cleared and reloaded successfully!'),
              duration: Duration(seconds: 4),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error clearing and reloading data: $e'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isCheckingUpdates = false;
          });
        }
      }
    }
  }

  void _showDebugDialog(Map<String, dynamic> debugInfo) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Database Debug Info'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Categories: ${debugInfo['categories'].length}'),
                  Text('Subcategories: ${debugInfo['subcategories'].length}'),
                  Text('Items: ${debugInfo['items'].length}'),
                  const SizedBox(height: 16),
                  const Text('Category Details:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...debugInfo['categories'].map<Widget>((cat) =>
                      Text('ID ${cat['id']}: ${cat['name']}')
                  ),
                  const SizedBox(height: 8),
                  const Text('Subcategory Details:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...debugInfo['subcategories'].map<Widget>((sub) =>
                      Text(
                          'ID ${sub['id']}: ${sub['name']} (Category: ${sub['category_id']})')
                  ),
                  const SizedBox(height: 8),
                  const Text('Item Details:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...debugInfo['items'].take(10).map<Widget>((item) =>
                      Text(
                          'ID ${item['id']}: ${item['en']} (Subcategory: ${item['subcategory_id']})')
                  ),
                  if (debugInfo['items'].length > 10)
                    Text(
                        '... and ${debugInfo['items'].length - 10} more items'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoadingData ? null : _loadAllData,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.indigo.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: _isLoadingData
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
              ),
              SizedBox(height: 16),
              Text(
                'Loading settings...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.indigo,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        )
            : Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 16.0,
                  bottom: 130.h, // Add bottom padding for floating nav bar
                ),
                children: [
                  // App Information
                  _buildSection(
                    title: 'App Information',
                    icon: Icons.info_outline,
                    color: Colors.blue,
                    children: [
                      _buildInfoRow('App Name', 'Everyday Talk Vietnam'),
                      _buildInfoRow('Version', '1.0.0'),
                      _buildInfoRow('Build', '1'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Data & Updates
                  _buildSection(
                    title: 'Data & Updates',
                    icon: Icons.data_usage,
                    color: Colors.green,
                    children: [
                      _buildInfoRow(
                        'Last Updated',
                        _lastUpdateTime != null
                            ? _formatDateTime(_lastUpdateTime!)
                            : 'Never',
                      ),
                      _buildInfoRow(
                          'Total Phrases',
                          _isLoadingData ? 'Loading...' : '$_totalPhrases'
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Update Actions
                  _buildSection(
                    title: 'Updates',
                    icon: Icons.update,
                    color: Colors.orange,
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.update,
                            color: Colors.orange,
                            size: 20,
                          ),
                        ),
                        title: const Text('Check for Updates'),
                        subtitle: const Text('Download new phrases and content'),
                        trailing: _isCheckingUpdates
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                          ),
                        )
                            : Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.orange,
                          ),
                        ),
                        onTap: _isCheckingUpdates ? null : _checkForUpdates,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // About
                  _buildSection(
                    title: 'About',
                    icon: Icons.help_outline,
                    color: Colors.purple,
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.language,
                            color: Colors.blue,
                            size: 20,
                          ),
                        ),
                        title: const Text('Languages'),
                        subtitle: const Text('English, Vietnamese, Myanmar'),
                      ),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.offline_bolt,
                            color: Colors.green,
                            size: 20,
                          ),
                        ),
                        title: const Text('Offline First'),
                        subtitle: const Text('Works without internet connection'),
                      ),
                      Consumer<AudioService>(
                        builder: (context, audioService, child) {
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: (audioService.isAvailable
                                    ? Colors.green
                                    : Colors.red).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                audioService.isAvailable ? Icons.audio_file : Icons
                                    .volume_off,
                                color: audioService.isAvailable
                                    ? Colors.green
                                    : Colors.red,
                                size: 20,
                                ),
                              ),
                              title: const Text('Audio Support'),
                              subtitle: Text(
                                  audioService.isAvailable
                                      ? 'Text-to-Speech active'
                                      : 'Text-to-Speech not available'
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: (audioService.isAvailable
                                      ? Colors.green
                                      : Colors.red).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Icon(
                                  audioService.isAvailable ? Icons.check : Icons.error,
                                  color: audioService.isAvailable
                                      ? Colors.green
                                      : Colors.red,
                                  size: 16,
                                ),
                              ),
                            );
                          },
                        ),

                    ],
                  ),
                ],
              ),
            ),
            // Banner Ad at the bottom
            Container(
              margin: const EdgeInsets.all(16),
              child: BannerAdWidget(
                adUnitId: AdMobService.bannerAdUnitId,
                height: 60,
                screenName: 'SettingsScreen',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          shadowColor: color.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: color.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.02),
                  Colors.white,
                ],
              ),
            ),
            child: Column(
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1
          ? ''
          : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1
          ? ''
          : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}
