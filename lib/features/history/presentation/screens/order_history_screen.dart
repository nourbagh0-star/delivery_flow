import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          _buildHistoryItem(
            id: '#DF-8924',
            restaurant: 'Artisan Burger Co.',
            date: 'Today, 7:22 PM',
            items: '2x Truffle Burger, 1x Fries, 1x Shake',
            price: '\$48.50',
            status: StatusBadge.active(label: 'In Delivery'),
          ),
          const SizedBox(height: 14),
          _buildHistoryItem(
            id: '#DF-7812',
            restaurant: 'Green Bowl Salad Co.',
            date: 'Sep 25, 1:15 PM',
            items: '1x Caesar Avocado Bowl, 1x Green Smoothie',
            price: '\$22.80',
            status: StatusBadge.success(label: 'Delivered'),
          ),
          const SizedBox(height: 14),
          _buildHistoryItem(
            id: '#DF-6651',
            restaurant: 'Pizzeria Napoli',
            date: 'Sep 21, 8:40 PM',
            items: '1x Margherita DOC, 1x Garlic Focaccia',
            price: '\$31.20',
            status: StatusBadge.success(label: 'Delivered'),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem({
    required String id,
    required String restaurant,
    required String date,
    required String items,
    required String price,
    required Widget status,
  }) {
    return AppCard(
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
          Text(items, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total: $price', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              TextButton(
                onPressed: () {},
                child: const Text('Reorder', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
