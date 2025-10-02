class ExchangeService {
  final int id;
  final String name;
  final String type; // 'bank', 'exchange_office', 'atm', 'online'
  final String address;
  final double? latitude;
  final double? longitude;
  final String phoneNumber;
  final String? website;
  final List<String> supportedCurrencies;
  final double rating;
  final int reviewCount;
  final String priceRange; // 'competitive', 'standard', 'premium'
  final List<String> openingHours;
  final bool isOpen24Hours;
  final List<String> features; // 'credit_card', 'debit_card', 'cash', 'online_transfer'
  final String safetyLevel; // 'high', 'medium', 'low'
  final String? notes;

  ExchangeService({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    this.latitude,
    this.longitude,
    required this.phoneNumber,
    this.website,
    required this.supportedCurrencies,
    required this.rating,
    required this.reviewCount,
    required this.priceRange,
    required this.openingHours,
    required this.isOpen24Hours,
    required this.features,
    required this.safetyLevel,
    this.notes,
  });

  String get typeIcon {
    switch (type) {
      case 'bank':
        return '🏦';
      case 'exchange_office':
        return '💱';
      case 'atm':
        return '🏧';
      case 'online':
        return '🌐';
      default:
        return '💱';
    }
  }

  String get safetyIcon {
    switch (safetyLevel) {
      case 'high':
        return '🟢';
      case 'medium':
        return '🟡';
      case 'low':
        return '🔴';
      default:
        return '🟡';
    }
  }

  String get priceIcon {
    switch (priceRange) {
      case 'competitive':
        return '💰';
      case 'standard':
        return '💰💰';
      case 'premium':
        return '💰💰💰';
      default:
        return '💰💰';
    }
  }

  bool get hasLocation => latitude != null && longitude != null;

  String get statusText {
    if (isOpen24Hours) {
      return 'Open 24/7';
    } else {
      return 'Check hours';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phoneNumber': phoneNumber,
      'website': website,
      'supportedCurrencies': supportedCurrencies,
      'rating': rating,
      'reviewCount': reviewCount,
      'priceRange': priceRange,
      'openingHours': openingHours,
      'isOpen24Hours': isOpen24Hours,
      'features': features,
      'safetyLevel': safetyLevel,
      'notes': notes,
    };
  }

  factory ExchangeService.fromMap(Map<String, dynamic> map) {
    return ExchangeService(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      address: map['address'],
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      phoneNumber: map['phoneNumber'],
      website: map['website'],
      supportedCurrencies: List<String>.from(map['supportedCurrencies']),
      rating: map['rating']?.toDouble() ?? 0.0,
      reviewCount: map['reviewCount'] ?? 0,
      priceRange: map['priceRange'] ?? 'standard',
      openingHours: List<String>.from(map['openingHours'] ?? []),
      isOpen24Hours: map['isOpen24Hours'] ?? false,
      features: List<String>.from(map['features'] ?? []),
      safetyLevel: map['safetyLevel'] ?? 'medium',
      notes: map['notes'],
    );
  }
}
