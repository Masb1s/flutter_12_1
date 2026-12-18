import 'package:flutter_test/flutter_test.dart';
import 'package:shop_unit_tests/utils/order_validator.dart';

void main() {
  group('OrderValidator.validateStreet', () {
    test('валідна вулиця повертає null', () {
      expect(OrderValidator.validateStreet('Хрещатик'), isNull);
    });

    test('порожня вулиця повертає помилку', () {
      expect(OrderValidator.validateStreet('   '), isNotNull);
    });

    test('занадто коротка вулиця повертає помилку', () {
      expect(OrderValidator.validateStreet('АБ'), isNotNull);
    });

    test('null вулиця повертає помилку', () {
      expect(OrderValidator.validateStreet(null), isNotNull);
    });
  });

  group('OrderValidator.validateCity', () {
    test('валідне місто повертає null', () {
      expect(OrderValidator.validateCity('Київ'), isNull);
    });

    test('порожнє місто повертає помилку', () {
      expect(OrderValidator.validateCity(''), isNotNull);
    });

    test('занадто коротке місто повертає помилку', () {
      expect(OrderValidator.validateCity('К'), isNotNull);
    });
  });

  group('OrderValidator.validateZipCode', () {
    test('валідний 5-значний індекс повертає null', () {
      expect(OrderValidator.validateZipCode('01001'), isNull);
    });

    test('індекс з 4 цифр повертає помилку', () {
      expect(OrderValidator.validateZipCode('0100'), isNotNull);
    });

    test('індекс з 6 цифр повертає помилку', () {
      expect(OrderValidator.validateZipCode('010011'), isNotNull);
    });

    test('індекс з літерами повертає помилку', () {
      expect(OrderValidator.validateZipCode('01A01'), isNotNull);
    });

    test('порожній індекс повертає помилку', () {
      expect(OrderValidator.validateZipCode(''), isNotNull);
    });
  });

  group('OrderValidator.validateAddress', () {
    test('усі поля валідні повертає null', () {
      final result = OrderValidator.validateAddress(
        street: 'Хрещатик',
        city: 'Київ',
        zipCode: '01001',
      );

      expect(result, isNull);
    });

    test('невалідна вулиця повертає помилку вулиці', () {
      final result = OrderValidator.validateAddress(
        street: 'А',
        city: 'Київ',
        zipCode: '01001',
      );

      expect(result, contains('Вулиця'));
    });

    test('невалідний індекс повертає помилку індексу', () {
      final result = OrderValidator.validateAddress(
        street: 'Хрещатик',
        city: 'Київ',
        zipCode: '01',
      );

      expect(result, contains('Індекс'));
    });
  });

  group('OrderValidator.validateCardNumber', () {
    test('16-значний номер повертає null', () {
      expect(
        OrderValidator.validateCardNumber('1234567812345678'),
        isNull,
      );
    });

    test('номер з пробілами повертає null', () {
      expect(
        OrderValidator.validateCardNumber('1234 5678 1234 5678'),
        isNull,
      );
    });

    test('занадто короткий номер повертає помилку', () {
      expect(OrderValidator.validateCardNumber('1234'), isNotNull);
    });

    test('номер з літерами повертає помилку', () {
      expect(
        OrderValidator.validateCardNumber('123456781234abcd'),
        isNotNull,
      );
    });

    test('порожній номер повертає помилку', () {
      expect(OrderValidator.validateCardNumber(''), isNotNull);
    });
  });

  group('OrderValidator.validateExpiry', () {
    test('майбутня дата повертає null', () {
      expect(OrderValidator.validateExpiry('12/35'), isNull);
    });

    test('невалідний формат повертає помилку', () {
      expect(OrderValidator.validateExpiry('12-35'), isNotNull);
    });

    test('невалідний місяць повертає помилку', () {
      expect(OrderValidator.validateExpiry('13/35'), isNotNull);
    });

    test('прострочена дата повертає помилку', () {
      expect(OrderValidator.validateExpiry('01/20'), isNotNull);
    });

    test('порожній термін дії повертає помилку', () {
      expect(OrderValidator.validateExpiry(''), isNotNull);
    });
  });

  group('OrderValidator.validateCreditCard', () {
    test('валідні номер і термін повертають null', () {
      final result = OrderValidator.validateCreditCard(
        number: '1234567812345678',
        expiry: '12/35',
      );

      expect(result, isNull);
    });

    test('невалідний номер повертає помилку номера', () {
      final result = OrderValidator.validateCreditCard(
        number: '1234',
        expiry: '12/35',
      );

      expect(result, contains('16 цифр'));
    });

    test('невалідний термін повертає помилку терміну', () {
      final result = OrderValidator.validateCreditCard(
        number: '1234567812345678',
        expiry: '01/20',
      );

      expect(result, contains('Термін'));
    });
  });

  group('OrderValidator.validateMinOrder', () {
    test('сума нижче порогу повертає помилку', () {
      expect(OrderValidator.validateMinOrder(30), isNotNull);
    });

    test('сума на порозі повертає null', () {
      expect(OrderValidator.validateMinOrder(50), isNull);
    });

    test('сума вище порогу повертає null', () {
      expect(OrderValidator.validateMinOrder(150), isNull);
    });

    test('сума 0 повертає помилку', () {
      expect(OrderValidator.validateMinOrder(0), isNotNull);
    });
  });
}