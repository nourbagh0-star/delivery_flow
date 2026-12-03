import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/widgets/tip_selector.dart';
import 'package:delivery_flow/features/cart/presentation/widgets/promo_code_input.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/group_order/presentation/controllers/group_order_controller.dart';
import 'package:delivery_flow/features/group_order/presentation/screens/group_order_screen.dart';
import 'package:delivery_flow/features/dietary/presentation/widgets/allergen_safety_banner.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartController _cart = CartController();
  final GroupOrderController _group = GroupOrderController.instance;

  @override
  void initState() {
    super.initState();
    _cart.addListener(_onCartChanged);
    _group.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    _cart.removeListener(_onCartChanged);
    _group.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = _cart.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Basket'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                _cart.clearCart();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Cart cleared')));
              },
              child: const Text(
                'Clear',
                style: TextStyle(
                  color: AppColors.statusError,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? _buildEmptyState()
          : ListView(
              padding: const EdgeInsets.all(AppDimensions.space20),
              children: [
                // Restaurant Header Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: AppDimensions.roundedMedium,
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.storefront_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Artisan Burger Co.',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              'Delivering to Apt 4B, 102 Sunset Blvd',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Group Order Banner
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _group.isGroupOrderActive
                              ? const Color(0xFFE8F5E9)
                              : AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.groups_rounded,
                          color: _group.isGroupOrderActive
                              ? AppColors.statusSuccess
                              : AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _group.isGroupOrderActive
                                  ? 'Group Order: ${_group.session!.groupCode}'
                                  : 'Ordering with friends?',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              _group.isGroupOrderActive
                                  ? '${_group.session!.members.length} members • ${_group.session!.totalItemsCount} items'
                                  : 'Start a group cart to split the bill',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GroupOrderScreen(
                                restaurantName: 'Artisan Burger Co.',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          _group.isGroupOrderActive ? 'Manage' : 'Start Group',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Allergen & Dietary Safety Guardrails Banner
                const AllergenSafetyBanner(),
                const SizedBox(height: 16),

                // Cart Items List
                ...List.generate(items.length, (index) {
                  final item = items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: AppTypography.titleSmall,
                                    ),
                                    if (item.selectedModifiers.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        children: item.selectedModifiers.map((
                                          m,
                                        ) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3F4F6),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              '+ ${m.name} (\$${m.price.toStringAsFixed(2)})',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                    if (item.specialInstructions != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Note: ${item.specialInstructions}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                '\$${item.totalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Quantity Controls
                              Container(
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_rounded,
                                        size: 16,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      onPressed: () => _cart.updateQuantity(
                                        index,
                                        item.quantity - 1,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: 16,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      onPressed: () => _cart.updateQuantity(
                                        index,
                                        item.quantity + 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: AppColors.textMuted,
                                ),
                                onPressed: () => _cart.removeItem(index),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 12),

                // Tip Selector
                AppCard(
                  child: TipSelector(
                    currentTip: _cart.tip,
                    onTipSelected: (tip) => _cart.setTip(tip),
                  ),
                ),

                const SizedBox(height: 16),

                // Promo Code Section
                PromoCodeInput(
                  appliedPromo: _cart.appliedPromo,
                  onApply: (code) {
                    final success = _cart.applyPromo(code);
                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Invalid code. Try "SAVE5" or "DELIVERYFREE"',
                          ),
                          backgroundColor: AppColors.statusError,
                        ),
                      );
                    }
                  },
                  onRemove: () => _cart.removePromo(),
                ),

                const SizedBox(height: 16),

                // Price Summary Card
                AppCard(
                  child: Column(
                    children: [
                      _buildCostRow(
                        'Subtotal',
                        '\$${_cart.subtotal.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 6),
                      _buildCostRow(
                        'Delivery Fee',
                        '\$${_cart.deliveryFee.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 6),
                      _buildCostRow(
                        'Estimated Taxes & Fees',
                        '\$${_cart.serviceFee.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 6),
                      _buildCostRow(
                        'Courier Tip',
                        '\$${_cart.tip.toStringAsFixed(2)}',
                      ),
                      if (_cart.promoDiscount > 0) ...[
                        const SizedBox(height: 6),
                        _buildCostRow(
                          'Promo Discount',
                          '-\$${_cart.promoDiscount.toStringAsFixed(2)}',
                          isDiscount: true,
                        ),
                      ],
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '\$${_cart.grandTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(AppDimensions.space20),
              decoration: const BoxDecoration(
                color: AppColors.surfaceLight,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
                boxShadow: AppDimensions.cardShadow,
              ),
              child: SafeArea(
                child: AppButton(
                  label:
                      'Proceed to Checkout • \$${_cart.grandTotal.toStringAsFixed(2)}',
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                    );
                  },
                ),
              ),
            ),
    );
  }

  Widget _buildCostRow(String label, String value, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDiscount ? AppColors.statusSuccess : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.space32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Your Basket is Empty', style: AppTypography.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Add delicious food and drinks from the Explore tab to start your order!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Explore Restaurants',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
