import '../models/product.dart';
import '../repositories/promo_code_repository.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});
}

class ShoppingCart {
  final PromoCodeRepository promoCodeRepository;
  final Map<String, CartItem> _items = {};
  int? _promoDiscountPercent;
  String? _appliedPromoCode;

  ShoppingCart(this.promoCodeRepository);

  Map<String, CartItem> get items => Map.unmodifiable(_items);
  int? get promoDiscountPercent => _promoDiscountPercent;
  String? get appliedPromoCode => _appliedPromoCode;
  bool get isEmpty => _items.isEmpty;

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  void addItem(Product product, int quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than 0');
    }
    final existing = _items[product.id];
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
  }

  void removeItem(String productId) {
    _items.remove(productId);
  }

  double get subtotal => _items.values.fold(
        0.0,
        (sum, item) => sum + item.product.discountedPrice * item.quantity,
      );

  double get total {
    final percent = _promoDiscountPercent;
    if (percent == null) return subtotal;
    return subtotal * (100 - percent) / 100;
  }

  Future<bool> applyPromoCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;

    final discount = await promoCodeRepository.getDiscount(trimmed);
    if (discount == null) return false;

    _promoDiscountPercent = discount;
    _appliedPromoCode = trimmed;
    return true;
  }

  void clear() {
    _items.clear();
    _promoDiscountPercent = null;
    _appliedPromoCode = null;
  }
}