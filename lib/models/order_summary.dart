// lib/models/order_summary.dart

class OrderItemSummary {
  final String productId;
  final String name;
  final double price;
  final int qty;
  final String? imageUrl;

  double get subtotal => price * qty;

  OrderItemSummary({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
    this.imageUrl,
  });

  factory OrderItemSummary.fromJson(Map<String, dynamic> json) {
    // id produit
    final dynamic idDyn =
        json['productId'] ?? json['product_id'] ?? json['product']?['id'];
    final productId = idDyn?.toString() ?? '';

    // nom produit
    String name = 'Produit';
    final dynamic nameDyn = json['name'] ?? json['product']?['name'];
    if (nameDyn is String && nameDyn.trim().isNotEmpty) {
      name = nameDyn.trim();
    }

    // prix unitaire
    double price = 0;
    final dynamic priceDyn = json['price'] ?? json['unitPrice'] ?? json['unit_price'];
    if (priceDyn is num) price = priceDyn.toDouble();

    // quantité
    int qty = 1;
    final dynamic qtyDyn = json['qty'] ?? json['quantity'];
    if (qtyDyn is num) qty = qtyDyn.toInt();

    // image
    String? imageUrl;
    final dynamic imgDyn =
        json['imageUrl'] ?? json['image_url'] ?? json['product']?['imageUrl'];
    if (imgDyn is String && imgDyn.trim().isNotEmpty) {
      imageUrl = imgDyn.trim();
    }

    return OrderItemSummary(
      productId: productId,
      name: name,
      price: price,
      qty: qty,
      imageUrl: imageUrl,
    );
  }
}

class OrderSummary {
  final String id;
  final String status;
  final double total;       // total commande (valeur backend)
  final double shippingFee; // frais de livraison
  final int itemsCount;
  final int? number;
  final DateTime? createdAt;
  final String? note;
  final List<OrderItemSummary> items;

  OrderSummary({
    required this.id,
    required this.status,
    required this.total,
    required this.shippingFee,
    required this.itemsCount,
    required this.createdAt,
    required this.number,
    required this.items,
    this.note,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    // id
    final dynamic idDyn = json['id'] ?? json['_id'];
    final id = idDyn?.toString() ?? '';

    // statut
    final status = (json['status'] ?? 'pending').toString();

    // total commande
    double total = 0;
    final dynamic totalDyn = json['total'] ?? json['amount'];
    if (totalDyn is num) total = totalDyn.toDouble();

    // shipping fee
    double shippingFee = 0;
    final dynamic shipDyn = json['shippingFee'] ??
        json['shipping_fee'] ??
        json['deliveryFee'] ??
        json['delivery_fee'];
    if (shipDyn is num) shippingFee = shipDyn.toDouble();

    // number order
    int number = 0;
    final int numero = json['number'] ?? json['num'] ;
    number = numero;

    // items
    List<OrderItemSummary> items = [];
    final dynamic itemsDyn = json['items'] ?? json['lines'];
    if (itemsDyn is List) {
      items = itemsDyn
          .whereType<Map<String, dynamic>>()
          .map((m) => OrderItemSummary.fromJson(m))
          .toList();
    }

    // nb d’articles
    int itemsCount = items.isNotEmpty
        ? items.length
        : (json['itemsCount'] is num
        ? (json['itemsCount'] as num).toInt()
        : 0);

    // date
    DateTime? createdAt;
    final dynamic createdDyn = json['createdAt'] ?? json['created_at'];
    if (createdDyn is String && createdDyn.isNotEmpty) {
      try {
        createdAt = DateTime.parse(createdDyn).toLocal();
      } catch (_) {}
    }

    final String? note =
    json['note'] != null ? json['note'].toString() : null;



    return OrderSummary(
      id: id,
      status: status,
      total: total,
      shippingFee: shippingFee,
      itemsCount: itemsCount,
      createdAt: createdAt,
      number: number,
      note: note,
      items: items,
    );
  }
}
