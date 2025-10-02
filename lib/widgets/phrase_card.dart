import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/phrase.dart';
import '../services/audio_service.dart';
import '../services/database_service.dart';

class PhraseCard extends StatefulWidget {
  final Phrase phrase;
  final VoidCallback? onFavoriteChanged;

  const PhraseCard({
    super.key, 
    required this.phrase,
    this.onFavoriteChanged,
  });

  @override
  State<PhraseCard> createState() => _PhraseCardState();
}

class _PhraseCardState extends State<PhraseCard> {
  bool _isPlaying = false;
  late bool _isFavorite;
  String? _currentlyPlayingLanguage;
  
  @override
  void initState() {
    super.initState();
    _isFavorite = widget.phrase.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {}, // No action needed for favorites
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _getPhraseColor(widget.phrase.english).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getPhraseColor(widget.phrase.english).withOpacity(0.15),
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Icon + Title + Two Icons (spaceBetween)
              Container(
                height: 56, // Fixed height for consistent alignment
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left: Icon
                    _buildPhraseIcon(widget.phrase),
                    const SizedBox(width: 16),
                    
                    // Center: Title (Expanded to take available space)
                    Expanded(
                      child: Text(
                        widget.phrase.english,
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
                        //     color: _getPhraseColor(widget.phrase.english),
                        //     size: 20,
                        //   ),
                        //   onPressed: () => _playAudio(widget.phrase.english, 'en'),
                        //   style: IconButton.styleFrom(
                        //     backgroundColor: _getPhraseColor(widget.phrase.english).withOpacity(0.1),
                        //     shape: RoundedRectangleBorder(
                        //       borderRadius: BorderRadius.circular(8),
                        //     ),
                        //   ),
                        // ),
                        const SizedBox(width: 8),
                        // Favorite icon
                        IconButton(
                          icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _isFavorite ? Colors.red : Colors.grey[400],
                            size: 20,
                          ),
                          onPressed: () => _toggleFavorite(),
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
              ),
              
              const SizedBox(height: 12),
              
              // Bottom section: Translation rows with audio features
              _buildTranslationRow('Vietnamese', widget.phrase.vietnamese, Colors.orange, () {
                _playAudio(widget.phrase.vietnamese, 'vi');
              }),
              const SizedBox(height: 8),
              _buildTranslationRow('Myanmar', widget.phrase.myanmar, Colors.green, () {
                _playAudio(widget.phrase.myanmar, 'my');
              }),
              const SizedBox(height: 8),
              _buildTranslationRow('English', widget.phrase.english, Colors.blue, () {
                _playAudio(widget.phrase.english, 'en');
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
      iconColor = Colors.blue;
    } else if (english.contains('phone') || english.contains('laptop')) {
      iconData = Icons.devices;
      iconColor = Colors.grey;
    } else if (english.contains('price') || english.contains('much') || english.contains('discount')) {
      iconData = Icons.attach_money;
      iconColor = Colors.green;
    } else {
      iconData = Icons.translate;
      iconColor = Colors.blue;
    }
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: iconColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 24,
      ),
    );
  }

  Widget _buildTranslationRow(String label, String text, Color color, VoidCallback onAudioTap) {
    return Container(
      height: 48, // Fixed height for consistent alignment
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Language label
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Phrase text
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
              ),
            ),
          ),
          
          // Audio button
          const SizedBox(width: 8),
          Consumer<AudioService>(
            builder: (context, audioService, child) {
              if (!audioService.isAvailable) {
                return Tooltip(
                  message: 'Text-to-Speech initializing...',
                  child: Icon(
                    Icons.volume_off,
                    size: 20,
                    color: Colors.orange,
                  ),
                );
              }
              
              return IconButton(
                onPressed: onAudioTap,
                icon: Icon(
                  _isPlaying && _currentlyPlayingLanguage == label.toLowerCase() ? Icons.stop : Icons.volume_up,
                ),
                iconSize: 20,
                color: color,
                tooltip: _isPlaying && _currentlyPlayingLanguage == label.toLowerCase() ? 'Stop $label audio' : 'Play $label audio',
                style: IconButton.styleFrom(
                  backgroundColor: color.withValues(alpha: 0.1),
                  padding: const EdgeInsets.all(8),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _playAudio(String text, String language) async {
    if (text.isEmpty) return;
    
    setState(() {
      _isPlaying = true;
      _currentlyPlayingLanguage = language;
    });

    try {
      final audioService = context.read<AudioService>();
      await audioService.playAudio(text, language);
      
      // Update last used time
      if (mounted) {
        final dbService = context.read<DatabaseService>();
        await dbService.updateLastUsed(widget.phrase.id);
      }
      
      // Listen for audio completion
      if (mounted) {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _isPlaying = false;
              _currentlyPlayingLanguage = null;
            });
          }
        });
      }
    } catch (e) {
      setState(() {
        _isPlaying = false;
        _currentlyPlayingLanguage = null;
      });
      if (mounted) {
        // Show user-friendly error message
        String errorMessage = 'Unable to play pronunciation';
        if (e.toString().contains('MissingPluginException')) {
          errorMessage = 'Text-to-Speech not available on this device';
        } else if (e.toString().contains('language')) {
          errorMessage = 'Language not supported for pronunciation';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      final dbService = context.read<DatabaseService>();
      await dbService.toggleFavorite(widget.phrase.id);
      
      // Update the local state immediately for instant UI feedback
      setState(() {
        _isFavorite = !_isFavorite; // Toggle local state
      });
      
      // Notify parent widget about the favorite change
      if (widget.onFavoriteChanged != null) {
        widget.onFavoriteChanged!();
      }
    } catch (e) {
      // Revert the local state if the database operation failed
      setState(() {
        _isFavorite = widget.phrase.isFavorite; // Revert to original state
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating favorite: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Color _getPhraseColor(String englishText) {
    final text = englishText.toLowerCase();
    
    // Category-based colors
    if (text.contains('coffee') || text.contains('tea') || text.contains('water')) {
      return Colors.brown;
    }
    if (text.contains('rice') || text.contains('noodle') || text.contains('pho')) {
      return Colors.orange;
    }
    if (text.contains('shirt') || text.contains('pants') || text.contains('shoes')) {
      return Colors.blue;
    }
    if (text.contains('phone') || text.contains('laptop')) {
      return Colors.grey;
    }
    if (text.contains('bus') || text.contains('train') || text.contains('taxi')) {
      return Colors.blue;
    }
    if (text.contains('hospital') || text.contains('doctor')) {
      return Colors.red;
    }
    if (text.contains('hello') || text.contains('thank')) {
      return Colors.purple;
    }
    if (text.contains('price') || text.contains('discount')) {
      return Colors.green;
    }
    
    return Colors.blue;
  }
}
