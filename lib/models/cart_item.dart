// lib/models/cart_item.dart
class CartItem {
  final String productId;
  final int qty;
  final String name;
  final double price;
  final String? imageUrl;
  final String? subCategoryId;

  CartItem({
    required this.productId,
    required this.qty,
    required this.name,
    required this.price,
    this.imageUrl,
    this.subCategoryId,
  });

  double get subtotal => qty * price;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['product']?.toString() ?? '',
      qty: (json['qty'] ?? 1) as int,
      name: (json['name'] as String?) ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      subCategoryId: json['subCategory']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': productId,
      'qty': qty,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'subCategory': subCategoryId,
    };
  }

  CartItem copyWith({
    int? qty,
  }) {
    return CartItem(
      productId: productId,
      qty: qty ?? this.qty,
      name: name,
      price: price,
      imageUrl: imageUrl,
      subCategoryId: subCategoryId,
    );
  }
}
