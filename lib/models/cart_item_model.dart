import 'product_model.dart';

class CartItemModel {
  final String id;
  final ProductModel product;
  int quantity;
  final List<String> specialInstructions;

  CartItemModel({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.specialInstructions = const [],
  });

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.name,
      'productPrice': product.price,
      'productImageUrl': product.imageUrl,
      'productCategory': product.category,
      'quantity': quantity,
      'specialInstructions': specialInstructions,
      'totalPrice': totalPrice,
    };
  }

  factory CartItemModel.fromMap(String id, Map<String, dynamic> map) {
    return CartItemModel(
      id: id,
      product: ProductModel(
        id: map['productId'] ?? '',
        name: map['productName'] ?? '',
        description: '',
        price: (map['productPrice'] as num?)?.toDouble() ?? 0.0,
        imageUrl: map['productImageUrl'] ?? '',
        category: map['productCategory'] ?? '',
      ),
      quantity: map['quantity'] ?? 1,
      specialInstructions: List<String>.from(map['specialInstructions'] ?? []),
    );
  }

  CartItemModel copyWith({
    int? quantity,
    List<String>? specialInstructions,
  }) {
    return CartItemModel(
      id: id,
      product: product,
      quantity: quantity ?? this.quantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}