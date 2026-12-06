
class Food {
  final int id;
  final int restaurantId;
  final int categoryId;
  final String name;
  final String description;
  final double price;
  final String image;
  final bool isAvailable;
  final double rating;

  Food({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.isAvailable,
    required this.rating,
  });

  // Chuyển dữ liệu SQLite thành đối tượng Food
  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      id: map['id'] as int,
      restaurantId: map['restaurantId'] as int,
      categoryId: map['categoryId'] as int,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num).toDouble(),
      image: map['image'] ?? '',
      isAvailable: (map['isAvailable'] ?? 1) == 1,
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
    );
  }

  // Chuyển đối tượng Food thành dữ liệu SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'isAvailable': isAvailable ? 1 : 0,
      'rating': rating,
    };
  }
}
