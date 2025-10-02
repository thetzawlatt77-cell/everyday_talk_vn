class Food {
  final int id;
  final String name;
  final String vietnameseName;
  final String myanmarName;
  final String description;
  final String category; // 'noodles', 'rice', 'bread', 'drinks', 'desserts'
  final String imageUrl;
  final List<String> ingredients;
  final List<String> relatedPhrases;
  final bool isVegetarian;
  final bool isSpicy;
  final String priceRange; // 'budget', 'moderate', 'premium'
  final String region; // 'north', 'central', 'south', 'nationwide'

  Food({
    required this.id,
    required this.name,
    required this.vietnameseName,
    required this.myanmarName,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.ingredients,
    required this.relatedPhrases,
    required this.isVegetarian,
    required this.isSpicy,
    required this.priceRange,
    required this.region,
  });

  String get displayName => '$name ($vietnameseName)';
  
  String get dietaryInfo {
    List<String> info = [];
    if (isVegetarian) info.add('Vegetarian');
    if (isSpicy) info.add('Spicy');
    return info.join(' • ');
  }

  String get priceIcon {
    switch (priceRange) {
      case 'budget':
        return '💰';
      case 'moderate':
        return '💰💰';
      case 'premium':
        return '💰💰💰';
      default:
        return '💰';
    }
  }

  String get regionIcon {
    switch (region) {
      case 'north':
        return '🏔️';
      case 'central':
        return '🌊';
      case 'south':
        return '🌴';
      case 'nationwide':
        return '🇻🇳';
      default:
        return '🇻🇳';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'vietnameseName': vietnameseName,
      'myanmarName': myanmarName,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'ingredients': ingredients,
      'relatedPhrases': relatedPhrases,
      'isVegetarian': isVegetarian,
      'isSpicy': isSpicy,
      'priceRange': priceRange,
      'region': region,
    };
  }

  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      id: map['id'],
      name: map['name'],
      vietnameseName: map['vietnameseName'],
      myanmarName: map['myanmarName'],
      description: map['description'],
      category: map['category'],
      imageUrl: map['imageUrl'],
      ingredients: List<String>.from(map['ingredients']),
      relatedPhrases: List<String>.from(map['relatedPhrases']),
      isVegetarian: map['isVegetarian'] ?? false,
      isSpicy: map['isSpicy'] ?? false,
      priceRange: map['priceRange'] ?? 'moderate',
      region: map['region'] ?? 'nationwide',
    );
  }
}
