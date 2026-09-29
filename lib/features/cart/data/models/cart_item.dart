class CartModifier {
  final String id;
  final String name;
  final double price;

  const CartModifier({
    required this.id,
    required this.name,
    required this.price,
  });
}

class CartItem {
  final String id;
  final String name;
  final String description;
  final double basePrice;
  final String imageUrl;
  final int quantity;
  final List<CartModifier> selectedModifiers;
  final String? specialInstructions;

  const CartItem({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imageUrl,
    this.quantity = 1,
    this.selectedModifiers = const [],
    this.specialInstructions,
  });

  double get unitPrice =>
      basePrice + selectedModifiers.fold(0.0, (sum, m) => sum + m.price);

  double get totalPrice => unitPrice * quantity;

  CartItem copyWith({
    String? id,
    String? name,
    String? description,
    double? basePrice,
    String? imageUrl,
    int? quantity,
    List<CartModifier>? selectedModifiers,
    String? specialInstructions,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
      selectedModifiers: selectedModifiers ?? this.selectedModifiers,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}
