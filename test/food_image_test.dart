import 'package:flutter_test/flutter_test.dart';
import 'package:order_up/models/cart_item_model.dart';
import 'package:order_up/models/product_model.dart';
import 'package:order_up/providers/cart_provider.dart';
import 'package:order_up/providers/product_provider.dart';
import 'package:order_up/widgets/food_image.dart';

void main() {
  group('FoodImage fallback asset', () {
    test('matches product names when image URLs are absent', () {
      final product = ProductModel(
        id: 'burger-1',
        name: 'Classic Burger',
        description: '',
        price: 8,
        imageUrl: '',
        category: 'Meals',
      );

      expect(
        FoodImage.fallbackAssetFor(product),
        'assets/images/food_burger.jpg',
      );
    });

    test('uses the product category when its name is unrecognized', () {
      final product = ProductModel(
        id: 'special-1',
        name: 'Chef Special',
        description: '',
        price: 12,
        imageUrl: '',
        category: 'Sushi',
      );

      expect(
        FoodImage.fallbackAssetFor(product),
        'assets/images/food_sushi.jpg',
      );
    });

    test('uses a general food image for unknown products', () {
      final product = ProductModel(
        id: 'special-2',
        name: 'Chef Special',
        description: '',
        price: 12,
        imageUrl: '',
        category: 'Specials',
      );

      expect(
        FoodImage.fallbackAssetFor(product),
        'assets/images/food_default.jpg',
      );
    });

    test('does not classify steak as tea', () {
      final product = ProductModel(
        id: 'steak-1',
        name: 'Steak',
        description: '',
        price: 18,
        imageUrl: '',
        category: 'Entrees',
      );

      expect(
        FoodImage.fallbackAssetFor(product),
        'assets/images/food_default.jpg',
      );
    });
  });

  test(
    'cart item data preserves category for order history image fallback',
    () {
      final item = CartItemModel(
        id: 'item-1',
        product: ProductModel(
          id: 'special-1',
          name: 'Chef Special',
          description: '',
          price: 12,
          imageUrl: '',
          category: 'Sushi',
        ),
      );

      final restored = CartItemModel.fromMap(item.id, item.toMap());

      expect(restored.product.category, 'Sushi');
      expect(
        FoodImage.fallbackAssetFor(restored.product),
        'assets/images/food_sushi.jpg',
      );
    },
  );

  test('cart provider preserves special instructions for a new item', () {
    final cart = CartProvider();
    final product = ProductModel(
      id: 'burger-1',
      name: 'Classic Burger',
      description: '',
      price: 8,
      imageUrl: '',
      category: 'Meals',
    );

    cart.addItem(product, specialInstructions: const ['No onions']);

    expect(cart.items.single.specialInstructions, ['No onions']);
  });

  test('category filtering ignores case and keeps all products for All', () {
    final products = [
      ProductModel(
        id: 'pizza-1',
        name: 'Pizza',
        description: '',
        price: 12,
        imageUrl: '',
        category: 'Pizza',
      ),
      ProductModel(
        id: 'sushi-1',
        name: 'Sushi',
        description: '',
        price: 14,
        imageUrl: '',
        category: 'Sushi',
      ),
    ];

    expect(
      ProductProvider.filterByCategory(
        products,
        'pIzZa',
      ).map((product) => product.id),
      ['pizza-1'],
    );
    expect(ProductProvider.filterByCategory(products, 'All'), hasLength(2));
  });

  test('classifications include categories used by products', () {
    final products = [
      ProductModel(
        id: 'pizza-1',
        name: 'Pizza',
        description: '',
        price: 12,
        imageUrl: '',
        category: 'Pizza',
      ),
      ProductModel(
        id: 'burger-1',
        name: 'Burger',
        description: '',
        price: 10,
        imageUrl: '',
        category: 'Burgers',
      ),
    ];

    expect(ProductProvider.mergeCategories(['Desserts'], products), [
      'All',
      'Desserts',
      'Burgers',
      'Pizza',
    ]);
  });
}
