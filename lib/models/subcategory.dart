class Subcategory {
  final int id;
  final int categoryId;
  final String name;

  Subcategory({
    required this.id,
    required this.categoryId,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
    };
  }

  factory Subcategory.fromMap(Map<String, dynamic> map) {
    return Subcategory(
      id: map['id'],
      categoryId: map['category_id'],
      name: map['name'],
    );
  }
}
