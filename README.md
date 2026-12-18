# Практична робота 12 (Частина 1): Unit тести у Flutter

## Варіант: 1 - Інтернет-магазин

## Опис

Проєкт містить unit-тести для моделей та бізнес-логіки інтернет-магазину.
Тести написані з використанням `flutter_test` та `mocktail`, дотримано структури AAA
(Arrange / Act / Assert) та групування через `group()`.

## Структура проєкту

```text
lib/
├── main.dart
├── models/
│   └── product.dart
├── repositories/
│   └── promo_code_repository.dart
├── services/
│   └── shopping_cart.dart
└── utils/
    └── order_validator.dart

test/
└── unit/
    ├── models/
    │   └── product_test.dart
    ├── services/
    │   └── shopping_cart_test.dart
    └── utils/
        └── order_validator_test.dart
```

## Що тестується
Модель Product (product_test.dart)
fromJson / toJson (включно з полем discountedPrice)
fromJson з відсутніми полями (значення за замовчуванням)
copyWith (зміна лише вказаного поля)
equality / hashCode за значенням
discountedPrice: без знижки, зі знижкою, 100% знижка
Сервіс ShoppingCart (shopping_cart_test.dart, мок PromoCodeRepository)
addItem: додавання нового товару, збільшення кількості існуючого, помилки при quantity <= 0
removeItem: видалення існуючого, ігнорування неіснуючого
itemCount: сума кількостей, порожній кошик
subtotal: порожній кошик, без знижки, зі знижкою, змішаний
applyPromoCode: 10%, 20%, 30%, неіснуючий код, порожній код, перевірка через verify, що repository.getDiscount викликано з обрізаним кодом
total: без промокоду, з 10% промокодом, з промокодом + товарною знижкою, порожній кошик
clear: очищення товарів і промокоду
Валідатор OrderValidator (order_validator_test.dart)
validateStreet: валідна, порожня, коротка, null
validateCity: валідна, порожня, коротка
validateZipCode: 5 цифр, 4 цифри, 6 цифр, літери, порожня
validateAddress: всі валідні -> null, помилка вулиці, помилка індексу
validateCardNumber: 16 цифр, з пробілами, короткий, з літерами, порожній
validateExpiry: майбутній, невірний формат, місяць 13, прострочений, порожній
validateCreditCard: обидва валідні, помилка номера, помилка терміну
validateMinOrder: нижче 50, рівно 50, вище 50, 0

## Запуск тестів

```bash
flutter pub get
flutter test
```
## Декларація використання ШІ
Під час виконання роботи використано інструмент DeepSeek.
Мета: сформувати структуру unit-тестів для варіанту 1 (Інтернет-магазин),
шаблони тестів з AAA-структурою, мокання PromoCodeRepository через mocktail.
Промпт: «Напиши unit-тести для варіанту 1 практичної роботи 12 (Частина 1):
модель Product (discountedPrice), з моканням PromoCodeRepository, OrderValidator (адреса, картка,
мінімальна сума) - мінімум 15 тестів, AAA, group()».
Згенерований код перевірено, запущено локально через flutter test,
виправлено очікувані значення та граничні випадки, написано main.dart і переписано декілька випадків.
Також ШІ використовувався для оформлення цього README.
