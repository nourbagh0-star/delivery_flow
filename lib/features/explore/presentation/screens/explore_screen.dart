import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_card.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore & Order'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: AppDimensions.roundedMedium,
              border: Border.all(color: AppColors.borderLight),
              boxShadow: AppDimensions.cardShadow,
            ),
            child: const Row(
              children: [
                Icon(Icons.search_rounded, color: AppColors.textSecondary),
                SizedBox(width: 10),
                Text('Search restaurants, dishes, groceries...', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Categories horizontal scroll
          const Text('Top Categories', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryCard('Burgers', Icons.lunch_dining_rounded),
                _buildCategoryCard('Pizza', Icons.local_pizza_rounded),
                _buildCategoryCard('Sushi', Icons.set_meal_rounded),
                _buildCategoryCard('Healthy', Icons.eco_rounded),
                _buildCategoryCard('Desserts', Icons.icecream_rounded),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Featured Restaurants
          const Text('Featured Near You', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          _buildRestaurantItem(
            name: 'Artisan Burger Co.',
            category: 'Gourmet Burgers • American',
            rating: '4.8 (850+)',
            eta: '20-30 min',
            deliveryFee: 'Free Delivery',
          ),
          const SizedBox(height: 12),
          _buildRestaurantItem(
            name: 'Trattoria Bella Napoli',
            category: 'Woodfired Pizza • Italian',
            rating: '4.9 (1.2k+)',
            eta: '25-35 min',
            deliveryFee: '\$1.99 Delivery',
          ),
          const SizedBox(height: 12),
          _buildRestaurantItem(
            name: 'Tokyo Ramen Bar',
            category: 'Authentic Ramen • Japanese',
            rating: '4.7 (420+)',
            eta: '15-25 min',
            deliveryFee: '\$2.49 Delivery',
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, IconData icon) {
    return Container(
      width: 78,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppDimensions.roundedMedium,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildRestaurantItem({
    required String name,
    required String category,
    required String rating,
    required String eta,
    required String deliveryFee,
  }) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 36),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.titleSmall),
                const SizedBox(height: 2),
                Text(category, style: AppTypography.bodySmall),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(rating, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: AppColors.textMuted)),
                    const SizedBox(width: 8),
                    Text(eta, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: AppColors.textMuted)),
                    const SizedBox(width: 8),
                    Text(deliveryFee, style: const TextStyle(fontSize: 11, color: AppColors.statusSuccess, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
