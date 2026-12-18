import 'package:flutter_test/flutter_test.dart';
import 'package:shop_unit_tests/models/product.dart';

void main() {
  group('Модель Product', () {
    test('fromJson парсить усі поля', () {
      final json = {
        'id': 'p1',
        'name': 'Футболка',
        'price': 500.0,
        'discountPercent': 10,
      };

      final product = Product.fromJson(json);

      expect(product.id, 'p1');
      expect(product.name, 'Футболка');
      expect(product.price, 500.0);
      expect(product.discountPercent, 10);
    });

    test('fromJson застосовує значення за замовчуванням для відсутніх полів', () {
      final json = <String, dynamic>{};

      final product = Product.fromJson(json);

      expect(product.id, '');
      expect(product.name, '');
      expect(product.price, 0);
      expect(product.discountPercent, 0);
    });

    test('toJson повертає коректну мапу з discountedPrice', () {
      const product = Product(
        id: 'p1',
        name: 'Футболка',
        price: 500,
        discountPercent: 20,
      );

      final json = product.toJson();

      expect(json['id'], 'p1');
      expect(json['name'], 'Футболка');
      expect(json['price'], 500);
      expect(json['discountPercent'], 20);
      expect(json['discountedPrice'], 400);
    });

    test('copyWith оновлює лише вказане поле', () {
      const original = Product(
        id: 'p1',
        name: 'Футболка',
        price: 500,
        discountPercent: 10,
      );

      final copy = original.copyWith(price: 600);

      expect(copy.price, 600);
      expect(copy.name, 'Футболка');
      expect(copy.id, 'p1');
      expect(copy.discountPercent, 10);
    });

    test('порівняння рівності працює за значенням', () {
      const a = Product(id: 'p1', name: 'Футболка', price: 500);
      const b = Product(id: 'p1', name: 'Футболка', price: 500);
      const c = Product(id: 'p1', name: 'Футболка', price: 600);

      expect(a, equals(b));
      expect(a == c, isFalse);
    });

    test('discountedPrice повертає ціну без знижки', () {
      const product = Product(id: 'p1', name: 'Футболка', price: 500);

      expect(product.discountedPrice, 500);
    });

    test('discountedPrice застосовує discountPercent', () {
      const product = Product(
        id: 'p1',
        name: 'Футболка',
        price: 500,
        discountPercent: 25,
      );

      expect(product.discountedPrice, 375);
    });

    test('discountedPrice при 100% знижці повертає 0', () {
      const product = Product(
        id: 'p1',
        name: 'Футболка',
        price: 500,
        discountPercent: 100,
      );

      expect(product.discountedPrice, 0);
    });
  });
}