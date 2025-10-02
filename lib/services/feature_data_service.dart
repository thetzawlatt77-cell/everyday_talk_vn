import '../models/festival.dart';
import '../models/food.dart';
import '../models/exchange_service.dart';
import '../models/tour_service.dart';

class FeatureDataService {
  static final FeatureDataService _instance = FeatureDataService._internal();
  factory FeatureDataService() => _instance;
  FeatureDataService._internal();

  // Sample festival data with reactive date logic
  List<Festival> getFestivals() {
    final now = DateTime.now();
    final currentYear = now.year;
    
    return [
      // Tet (Lunar New Year) - Most important festival
      Festival(
        id: 1,
        name: 'Tet (Lunar New Year)',
        vietnameseName: 'Tết Nguyên Đán',
        description: 'The most important and popular holiday in Vietnam, marking the arrival of spring and the new year according to the lunar calendar.',
        startDate: DateTime(currentYear, 1, 22), // Approximate date for 2024
        endDate: DateTime(currentYear, 1, 26),
        imageUrl: 'assets/images/tet_festival.jpg',
        relatedPhrases: [
          'Chúc Mừng Năm Mới',
          'Happy New Year',
          'Kung Hei Fat Choi',
          'Xin Chào',
          'Cảm ơn',
        ],
        category: 'major',
      ),
      
      // Mid-Autumn Festival
      Festival(
        id: 2,
        name: 'Mid-Autumn Festival',
        vietnameseName: 'Tết Trung Thu',
        description: 'A harvest festival celebrated on the 15th day of the 8th lunar month, featuring lanterns, mooncakes, and family gatherings.',
        startDate: DateTime(currentYear, 9, 29), // Approximate date for 2024
        endDate: DateTime(currentYear, 9, 29),
        imageUrl: 'assets/images/mid_autumn.jpg',
        relatedPhrases: [
          'Tết Trung Thu',
          'Mid-Autumn Festival',
          'Mooncake',
          'Lantern',
          'Family gathering',
        ],
        category: 'cultural',
      ),
      
      // Hung Kings Festival
      Festival(
        id: 3,
        name: 'Hung Kings Festival',
        vietnameseName: 'Giỗ Tổ Hùng Vương',
        description: 'A national holiday commemorating the Hung Kings, the legendary founders of Vietnam.',
        startDate: DateTime(currentYear, 4, 18), // Approximate date for 2024
        endDate: DateTime(currentYear, 4, 18),
        imageUrl: 'assets/images/hung_kings.jpg',
        relatedPhrases: [
          'Giỗ Tổ Hùng Vương',
          'Hung Kings Festival',
          'National holiday',
          'Vietnamese history',
          'Cultural heritage',
        ],
        category: 'cultural',
      ),
      
      // Lantern Festival (Hoi An)
      Festival(
        id: 4,
        name: 'Hoi An Lantern Festival',
        vietnameseName: 'Lễ Hội Đèn Lồng Hội An',
        description: 'Monthly full moon celebration in Hoi An where the old town is lit by thousands of colorful lanterns.',
        startDate: DateTime(currentYear, 2, 24), // Full moon dates vary
        endDate: DateTime(currentYear, 2, 24),
        imageUrl: 'assets/images/hoi_an_lanterns.jpg',
        relatedPhrases: [
          'Đèn lồng',
          'Lantern',
          'Hoi An',
          'Full moon',
          'Beautiful',
        ],
        category: 'cultural',
      ),
    ];
  }

  // Sample food data
  List<Food> getFoods() {
    return [
      // Pho
      Food(
        id: 1,
        name: 'Pho',
        vietnameseName: 'Phở',
        myanmarName: 'ဖိုး',
        description: 'Traditional Vietnamese noodle soup with rice noodles, herbs, and meat (usually beef or chicken).',
        category: 'noodles',
        imageUrl: 'assets/images/pho.jpg',
        ingredients: ['Rice noodles', 'Beef/chicken', 'Bean sprouts', 'Herbs', 'Broth'],
        relatedPhrases: [
          'Tôi muốn ăn phở',
          'I want to eat pho',
          'Phở bò',
          'Beef pho',
          'Phở gà',
          'Chicken pho',
        ],
        isVegetarian: false,
        isSpicy: false,
        priceRange: 'budget',
        region: 'nationwide',
      ),
      
      // Banh Mi
      Food(
        id: 2,
        name: 'Banh Mi',
        vietnameseName: 'Bánh Mì',
        myanmarName: 'ဘန်းမီး',
        description: 'Vietnamese baguette sandwich filled with various ingredients like meat, vegetables, and herbs.',
        category: 'bread',
        imageUrl: 'assets/images/banh_mi.jpg',
        ingredients: ['Baguette', 'Pork/chicken', 'Vegetables', 'Herbs', 'Sauce'],
        relatedPhrases: [
          'Bánh mì thịt nướng',
          'Grilled pork sandwich',
          'Bánh mì chay',
          'Vegetarian sandwich',
          'Tôi muốn bánh mì',
          'I want a sandwich',
        ],
        isVegetarian: false,
        isSpicy: false,
        priceRange: 'budget',
        region: 'nationwide',
      ),
      
      // Bun Cha
      Food(
        id: 3,
        name: 'Bun Cha',
        vietnameseName: 'Bún Chả',
        myanmarName: 'ဘွန်းချာ',
        description: 'Grilled pork served with rice vermicelli, fresh herbs, and dipping sauce.',
        category: 'noodles',
        imageUrl: 'assets/images/bun_cha.jpg',
        ingredients: ['Rice vermicelli', 'Grilled pork', 'Fresh herbs', 'Dipping sauce', 'Vegetables'],
        relatedPhrases: [
          'Bún chả',
          'Grilled pork with noodles',
          'Tôi muốn bún chả',
          'I want bun cha',
          'Ngon quá',
          'Very delicious',
        ],
        isVegetarian: false,
        isSpicy: false,
        priceRange: 'moderate',
        region: 'north',
      ),
    ];
  }

  // Sample exchange services
  List<ExchangeService> getExchangeServices() {
    return [
      // Banks
      ExchangeService(
        id: 1,
        name: 'Vietcombank',
        type: 'bank',
        address: '198 Tran Quang Khai, Hoan Kiem, Hanoi',
        latitude: 21.0285,
        longitude: 105.8542,
        phoneNumber: '+84 24 3944 6699',
        website: 'https://www.vietcombank.com.vn',
        supportedCurrencies: ['USD', 'EUR', 'GBP', 'JPY', 'AUD', 'SGD'],
        rating: 4.5,
        reviewCount: 1250,
        priceRange: 'competitive',
        openingHours: ['8:00 AM - 5:00 PM'],
        isOpen24Hours: false,
        features: ['credit_card', 'debit_card', 'cash', 'online_transfer'],
        safetyLevel: 'high',
        notes: 'Major Vietnamese bank with competitive rates',
      ),
      
      // Exchange Office
      ExchangeService(
        id: 2,
        name: 'Gold Exchange Center',
        type: 'exchange_office',
        address: '45 Hang Bac, Hoan Kiem, Hanoi',
        latitude: 21.0292,
        longitude: 105.8517,
        phoneNumber: '+84 24 3825 1234',
        website: null,
        supportedCurrencies: ['USD', 'EUR', 'GBP', 'JPY', 'KRW', 'THB'],
        rating: 4.2,
        reviewCount: 890,
        priceRange: 'competitive',
        openingHours: ['8:00 AM - 8:00 PM'],
        isOpen24Hours: false,
        features: ['cash'],
        safetyLevel: 'medium',
        notes: 'Popular exchange office in Old Quarter',
      ),
      
      // ATM
      ExchangeService(
        id: 3,
        name: 'ATM Network',
        type: 'atm',
        address: 'Various locations across Vietnam',
        latitude: null,
        longitude: null,
        phoneNumber: '+84 24 3944 6699',
        website: 'https://www.vietcombank.com.vn',
        supportedCurrencies: ['VND'],
        rating: 4.0,
        reviewCount: 2100,
        priceRange: 'standard',
        openingHours: ['24/7'],
        isOpen24Hours: true,
        features: ['debit_card', 'credit_card'],
        safetyLevel: 'high',
        notes: 'Widely available ATMs for cash withdrawal',
      ),
    ];
  }

  // Sample tour services
  List<TourService> getTourServices() {
    return [
      // Cultural Tour
      TourService(
        id: 1,
        name: 'Hanoi Cultural Heritage Tour',
        type: 'cultural',
        description: 'Explore the rich cultural heritage of Hanoi including temples, museums, and historical sites.',
        vietnameseName: 'Tour Di Sản Văn Hóa Hà Nội',
        imageUrl: 'assets/images/hanoi_cultural.jpg',
        rating: 4.8,
        reviewCount: 456,
        priceRange: 'moderate',
        price: 45.0,
        currency: 'USD',
        duration: 'full_day',
        languages: ['English', 'Vietnamese', 'French'],
        includedServices: ['Professional guide', 'Transportation', 'Entrance fees', 'Lunch'],
        excludedServices: ['Personal expenses', 'Tips', 'Hotel pickup'],
        region: 'north',
        website: 'https://example.com/hanoi-cultural',
        phoneNumber: '+84 24 1234 5678',
        email: 'info@hanoitours.com',
        whatsapp: '+84 912 345 678',
        isVerified: true,
        isFeatured: true,
        tags: ['family_friendly', 'cultural', 'historical'],
        notes: 'Perfect for first-time visitors to Hanoi',
      ),
      
      // Food Tour
      TourService(
        id: 2,
        name: 'Saigon Street Food Adventure',
        type: 'food',
        description: 'Discover the best street food in Ho Chi Minh City with local food experts.',
        vietnameseName: 'Khám Phá Ẩm Thực Đường Phố Sài Gòn',
        imageUrl: 'assets/images/saigon_food.jpg',
        rating: 4.9,
        reviewCount: 789,
        priceRange: 'budget',
        price: 25.0,
        currency: 'USD',
        duration: 'half_day',
        languages: ['English', 'Vietnamese'],
        includedServices: ['Food guide', 'All food samples', 'Water', 'Local insights'],
        excludedServices: ['Transportation', 'Hotel pickup', 'Additional food'],
        region: 'south',
        website: 'https://example.com/saigon-food',
        phoneNumber: '+84 28 9876 5432',
        email: 'food@saigontours.com',
        whatsapp: '+84 987 654 321',
        isVerified: true,
        isFeatured: true,
        tags: ['food_lover', 'cultural', 'local_experience'],
        notes: 'Must-try for food enthusiasts',
      ),
      
      // Adventure Tour
      TourService(
        id: 3,
        name: 'Ha Long Bay Kayaking Adventure',
        type: 'adventure',
        description: 'Explore the stunning Ha Long Bay by kayak with experienced adventure guides.',
        vietnameseName: 'Khám Phá Vịnh Hạ Long Bằng Kayak',
        imageUrl: 'assets/images/halong_kayak.jpg',
        rating: 4.7,
        reviewCount: 234,
        priceRange: 'premium',
        price: 120.0,
        currency: 'USD',
        duration: 'multi_day',
        languages: ['English', 'Vietnamese'],
        includedServices: ['Kayak equipment', 'Safety gear', 'Accommodation', 'All meals', 'Guide'],
        excludedServices: ['Transportation to Ha Long', 'Personal expenses', 'Tips'],
        region: 'north',
        website: 'https://example.com/halong-adventure',
        phoneNumber: '+84 33 4567 8901',
        email: 'adventure@halongtours.com',
        whatsapp: '+84 876 543 210',
        isVerified: true,
        isFeatured: false,
        tags: ['adventure', 'nature', 'water_sports'],
        notes: 'Perfect for adventure seekers and nature lovers',
      ),
    ];
  }

  // Get current festival status
  Festival? getCurrentFestival() {
    final festivals = getFestivals();
    return festivals.firstWhere(
      (festival) => festival.isActive,
      orElse: () => festivals.first,
    );
  }

  // Get upcoming festivals
  List<Festival> getUpcomingFestivals() {
    final festivals = getFestivals();
    return festivals.where((festival) => festival.isUpcoming).toList();
  }

  // Get food by category
  List<Food> getFoodsByCategory(String category) {
    final foods = getFoods();
    return foods.where((food) => food.category == category).toList();
  }

  // Get exchange services by type
  List<ExchangeService> getExchangeServicesByType(String type) {
    final services = getExchangeServices();
    return services.where((service) => service.type == type).toList();
  }

  // Get tour services by type
  List<TourService> getTourServicesByType(String type) {
    final services = getTourServices();
    return services.where((service) => service.type == type).toList();
  }
}
