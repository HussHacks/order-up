import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:order_up/models/product_model.dart';

class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.product,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
  });

  final ProductModel product;
  final double width;
  final double height;
  final BoxFit fit;

  static const _fallbackAssets = <String, String>{
    'sushi': 'assets/images/food_sushi.jpg',
    'sashimi': 'assets/images/food_sushi.jpg',
    'nigiri': 'assets/images/food_sushi.jpg',
    'pizza': 'assets/images/food_pizza.jpg',
    'burger': 'assets/images/food_burger.jpg',
    'hamburger': 'assets/images/food_burger.jpg',
    'cheeseburger': 'assets/images/food_burger.jpg',
    'pasta': 'assets/images/food_pasta.jpg',
    'spaghetti': 'assets/images/food_pasta.jpg',
    'lasagna': 'assets/images/food_pasta.jpg',
    'ravioli': 'assets/images/food_pasta.jpg',
    'noodle': 'assets/images/food_pasta.jpg',
    'salad': 'assets/images/food_salad.jpg',
    'taco': 'assets/images/food_taco.jpg',
    'burrito': 'assets/images/food_taco.jpg',
    'quesadilla': 'assets/images/food_taco.jpg',
    'nacho': 'assets/images/food_taco.jpg',
    'sandwich': 'assets/images/food_burger.jpg',
    'wrap': 'assets/images/food_taco.jpg',
    'chicken': 'assets/images/food_chicken.jpg',
    'wing': 'assets/images/food_chicken.jpg',
    'tender': 'assets/images/food_chicken.jpg',
    'fry': 'assets/images/food_fries.jpg',
    'potato': 'assets/images/food_fries.jpg',
    'seafood': 'assets/images/food_seafood.jpg',
    'fish': 'assets/images/food_seafood.jpg',
    'salmon': 'assets/images/food_seafood.jpg',
    'shrimp': 'assets/images/food_seafood.jpg',
    'dessert': 'assets/images/food_dessert.jpg',
    'cake': 'assets/images/food_dessert.jpg',
    'cookie': 'assets/images/food_dessert.jpg',
    'brownie': 'assets/images/food_dessert.jpg',
    'donut': 'assets/images/food_dessert.jpg',
    'ice cream': 'assets/images/food_dessert.jpg',
    'drink': 'assets/images/food_drink.jpg',
    'juice': 'assets/images/food_drink.jpg',
    'smoothie': 'assets/images/food_drink.jpg',
    'coffee': 'assets/images/food_drink.jpg',
    'tea': 'assets/images/food_drink.jpg',
    'beverage': 'assets/images/food_drink.jpg',
  };

  static String fallbackAssetFor(ProductModel product) {
    final name = product.name.toLowerCase();
    for (final entry in _fallbackAssets.entries) {
      if (_matches(name, entry.key)) return entry.value;
    }

    final category = product.category.toLowerCase();
    for (final entry in _fallbackAssets.entries) {
      if (_matches(category, entry.key)) return entry.value;
    }

    return 'assets/images/food_default.jpg';
  }

  static bool _matches(String text, String term) {
    if (term == 'tea') return RegExp(r'\btea\b').hasMatch(text);
    return text.contains(term);
  }

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = fallbackAssetFor(product);
    final imageUri = Uri.tryParse(product.imageUrl.trim());
    final hasRemoteImage =
        imageUri != null &&
        (imageUri.scheme == 'http' || imageUri.scheme == 'https') &&
        imageUri.hasAuthority;

    if (!hasRemoteImage) {
      return _fallbackImage(fallbackAsset);
    }

    return CachedNetworkImage(
      imageUrl: product.imageUrl.trim(),
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => _fallbackImage(fallbackAsset),
      errorWidget: (context, url, error) => _fallbackImage(fallbackAsset),
    );
  }

  Widget _fallbackImage(String assetPath) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: const Color(0xFFF3F4F6),
        child: const Icon(Icons.restaurant, color: Color(0xFF9CA3AF)),
      ),
    );
  }
}
