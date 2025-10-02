import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/phrase.dart';
import '../models/subcategory.dart';
import '../services/database_service.dart';
import '../services/audio_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../services/admob_service.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryName;
  final int categoryId;

  const CategoryScreen({
    Key? key,
    required this.categoryName,
    required this.categoryId,
  }) : super(key: key);

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final AudioService _audioService = AudioService();
  
  List<Subcategory> _subcategories = [];
  Map<int, List<Phrase>> _subcategoryPhrases = {};
  bool _isLoading = true;
  bool _isTogglingFavorite = false; // Prevent rapid successive toggles

  @override
  void initState() {
    super.initState();
    _loadSubcategoriesAndPhrases();
  }

  Future<void> _loadSubcategoriesAndPhrases() async {
    try {
      setState(() => _isLoading = true);
      
      // Load subcategories for this category
      final subcategories = await _databaseService.getSubcategoriesByCategory(widget.categoryId);
      
      // Load phrases for each subcategory
      final subcategoryPhrases = <int, List<Phrase>>{};
      for (final subcategory in subcategories) {
        final phrases = await _databaseService.getItemsBySubcategory(subcategory.id);
        subcategoryPhrases[subcategory.id] = phrases;
      }
      
      setState(() {
        _subcategories = subcategories;
        _subcategoryPhrases = subcategoryPhrases;
        _isLoading = false;
      });
      
    } catch (e) {
      print('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: _getCategoryColor(widget.categoryId),
        foregroundColor: Colors.white,
        elevation: 0,
        // actions: [
        //   // Debug info button
        //   IconButton(
        //     icon: const Icon(Icons.info_outline),
        //     onPressed: () => _showDebugInfo(),
        //   ),
        // ],
      ),
             body: Container(
         color: _getCategoryColor(widget.categoryId).withOpacity(0.02),
         child: _isLoading
             ? const Center(child: CircularProgressIndicator())
             : _subcategories.isEmpty
                 ? _buildEmptyState()
                 : _buildSubcategoriesList(),
       ),
    );
  }

  void _showDebugInfo() async {
    // Get current database contents
    final dbInfo = await _databaseService.getDatabaseDebugInfo();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Info'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Category: ${widget.categoryName} (ID: ${widget.categoryId})'),
              Text('Subcategories loaded: ${_subcategories.length}'),
              const SizedBox(height: 8),
              ..._subcategories.map((sub) {
                final phrases = _subcategoryPhrases[sub.id] ?? [];
                return Text('• ${sub.name}: ${phrases.length} phrases');
              }),
              const SizedBox(height: 8),
              Text('Total phrases: ${_subcategoryPhrases.values.fold(0, (sum, phrases) => sum + phrases.length)}'),
              const Divider(),
              Text('Database Contents:', style: Theme.of(context).textTheme.titleSmall),
              Text('Categories: ${dbInfo['categories'].length}'),
              Text('Subcategories: ${dbInfo['subcategories'].length}'),
              Text('Items: ${dbInfo['items'].length}'),
              const SizedBox(height: 8),
              Text('Subcategories for this category:'),
              ...(dbInfo['categorySubcategoryMap'][widget.categoryId] ?? []).map((sub) {
                final subId = sub['id'] as int;
                final items = dbInfo['subcategoryItemMap'][subId] ?? [];
                return Text('• ${sub['name']}: ${items.length} items');
              }),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.category_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No subcategories found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This category doesn\'t have any subcategories yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSubcategoriesList() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 16.0,
              bottom: 130.h, // Add bottom padding for floating nav bar
            ),
            itemCount: _subcategories.length,
            itemBuilder: (context, index) {
              final subcategory = _subcategories[index];
              final phrases = _subcategoryPhrases[subcategory.id] ?? [];
              
              return _buildSubcategorySection(subcategory, phrases);
            },
          ),
        ),
        // Banner Ad at the bottom
        Container(
          margin: const EdgeInsets.all(16),
          child: BannerAdWidget(
            adUnitId: AdMobService.bannerAdUnitId,
            height: 60,
            screenName: 'CategoryScreen',
          ),
        ),
      ],
    );
  }

  Widget _buildSubcategorySection(Subcategory subcategory, List<Phrase> phrases) {
    print('🔍 Building subcategory section: ${subcategory.name} with ${phrases.length} phrases');
    
    if (phrases.isEmpty) {
      print('🔍 Hiding empty subcategory: ${subcategory.name}');
      return const SizedBox.shrink(); // Hide empty subcategories
    }

    print('🔍 Creating card for subcategory: ${subcategory.name}');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          color: _getCategoryColor(widget.categoryId).withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getCategoryColor(widget.categoryId).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subcategory Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getCategoryColor(widget.categoryId).withOpacity(0.15),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getSubcategoryIcon(subcategory.name),
                  color: _getCategoryColor(widget.categoryId),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    subcategory.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _getCategoryColor(widget.categoryId),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(widget.categoryId),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${phrases.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Phrases List with padding
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: phrases.length,
              itemBuilder: (context, index) {
                final phrase = phrases[index];
                print('🔍 Building phrase tile ${index + 1}/${phrases.length}: ${phrase.english}');
                return _buildPhraseTile(phrase);
              },
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildPhraseTile(Phrase phrase) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _onPhraseTap(phrase),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _getCategoryColor(widget.categoryId).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getCategoryColor(widget.categoryId).withOpacity(0.15),
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Icon + Title + Two Icons (spaceBetween)
              Row(
                children: [
                  // Left: Icon
                  _buildPhraseIcon(phrase),
                  const SizedBox(width: 16),
                  
                  // Center: Title (Expanded to take available space)
                  Expanded(
                    child: Text(
                      phrase.english,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  
                  // Right: Two icons with spaceBetween
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Audio icon
                      // IconButton(
                      //   icon: Icon(
                      //     Icons.volume_up,
                      //     color: _getCategoryColor(widget.categoryId),
                      //     size: 20,
                      //   ),
                      //   onPressed: () => _audioService.playAudio(phrase.english, 'en'),
                      //   style: IconButton.styleFrom(
                      //     backgroundColor: _getCategoryColor(widget.categoryId).withOpacity(0.1),
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //   ),
                      // ),
                      // const SizedBox(width: 8),
                      // Favorite icon
                      IconButton(
                        icon: _isTogglingFavorite 
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  phrase.isFavorite ? Colors.red : Colors.grey[400]!,
                                ),
                              ),
                            )
                          : Icon(
                              phrase.isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: phrase.isFavorite ? Colors.red : Colors.grey[400],
                              size: 20,
                            ),
                        onPressed: _isTogglingFavorite ? null : () => _toggleFavorite(phrase),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey.withOpacity(0.05),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Bottom section: Translation rows with audio features
              _buildTranslationRow('Vietnamese', phrase.vietnamese, Colors.orange, () {
                _audioService.playAudio(phrase.vietnamese, 'vi');
              }),
              const SizedBox(height: 8),
              _buildTranslationRow('Myanmar', phrase.myanmar, Colors.green, () {
                _audioService.playAudio(phrase.myanmar, 'my');
              }),
              const SizedBox(height: 8),
              _buildTranslationRow('English', phrase.english, Colors.blue, () {
                _audioService.playAudio(phrase.english, 'en');
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhraseIcon(Phrase phrase) {
    // Generate a consistent icon based on the phrase content
    IconData iconData;
    Color iconColor;
    
    final english = phrase.english.toLowerCase();
    if (english.contains('coffee') || english.contains('tea')) {
      iconData = Icons.local_cafe;
      iconColor = Colors.brown;
    } else if (english.contains('water') || english.contains('drink')) {
      iconData = Icons.local_drink;
      iconColor = Colors.blue;
    } else if (english.contains('food') || english.contains('rice') || english.contains('noodle')) {
      iconData = Icons.restaurant;
      iconColor = Colors.orange;
    } else if (english.contains('bus') || english.contains('train') || english.contains('taxi')) {
      iconData = Icons.directions_bus;
      iconColor = Colors.green;
    } else if (english.contains('hospital') || english.contains('doctor') || english.contains('medicine')) {
      iconData = Icons.local_hospital;
      iconColor = Colors.red;
    } else if (english.contains('police') || english.contains('help') || english.contains('danger')) {
      iconData = Icons.security;
      iconColor = Colors.indigo;
    } else if (english.contains('hello') || english.contains('goodbye') || english.contains('thank')) {
      iconData = Icons.waving_hand;
      iconColor = Colors.amber;
    } else if (english.contains('shirt') || english.contains('pants') || english.contains('shoes')) {
      iconData = Icons.checkroom;
      iconColor = Colors.purple;
    } else if (english.contains('phone') || english.contains('laptop')) {
      iconData = Icons.devices;
      iconColor = Colors.cyan;
    } else {
      iconData = Icons.chat_bubble_outline;
      iconColor = Colors.grey;
    }
    
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: iconColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Icon(iconData, color: iconColor, size: 24),
    );
  }

  Widget _buildTranslationRow(String language, String text, Color color, VoidCallback onTap) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$language: ',
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(left: 8),
            child: IconButton(
              icon: Icon(Icons.volume_up, color: color, size: 16),
              onPressed: onTap,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              style: IconButton.styleFrom(
                backgroundColor: color.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(int categoryId) {
    switch (categoryId) {
      case 1: return Colors.orange;      // Restaurant
      case 2: return Colors.purple;      // Shopping
      case 3: return Colors.green;       // Transport
      case 4: return Colors.red;         // Emergency
      case 5: return Colors.blue;        // Greetings
      default: return Colors.grey;
    }
  }

  IconData _getSubcategoryIcon(String subcategoryName) {
    final name = subcategoryName.toLowerCase();
    if (name.contains('drink')) return Icons.local_drink;
    if (name.contains('food')) return Icons.restaurant;
    if (name.contains('clothing')) return Icons.checkroom;
    if (name.contains('electronic')) return Icons.devices;
    if (name.contains('transport')) return Icons.directions_bus;
    if (name.contains('direction')) return Icons.directions;
    if (name.contains('medical')) return Icons.local_hospital;
    if (name.contains('police')) return Icons.security;
    if (name.contains('greeting')) return Icons.waving_hand;
    if (name.contains('introduction')) return Icons.person_add;
    return Icons.category;
  }

  Future<void> _toggleFavorite(Phrase phrase) async {
    if (_isTogglingFavorite) {
      print('Skipping favorite toggle due to rapid successive calls.');
      return;
    }
    setState(() => _isTogglingFavorite = true);

    try {
      print('🔄 Toggling favorite for phrase: ${phrase.english} (ID: ${phrase.id})');
      print('🔄 Current favorite status: ${phrase.isFavorite}');
      
      await _databaseService.toggleFavorite(phrase.id);
      
      // Update local state immediately for instant UI feedback
      setState(() {
        // Find and update the phrase in our local data
        for (final subcategory in _subcategories) {
          final phraseIndex = _subcategoryPhrases[subcategory.id]?.indexWhere((p) => p.id == phrase.id);
          if (phraseIndex != null && phraseIndex >= 0) {
            // Toggle the favorite status
            final oldStatus = _subcategoryPhrases[subcategory.id]![phraseIndex].isFavorite;
            _subcategoryPhrases[subcategory.id]![phraseIndex] = _subcategoryPhrases[subcategory.id]![phraseIndex].copyWith(
              isFavorite: !phrase.isFavorite,
            );
            print('✅ Updated phrase "${phrase.english}" favorite status: $oldStatus → ${!phrase.isFavorite}');
            break;
          }
        }
      });
      
      print('✅ Favorite toggle completed successfully');
    } catch (e) {
      print('❌ Error toggling favorite: $e');
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating favorite: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      setState(() => _isTogglingFavorite = false);
    }
  }

  void _onPhraseTap(Phrase phrase) {
    // Update last used timestamp
    _databaseService.updateLastUsed(phrase.id);
    
    // Show a snackbar with the phrase
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${phrase.english} - ${phrase.vietnamese}'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Speak',
          onPressed: () => _audioService.playAudio(phrase.english, 'en'),
        ),
      ),
    );
  }
}
