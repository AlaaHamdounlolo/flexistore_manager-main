import 'package:flutter/foundation.dart';
import 'models.dart';

/// Lightweight cart state manager using [ValueNotifier].
///
/// Singleton – access via [CartState.instance].
/// Widgets listen reactively through [ValueListenableBuilder].
class CartState {
  CartState._();
  static final CartState instance = CartState._();

  // ── Observable cart items ──────────────────────────────────────────────────
  final ValueNotifier<List<CartItem>> itemsNotifier =
      ValueNotifier<List<CartItem>>([]);

  /// Convenience getter for the current snapshot.
  List<CartItem> get _items => itemsNotifier.value;

  // ═════════════════════════════════════════════════════════════════════════════
  // Mutations
  // ═════════════════════════════════════════════════════════════════════════════

  /// Add [item] to the cart.
  /// If an item with the same [id] already exists, its quantity is incremented.
  void addToCart(CartItem item) {
    final list = List<CartItem>.from(_items);
    final index = list.indexWhere((e) => e.id == item.id);

    if (index != -1) {
      // Already in cart – bump quantity
      list[index] = list[index].copyWith(
        quantity: list[index].quantity + item.quantity,
      );
    } else {
      list.add(item);
    }

    // Reassign to trigger ValueNotifier listeners
    itemsNotifier.value = list;
  }

  /// Adjust the quantity of the item identified by [id] by [delta]
  /// (typically +1 or −1). Removes the item when quantity reaches 0 or below.
  void updateQuantity(String id, int delta) {
    final list = List<CartItem>.from(_items);
    final index = list.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final newQty = list[index].quantity + delta;
    if (newQty <= 0) {
      list.removeAt(index);
    } else {
      list[index] = list[index].copyWith(quantity: newQty);
    }

    itemsNotifier.value = list;
  }

  /// Completely remove the item identified by [id].
  void removeFromCart(String id) {
    final list = List<CartItem>.from(_items);
    list.removeWhere((e) => e.id == id);
    itemsNotifier.value = list;
  }

  /// Empty the entire cart.
  void clearCart() {
    itemsNotifier.value = [];
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // Derived values
  // ═════════════════════════════════════════════════════════════════════════════

  /// Sum of all line totals.
  double get cartTotal =>
      _items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  /// Total number of individual items (sum of quantities).
  int get itemCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);
}
