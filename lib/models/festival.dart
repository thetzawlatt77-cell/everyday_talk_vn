class Festival {
  final int id;
  final String name;
  final String vietnameseName;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String imageUrl;
  final List<String> relatedPhrases;
  final String category; // 'major', 'cultural', 'religious'
  final bool isActive;

  Festival({
    required this.id,
    required this.name,
    required this.vietnameseName,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.imageUrl,
    required this.relatedPhrases,
    required this.category,
  }) : isActive = _isCurrentlyActive(startDate, endDate);

  static bool _isCurrentlyActive(DateTime start, DateTime end) {
    final now = DateTime.now();
    final currentDate = DateTime(now.year, now.month, now.day);
    final startDateNormalized = DateTime(start.year, start.month, start.day);
    final endDateNormalized = DateTime(end.year, end.month, end.day);
    
    return currentDate.isAfter(startDateNormalized.subtract(const Duration(days: 1))) &&
           currentDate.isBefore(endDateNormalized.add(const Duration(days: 1)));
  }

  bool get isUpcoming {
    final now = DateTime.now();
    final currentDate = DateTime(now.year, now.month, now.day);
    final startDateNormalized = DateTime(this.startDate.year, this.startDate.month, this.startDate.day);
    
    return currentDate.isBefore(startDateNormalized);
  }

  bool get isOngoing {
    return isActive;
  }

  int get daysUntilStart {
    final now = DateTime.now();
    final currentDate = DateTime(now.year, now.month, now.day);
    final startDateNormalized = DateTime(this.startDate.year, this.startDate.month, this.startDate.day);
    
    return startDateNormalized.difference(currentDate).inDays;
  }

  int get daysUntilEnd {
    final now = DateTime.now();
    final currentDate = DateTime(now.year, now.month, now.day);
    final endDate = DateTime(this.endDate.year, this.endDate.month, this.endDate.day);
    
    return endDate.difference(currentDate).inDays;
  }

  String get statusText {
    if (isOngoing) {
      if (daysUntilEnd == 0) {
        return 'Last day today!';
      } else if (daysUntilEnd == 1) {
        return 'Ends tomorrow';
      } else {
        return 'Ends in $daysUntilEnd days';
      }
    } else if (isUpcoming) {
      if (daysUntilStart == 0) {
        return 'Starts today!';
      } else if (daysUntilStart == 1) {
        return 'Starts tomorrow';
      } else {
        return 'Starts in $daysUntilStart days';
      }
    } else {
      return 'Recently ended';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'vietnameseName': vietnameseName,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'imageUrl': imageUrl,
      'relatedPhrases': relatedPhrases,
      'category': category,
    };
  }

  factory Festival.fromMap(Map<String, dynamic> map) {
    return Festival(
      id: map['id'],
      name: map['name'],
      vietnameseName: map['vietnameseName'],
      description: map['description'],
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      imageUrl: map['imageUrl'],
      relatedPhrases: List<String>.from(map['relatedPhrases']),
      category: map['category'],
    );
  }
}
