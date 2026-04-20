import 'package:flutter/material.dart';
import '../models/products.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};
  double _discountPercentage = 0.0;

  // ── GETTERS ──

  // Exposes the map if needed elsewhere
  Map<int, CartItem> get items => _items;

  // NEW: Exposes the items as a List (Required by the new CartScreen ListView)
  List<CartItem> get cartItems => _items.values.toList();

  // Used by the Dynamic Island to show the red badge
  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);

  // Exposes the discount won from the Tic-Tac-Toe game
  double get discountPercentage => _discountPercentage;

  // NEW: Raw Subtotal (The CartScreen uses this to do its own math and show the discount visually)
  double get totalPrice => _items.values.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));

  // Final total after the discount is applied
  double get totalAmount {
    return totalPrice * (1 - (_discountPercentage / 100));
  }

  int getQuantity(int productId) {
    return _items.containsKey(productId) ? _items[productId]!.quantity : 0;
  }

  // ── MODIFIERS ──

  // Used when adding a completely new product from the Product Card
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners(); // This triggers the Dynamic Island Glow!
  }

  // NEW: Used by the '+' button inside the CartScreen
  void increaseQuantity(int productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity += 1;
      notifyListeners();
    }
  }

  // NEW: Used by the '-' and 'trash' button inside the CartScreen
  void decreaseQuantity(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  // --- Backwards Compatibility for ProductCard ---
  void removeSingleItem(int productId) {
    decreaseQuantity(productId);
  }

  // Used by the Tic-Tac-Toe Game to permanently apply the discount
  void setDiscount(double percent) {
    // Only apply if it's a higher discount (prevents resetting to 0)
    if (percent > _discountPercentage) {
      _discountPercentage = percent;
      notifyListeners();
    }
  }
}