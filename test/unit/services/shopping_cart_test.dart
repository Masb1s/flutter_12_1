import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_unit_tests/models/product.dart';
import 'package:shop_unit_tests/repositories/promo_code_repository.dart';
import 'package:shop_unit_tests/services/shopping_cart.dart';

class MockPromoCodeRepository extends Mock implements PromoCodeRepository {}

void main() {
  late MockPromoCodeRepository mockRepo;
  late ShoppingCart cart;

  const productA = Product(id: 'a', name: 'Футболка', price: 500);
  const productB = Product(
    id: 'b',
    name: 'Джинси',
    price: 1000,
    discountPercent: 20,
  );
  const productC = Product(id: 'c', name: 'Шкарпетки', price: 100);

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() {
    mockRepo = MockPromoCodeRepository();
    cart = ShoppingCart(mockRepo);
  });

  group('ShoppingCart.addItem', () {
    test('додає новий товар у порожній кошик', () {
      const product = productA;
      const quantity = 2;

      cart.addItem(product, quantity);

      expect(cart.items.length, 1);
      expect(cart.items['a']!.quantity, 2);
      expect(cart.isEmpty, isFalse);
    });

    test('збільшує кількість існуючого товару', () {
      cart.addItem(productA, 1);

      cart.addItem(productA, 2);

      expect(cart.items.length, 1);
      expect(cart.items['a']!.quantity, 3);
    });

    test('кількість 0 кидає ArgumentError', () {
      expect(() => cart.addItem(productA, 0), throwsArgumentError);
    });

    test('від\'ємна кількість кидає ArgumentError', () {
      expect(() => cart.addItem(productA, -3), throwsArgumentError);
    });
  });

  group('ShoppingCart.removeItem', () {
    test('видаляє існуючий товар', () {
      cart.addItem(productA, 2);
      cart.addItem(productB, 1);

      cart.removeItem('a');

      expect(cart.items.length, 1);
      expect(cart.items.containsKey('a'), isFalse);
      expect(cart.items.containsKey('b'), isTrue);
    });

    test('нічого не видаляє для неіснуючого товару', () {
      cart.addItem(productA, 1);

      cart.removeItem('unknown');

      expect(cart.items.length, 1);
    });
  });

  group('ShoppingCart.itemCount', () {
    test('сумує кількості всіх елементів', () {
      cart.addItem(productA, 2);
      cart.addItem(productB, 3);

      expect(cart.itemCount, 5);
    });

    test('порожній кошик повертає 0', () {
      expect(cart.itemCount, 0);
    });
  });

  group('ShoppingCart.subtotal', () {
    test('підсумок порожнього кошика дорівнює 0', () {
      expect(cart.subtotal, 0);
    });

    test('сумує товари без знижки', () {
      cart.addItem(productA, 2);
      cart.addItem(productC, 3);

      expect(cart.subtotal, 1300);
    });

    test('використовує discountedPrice для товарів зі знижкою', () {
      cart.addItem(productB, 1);

      expect(cart.subtotal, 800);
    });

    test('змішані товари сумуються коректно', () {
      cart.addItem(productA, 1);
      cart.addItem(productB, 1);

      expect(cart.subtotal, 1300);
    });
  });

  group('ShoppingCart.applyPromoCode', () {
    test('застосовує промокод 10%', () async {
      when(() => mockRepo.getDiscount('SAVE10'))
          .thenAnswer((_) async => 10);

      final ok = await cart.applyPromoCode('SAVE10');

      expect(ok, isTrue);
      expect(cart.promoDiscountPercent, 10);
      expect(cart.appliedPromoCode, 'SAVE10');
    });

    test('застосовує промокод 20%', () async {
      when(() => mockRepo.getDiscount('SAVE20'))
          .thenAnswer((_) async => 20);

      final ok = await cart.applyPromoCode('SAVE20');

      expect(ok, isTrue);
      expect(cart.promoDiscountPercent, 20);
    });

    test('застосовує промокод 30%', () async {
      when(() => mockRepo.getDiscount('SAVE30'))
          .thenAnswer((_) async => 30);

      final ok = await cart.applyPromoCode('SAVE30');

      expect(ok, isTrue);
      expect(cart.promoDiscountPercent, 30);
    });

    test('повертає false для неіснуючого промокоду', () async {
      when(() => mockRepo.getDiscount('INVALID'))
          .thenAnswer((_) async => null);

      final ok = await cart.applyPromoCode('INVALID');

      expect(ok, isFalse);
      expect(cart.promoDiscountPercent, isNull);
    });

    test('повертає false для порожнього промокоду', () async {
      final ok = await cart.applyPromoCode('   ');

      expect(ok, isFalse);
      verifyNever(() => mockRepo.getDiscount(any()));
    });

    test('викликає repository.getDiscount з обрізаним кодом', () async {
      when(() => mockRepo.getDiscount('SAVE10'))
          .thenAnswer((_) async => 10);

      await cart.applyPromoCode('  SAVE10  ');

      verify(() => mockRepo.getDiscount('SAVE10')).called(1);
    });
  });

  group('ShoppingCart.total', () {
    test('total дорівнює subtotal без промокоду', () {
      cart.addItem(productA, 2);

      expect(cart.total, 1000);
    });

    test('total застосовує 10% знижки промокоду', () async {
      when(() => mockRepo.getDiscount('SAVE10'))
          .thenAnswer((_) async => 10);
      cart.addItem(productA, 2);
      await cart.applyPromoCode('SAVE10');

      final result = cart.total;

      expect(result, 900);
    });

    test('total застосовує промокод поверх знижки товару', () async {
      when(() => mockRepo.getDiscount('SAVE20'))
          .thenAnswer((_) async => 20);
      cart.addItem(productB, 1);
      await cart.applyPromoCode('SAVE20');

      final result = cart.total;

      expect(result, closeTo(640, 0.01));
    });

    test('total порожнього кошика дорівнює 0', () {
      expect(cart.total, 0);
    });
  });

  group('ShoppingCart.clear', () {
    test('очищує товари та промокод', () async {
      when(() => mockRepo.getDiscount('SAVE10'))
          .thenAnswer((_) async => 10);
      cart.addItem(productA, 2);
      await cart.applyPromoCode('SAVE10');

      cart.clear();

      expect(cart.items, isEmpty);
      expect(cart.promoDiscountPercent, isNull);
      expect(cart.appliedPromoCode, isNull);
      expect(cart.total, 0);
    });
  });
}