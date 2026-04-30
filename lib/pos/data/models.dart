/// Data model for a single cart item in the POS system.
class CartItem {
  final String id;
  final String name;
  final double price;
final int quantity;
  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  /// Line total for this item.
  double get lineTotal => price * quantity;

  /// Creates a copy with optionally overridden fields.
  CartItem copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is CartItem && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CartItem(id: $id, name: $name, price: $price, qty: $quantity)';
}
