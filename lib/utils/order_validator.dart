class OrderValidator {
  static const double minOrderAmount = 50.0;

  static String? validateStreet(String? street) {
    if (street == null || street.trim().isEmpty) return 'Вкажіть вулицю';
    if (street.trim().length < 3) return 'Вулиця занадто коротка';
    return null;
  }

  static String? validateCity(String? city) {
    if (city == null || city.trim().isEmpty) return 'Вкажіть місто';
    if (city.trim().length < 2) return 'Місто занадто коротке';
    return null;
  }

  static String? validateZipCode(String? zip) {
    if (zip == null || zip.trim().isEmpty) return 'Вкажіть індекс';
    if (!RegExp(r'^\d{5}$').hasMatch(zip.trim())) {
      return 'Індекс має містити 5 цифр';
    }
    return null;
  }

  static String? validateAddress({
    String? street,
    String? city,
    String? zipCode,
  }) {
    return validateStreet(street) ??
        validateCity(city) ??
        validateZipCode(zipCode);
  }

  static String? validateCardNumber(String? number) {
    if (number == null || number.trim().isEmpty) {
      return 'Вкажіть номер картки';
    }
    final digits = number.replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^\d{16}$').hasMatch(digits)) {
      return 'Номер картки має містити 16 цифр';
    }
    return null;
  }

  static String? validateExpiry(String? expiry) {
    if (expiry == null || expiry.trim().isEmpty) {
      return 'Вкажіть термін дії';
    }
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(expiry.trim());
    if (match == null) return 'Формат: MM/YY';

    final month = int.parse(match.group(1)!);
    final year = int.parse(match.group(2)!);

    if (month < 1 || month > 12) return 'Некоректний місяць';

    final now = DateTime.now();
    final currentYear = now.year % 100;
    final currentMonth = now.month;

    if (year < currentYear ||
        (year == currentYear && month < currentMonth)) {
      return 'Термін дії минув';
    }
    return null;
  }

  static String? validateCreditCard({
    String? number,
    String? expiry,
  }) {
    return validateCardNumber(number) ?? validateExpiry(expiry);
  }

  static String? validateMinOrder(double total) {
    if (total < minOrderAmount) {
      return 'Мінімальна сума замовлення: ${minOrderAmount.toStringAsFixed(0)} грн';
    }
    return null;
  }
}