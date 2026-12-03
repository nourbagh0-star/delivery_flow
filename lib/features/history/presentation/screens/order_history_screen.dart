import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/status_badge.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/order_tracking_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/refund/presentation/screens/refund_portal_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  int _selectedFilter = 0; // 0: All, 1: Active, 2: Completed

  void _reorderItem(String restaurant) {
    final cart = CartController();
    cart.addItem(
      CartItem(
        id: 'reorder_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Truffle & Bacon Wagyu Burger',
        description: 'Double smashed wagyu patties, smoked gouda',
        basePrice: 16.50,
        imageUrl: '',
        quantity: 1,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added items from $restaurant to your basket!'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View Basket',
          textColor: AppColors.primary,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: Column(
        children: [
          // Filter Tabs
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space20,
              vertical: 8,
            ),
            child: Row(
              children: [
                _buildFilterChip('All Orders', 0),
                const SizedBox(width: 8),
                _buildFilterChip('Active (1)', 1),
                const SizedBox(width: 8),
                _buildFilterChip('Completed', 2),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Orders List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDimensions.space20),
              children: [
                if (_selectedFilter == 0 || _selectedFilter == 1) ...[
                  _buildHistoryCard(
                    id: '#DF-8924',
                    restaurant: 'Artisan Burger Co.',
                    date: 'Today, 7:22 PM',
                    items: '2x Truffle Burger, 1x Fries, 1x Shake',
                    price: '\$48.50',
                    status: StatusBadge.active(label: 'In Delivery • 14m ETA'),
                    isActive: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrderTrackingScreen(),
                        ),
                      );
                    },
                    onReorder: () => _reorderItem('Artisan Burger Co.'),
                  ),
                  const SizedBox(height: 14),
                ],
                if (_selectedFilter == 0 || _selectedFilter == 2) ...[
                  _buildHistoryCard(
                    id: '#DF-7812',
                    restaurant: 'Green Bowl Salad Co.',
                    date: 'Sep 25, 1:15 PM',
                    items: '1x Caesar Avocado Bowl, 1x Green Smoothie',
                    price: '\$22.80',
                    status: StatusBadge.success(label: 'Delivered'),
                    isActive: false,
                    onReorder: () => _reorderItem('Green Bowl Salad Co.'),
                  ),
                  const SizedBox(height: 14),
                  _buildHistoryCard(
                    id: '#DF-6651',
                    restaurant: 'Pizzeria Napoli',
                    date: 'Sep 21, 8:40 PM',
                    items: '1x Margherita DOC, 1x Garlic Focaccia',
                    price: '\$31.20',
                    status: StatusBadge.success(label: 'Delivered'),
                    isActive: false,
                    onReorder: () => _reorderItem('Pizzeria Napoli'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedFilter == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primaryLight,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
      ),
      onSelected: (_) => setState(() => _selectedFilter = index),
    );
  }

  Widget _buildHistoryCard({
    required String id,
    required String restaurant,
    required String date,
    required String items,
    required String price,
    required Widget status,
    required bool isActive,
    VoidCallback? onTap,
    required VoidCallback onReorder,
  }) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(restaurant, style: AppTypography.titleMedium),
              status,
            ],
          ),
          const SizedBox(height: 4),
          Text('$date • $id', style: AppTypography.bodySmall),
          const SizedBox(height: 10),
          Text(
            items,
            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: $price',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'View Receipt',
                    icon: const Icon(
                      Icons.receipt_long_outlined,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderReceiptScreen(orderId: id),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Report Issue',
                    icon: const Icon(
                      Icons.help_outline_rounded,
                      size: 20,
                      color: AppColors.statusError,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RefundPortalScreen(orderId: id),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                  if (isActive) ...[
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(96, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: onTap,
                      child: const Text(
                        'Track Live',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ] else ...[
                    TextButton.icon(
                      icon: const Icon(
                        Icons.replay_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: const Text(
                        'Reorder',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      onPressed: onReorder,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
