import 'package:flutter_test/flutter_test.dart';
import 'package:flux_advanced/features/data/models/products/product_model.dart';

void main() {
  test('ProductModel.fromJson + toEntity computes discountedPrice', () {
    final entity = ProductModel.fromJson(const {
      'id': 1,
      'title': 'X',
      'description': 'd',
      'price': 100,
      'discountPercentage': 10,
      'rating': 4.0,
      'thumbnail': 't',
      'images': <String>[],
      'brand': 'b',
      'category': 'c',
    }).toEntity();

    expect(entity.price, 100);
    expect(entity.discountedPrice, closeTo(90, 0.01));
  });
}
