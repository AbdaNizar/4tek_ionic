// lib/cart/cart_manager.dart
import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../services/cart_service.dart';
import '../auth/auth_manager.dart';

class CartManager extends ChangeNotifier {
  final _service = const CartService();

  List<CartItem> _items = [];
  bool _loading = false;
  bool _loadedOnce = false;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _loading;
  int get totalCount =>
      _items.fold<int>(0, (sum, it) => sum + (it.qty));

  double get subtotal =>
      _items.fold<double>(0, (sum, it) => sum + it.subtotal);

  /// Chargement du panier depuis le backend
  Future<void> loadIfNeeded() async {
    if (_loadedOnce) return;
    if (!authManager.isLoggedIn) return;

    _loading = true;
    notifyListeners();
    try {
      _items = await _service.getMyCart();
      _loadedOnce = true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur load cart: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _sync() async {
    if (!authManager.isLoggedIn) return; // backend protège
    try {
      _items = await _service.replaceCart(_items);
    } catch (e) {
      if (kDebugMode) {
        print('Erreur sync cart: $e');
      }
    } finally {
      notifyListeners();
    }
  }

  /// Ajouter un produit (ou incrémenter s'il existe déjà)
  Future<void> addItem({
    required String productId,
    required String name,
    required double price,
    String? imageUrl,
    String? subCategoryId,
    int qty = 1,
  }) async {
    await loadIfNeeded();

    final index = _items.indexWhere((it) => it.productId == productId);
    if (index == -1) {
      _items.add(CartItem(
        productId: productId,
        qty: qty,
        name: name,
        price: price,
        imageUrl: imageUrl,
        subCategoryId: subCategoryId,
      ));
    } else {
      final current = _items[index];
      _items[index] = current.copyWith(qty: current.qty + qty);
    }

    notifyListeners();
    await _sync();
  }

  Future<void> updateQty(String productId, int qty) async {
    final index = _items.indexWhere((it) => it.productId == productId);
    if (index == -1) return;

    if (qty <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(qty: qty);
    }

    notifyListeners();
    await _sync();
  }

  Future<void> removeItem(String productId) async {
    _items.removeWhere((it) => it.productId == productId);
    notifyListeners();
    await _sync();
  }

  Future<void> clear() async {
    _items = [];
    notifyListeners();
    await _sync();
  }
}

// ✅ instance globale
final cartManager = CartManager();
