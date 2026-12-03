import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';

class ItemCustomizationSheet extends StatefulWidget {
  final String id;
  final String name;
  final String description;
  final double basePrice;

  const ItemCustomizationSheet({
    super.key,
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
  });

  static Future<void> show(
    BuildContext context, {
    required String id,
    required String name,
    required String description,
    required double basePrice,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ItemCustomizationSheet(
        id: id,
        name: name,
        description: description,
        basePrice: basePrice,
      ),
    );
  }

  @override
  State<ItemCustomizationSheet> createState() => _ItemCustomizationSheetState();
}

class _ItemCustomizationSheetState extends State<ItemCustomizationSheet> {
  int _quantity = 1;
  final List<CartModifier> _availableModifiers = const [
    CartModifier(id: 'mod_cheese', name: 'Extra Smoked Gouda', price: 2.00),
    CartModifier(id: 'mod_bacon', name: 'Crispy Double Bacon', price: 2.50),
    CartModifier(
      id: 'mod_truffle',
      name: 'Black Truffle Aioli Dip',
      price: 1.75,
    ),
    CartModifier(id: 'mod_jalapeno', name: 'Pickled Jalapeños', price: 1.00),
  ];

  final Set<String> _selectedModifierIds = {};
  final TextEditingController _instructionsController = TextEditingController();

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  double get _totalPrice {
    double modsTotal = 0.0;
    for (final mod in _availableModifiers) {
      if (_selectedModifierIds.contains(mod.id)) {
        modsTotal += mod.price;
      }
    }
    return (widget.basePrice + modsTotal) * _quantity;
  }

  void _onAddToCart() {
    final selectedMods = _availableModifiers
        .where((m) => _selectedModifierIds.contains(m.id))
        .toList();

    final newItem = CartItem(
      id: widget.id,
      name: widget.name,
      description: widget.description,
      basePrice: widget.basePrice,
      imageUrl: '',
      quantity: _quantity,
      selectedModifiers: selectedMods,
      specialInstructions: _instructionsController.text.trim().isEmpty
          ? null
          : _instructionsController.text.trim(),
    );

    CartController().addItem(newItem);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${widget.name}" to cart!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.space20,
              ),
              children: [
                // Dish Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.name, style: AppTypography.titleLarge),
                          const SizedBox(height: 6),
                          Text(
                            widget.description,
                            style: AppTypography.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\$${widget.basePrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const Divider(height: 32),

                // Modifiers & Add-ons Section
                const Text(
                  'Customize Your Item',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select extra toppings or upgrades',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 12),

                ..._availableModifiers.map((mod) {
                  final isSelected = _selectedModifierIds.contains(mod.id);
                  return InkWell(
                    borderRadius: AppDimensions.roundedMedium,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedModifierIds.remove(mod.id);
                        } else {
                          _selectedModifierIds.add(mod.id);
                        }
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 4.0,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: isSelected,
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  _selectedModifierIds.add(mod.id);
                                } else {
                                  _selectedModifierIds.remove(mod.id);
                                }
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              mod.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '+\$${mod.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const Divider(height: 32),

                // Special Instructions
                const Text(
                  'Special Instructions',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _instructionsController,
                  decoration: InputDecoration(
                    hintText: 'e.g. No onions, sauce on the side...',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),

          // Bottom sticky action bar with quantity & add to cart
          Container(
            padding: const EdgeInsets.all(AppDimensions.space16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              border: const Border(
                top: BorderSide(color: AppColors.borderLight),
              ),
              boxShadow: AppDimensions.cardShadow,
            ),
            child: Row(
              children: [
                // Quantity Counter
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: AppDimensions.roundedMedium,
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_rounded, size: 18),
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                      ),
                      Text(
                        '$_quantity',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_rounded, size: 18),
                        onPressed: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),

                // Add to order CTA
                Expanded(
                  child: AppButton(
                    label: 'Add to Order • \$${_totalPrice.toStringAsFixed(2)}',
                    onPressed: _onAddToCart,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
