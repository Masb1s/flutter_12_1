import 'package:flutter/material.dart';
import 'models/product.dart';
import 'repositories/promo_code_repository.dart';
import 'services/shopping_cart.dart';
import 'utils/order_validator.dart';

class DemoPromoRepository implements PromoCodeRepository {
  @override
  Future<int?> getDiscount(String code) async {
    switch (code) {
      case 'SAVE10':
        return 10;
      case 'SAVE20':
        return 20;
      case 'SAVE30':
        return 30;
      default:
        return null;
    }
  }
}

void main() {
  runApp(const ShopApp());
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Інтернет-магазин',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const CartPage(),
    );
  }
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ShoppingCart cart = ShoppingCart(DemoPromoRepository());
  final TextEditingController promoController = TextEditingController();

  static const List<Product> products = [
    Product(id: 'p1', name: 'Футболка', price: 500),
    Product(id: 'p2', name: 'Джинси', price: 1000, discountPercent: 20),
    Product(id: 'p3', name: 'Шкарпетки', price: 100),
    Product(id: 'p4', name: 'Куртка', price: 2000, discountPercent: 10),
  ];

  @override
  void dispose() {
    promoController.dispose();
    super.dispose();
  }

  void refresh() => setState(() {});

  Future<void> applyPromo() async {
    final ok = await cart.applyPromoCode(promoController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Промокод застосовано' : 'Невірний промокод'),
      ),
    );
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final minOrderError = OrderValidator.validateMinOrder(cart.total);

    return Scaffold(
      appBar: AppBar(title: const Text('Інтернет-магазин')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text(
                    '${p.discountedPrice.toStringAsFixed(0)} грн'
                    '${p.discountPercent > 0 ? ' (-${p.discountPercent}%)' : ''}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: () {
                      cart.addItem(p, 1);
                      refresh();
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Товарів у кошику: ${cart.itemCount}'),
                Text('Підсумок: ${cart.subtotal.toStringAsFixed(0)} грн'),
                Text(
                  'До сплати: ${cart.total.toStringAsFixed(0)} грн',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (cart.promoDiscountPercent != null)
                  Text('Промокод: -${cart.promoDiscountPercent}%'),
                if (minOrderError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    minOrderError,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: promoController,
                        decoration: const InputDecoration(
                          hintText: 'Промокод (SAVE10 / SAVE20 / SAVE30)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: applyPromo,
                      child: const Text('Застосувати'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () {
                    cart.clear();
                    promoController.clear();
                    refresh();
                  },
                  child: const Text('Очистити кошик'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}