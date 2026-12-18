class Product {
  final String id;
  final String name;
  final double price;
  final int discountPercent;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.discountPercent = 0,
  });

  double get discountedPrice => price * (100 - discountPercent) / 100;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'discountPercent': discountPercent,
        'discountedPrice': discountedPrice,
      };

  Product copyWith({
    String? id,
    String? name,
    double? price,
    int? discountPercent,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        discountPercent: discountPercent ?? this.discountPercent,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          discountPercent == other.discountPercent;

  @override
  int get hashCode => Object.hash(id, name, price, discountPercent);
}