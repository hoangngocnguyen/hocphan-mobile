import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_easy/features/product/widgets/product_cart.dart';
import 'package:shop_easy/features/product/models/product_model.dart';

void main() {
  testWidgets('ProductCart renders and handles tap in constrained width', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              child: ProductCart(
                product: Product(
                  id: 1,
                  title: 'Giày Sneaker Thể Thao Nam Nữ',
                  description: '',
                  thumbnail: '',
                  images: const [],
                  price: 600000,
                  discountPercentage: 25,
                  rating: 4.8,
                ),
                addToCart: () {},
                onFavoritePressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Thêm vào giỏ'));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
