class TourService {
  final int id;
  final String name;
  final String type; // 'cultural', 'adventure', 'food', 'transport', 'guide'
  final String description;
  final String vietnameseName;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String priceRange; // 'budget', 'moderate', 'premium', 'luxury'
  final double? price;
  final String? currency;
  final String duration; // 'half_day', 'full_day', 'multi_day'
  final List<String> languages;
  final List<String> includedServices;
  final List<String> excludedServices;
  final String region; // 'north', 'central', 'south', 'nationwide'
  final String? website;
  final String? phoneNumber;
  final String? email;
  final String? whatsapp;
  final bool isVerified;
  final bool isFeatured;
  final List<String> tags; // 'family_friendly', 'solo_traveler', 'group', 'photography'
  final String? notes;

  TourService({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.vietnameseName,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.priceRange,
    this.price,
    this.currency,
    required this.duration,
    required this.languages,
    required this.includedServices,
    required this.excludedServices,
    required this.region,
    this.website,
    this.phoneNumber,
    this.email,
    this.whatsapp,
    required this.isVerified,
    required this.isFeatured,
    required this.tags,
    this.notes,
  });

  String get typeIcon {
    switch (type) {
      case 'cultural':
        return '🏛️';
      case 'adventure':
        return '🏔️';
      case 'food':
        return '🍜';
      case 'transport':
        return '🚌';
      case 'guide':
        return '👨‍🏫';
      default:
        return '🎯';
    }
  }

  String get priceIcon {
    switch (priceRange) {
      case 'budget':
        return '💰';
      case 'moderate':
        return '💰💰';
      case 'premium':
        return '💰💰💰';
      case 'luxury':
        return '💰💰💰💰';
      default:
        return '💰💰';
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

  String get durationText {
    switch (duration) {
      case 'half_day':
        return 'Half Day';
      case 'full_day':
        return 'Full Day';
      case 'multi_day':
        return 'Multi Day';
      default:
        return duration;
    }
  }

  String get priceDisplay {
    if (price != null && currency != null) {
      return '$price $currency';
    } else {
      return priceRange;
    }
  }

  bool get hasContactInfo => 
    phoneNumber != null || email != null || whatsapp != null || website != null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'description': description,
      'vietnameseName': vietnameseName,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'priceRange': priceRange,
      'price': price,
      'currency': currency,
      'duration': duration,
      'languages': languages,
      'includedServices': includedServices,
      'excludedServices': excludedServices,
      'region': region,
      'website': website,
      'phoneNumber': phoneNumber,
      'email': email,
      'whatsapp': whatsapp,
      'isVerified': isVerified,
      'isFeatured': isFeatured,
      'tags': tags,
      'notes': notes,
    };
  }

  factory TourService.fromMap(Map<String, dynamic> map) {
    return TourService(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      description: map['description'],
      vietnameseName: map['vietnameseName'],
      imageUrl: map['imageUrl'],
      rating: map['rating']?.toDouble() ?? 0.0,
      reviewCount: map['reviewCount'] ?? 0,
      priceRange: map['priceRange'] ?? 'moderate',
      price: map['price']?.toDouble(),
      currency: map['currency'],
      duration: map['duration'] ?? 'full_day',
      languages: List<String>.from(map['languages'] ?? []),
      includedServices: List<String>.from(map['includedServices'] ?? []),
      excludedServices: List<String>.from(map['excludedServices'] ?? []),
      region: map['region'] ?? 'nationwide',
      website: map['website'],
      phoneNumber: map['phoneNumber'],
      email: map['email'],
      whatsapp: map['whatsapp'],
      isVerified: map['isVerified'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      tags: List<String>.from(map['tags'] ?? []),
      notes: map['notes'],
    );
  }
}
