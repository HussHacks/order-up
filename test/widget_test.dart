import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:order_up/models/product_model.dart';
import 'package:order_up/widgets/food_image.dart';

void main() {
  testWidgets('renders a bundled image for a product without a URL', (
    WidgetTester tester,
  ) async {
    final product = ProductModel(
      id: 'pasta-1',
      name: 'Pasta',
      description: '',
      price: 10,
      imageUrl: '',
      category: 'Entrees',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 120,
          height: 120,
          child: FoodImage(product: product, width: 120, height: 120),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/food_pasta.jpg',
    );
  });
}
