class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isPopular;
  final int preparationTime; // in minutes
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final bool isAvailable;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isPopular = false,
    this.preparationTime = 30,
    this.rating = 4.5,
    this.reviewCount = 0,
    this.tags = const [],
    this.isAvailable = true,
  });

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? '',
      isPopular: map['isPopular'] ?? false,
      preparationTime: map['preparationTime'] ?? 30,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: map['reviewCount'] ?? 0,
      tags: List<String>.from(map['tags'] ?? []),
      isAvailable: map['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isPopular': isPopular,
      'preparationTime': preparationTime,
      'rating': rating,
      'reviewCount': reviewCount,
      'tags': tags,
      'isAvailable': isAvailable,
    };
  }
}