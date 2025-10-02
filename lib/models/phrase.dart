class Phrase {
  final int id;
  final int subcategoryId;
  final String? image;
  final String english;
  final String vietnamese;
  final String myanmar;
  final String? audioEn;
  final String? audioVi;
  final String? audioMy;
  final bool isFavorite;
  final DateTime lastUsed;

  Phrase({
    required this.id,
    required this.subcategoryId,
    this.image,
    required this.english,
    required this.vietnamese,
    required this.myanmar,
    this.audioEn,
    this.audioVi,
    this.audioMy,
    this.isFavorite = false,
    DateTime? lastUsed,
  }) : lastUsed = lastUsed ?? DateTime.now();

  Phrase copyWith({
    int? id,
    int? subcategoryId,
    String? image,
    String? english,
    String? vietnamese,
    String? myanmar,
    String? audioEn,
    String? audioVi,
    String? audioMy,
    bool? isFavorite,
    DateTime? lastUsed,
  }) {
    return Phrase(
      id: id ?? this.id,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      image: image ?? this.image,
      english: english ?? this.english,
      vietnamese: vietnamese ?? this.vietnamese,
      myanmar: myanmar ?? this.myanmar,
      audioEn: audioEn ?? this.audioEn,
      audioVi: audioVi ?? this.audioVi,
      audioMy: audioMy ?? this.audioMy,
      isFavorite: isFavorite ?? this.isFavorite,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subcategory_id': subcategoryId,
      'image': image,
      'english': english,        // ✅ Maps to 'english' column
      'vietnamese': vietnamese,  // ✅ Maps to 'vietnamese' column
      'myanmar': myanmar,        // ✅ Maps to 'myanmar' column
      'audio_en': audioEn,
      'audio_vi': audioVi,
      'audio_my': audioMy,
      'isFavorite': isFavorite ? 1 : 0,
      'lastUsed': lastUsed.millisecondsSinceEpoch,
    };
  }

  factory Phrase.fromMap(Map<String, dynamic> map) {
    return Phrase(
      id: map['id'],
      subcategoryId: map['subcategory_id'],
      image: map['image'],
      english: map['english'],        // ✅ Changed from 'en' to 'english'
      vietnamese: map['vietnamese'],  // ✅ Changed from 'vi' to 'vietnamese'
      myanmar: map['myanmar'],        // ✅ Changed from 'my' to 'myanmar'
      audioEn: map['audio_en'],
      audioVi: map['audio_vi'],
      audioMy: map['audio_my'],
      isFavorite: map['isFavorite'] == 1,
      lastUsed: DateTime.fromMillisecondsSinceEpoch(map['lastUsed']),
    );
  }
}
