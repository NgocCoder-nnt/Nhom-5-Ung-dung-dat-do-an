
class Restaurant {
  final int id;
  final String name;
  final String address;
  final String image;
  final String description;
  final double rating;
  final double latitude;
  final double longitude;

  Restaurant({
    required this.id,
    required this.name,
    required this.address,
    required this.image,
    required this.description,
    required this.rating,
    required this.latitude,
    required this.longitude,
  });

  factory Restaurant.fromMap(Map<String, dynamic> map) {
    return Restaurant(
      id: map['id'] as int,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      image: map['image'] ?? '',
      description: map['description'] ?? '',
      rating: (map['rating'] as num).toDouble(),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'image': image,
      'description': description,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
