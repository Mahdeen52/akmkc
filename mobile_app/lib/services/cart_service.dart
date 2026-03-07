import 'package:flutter/foundation.dart';

/// Singleton service that manages the shopping cart state globally.
class CartService {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final Map<int, int> _items = {}; // Product ID -> Quantity
  final ValueNotifier<int> itemCountNotifier = ValueNotifier<int>(0);

  Map<int, int> get items => Map.unmodifiable(_items);

  int get itemCount => _items.values.fold(0, (sum, qty) => sum + qty);

  void addToCart(int productId) {
    _items[productId] = (_items[productId] ?? 0) + 1;
    _updateCount();
  }

  void removeFromCart(int productId) {
    if ((_items[productId] ?? 0) > 1) {
      _items[productId] = _items[productId]! - 1;
    } else {
      _items.remove(productId);
    }
    _updateCount();
  }

  void clearCart() {
    _items.clear();
    _updateCount();
  }

  void _updateCount() {
    itemCountNotifier.value = itemCount;
  }
}
