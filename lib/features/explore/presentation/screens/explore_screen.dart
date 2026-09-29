import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_card.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import '../widgets/item_customization_sheet.dart';
import 'restaurant_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final CartController _cart = CartController();

  @override
  void initState() {
    super.initState();
    _cart.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    _cart.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() {
    if (mounted) setState(() {});
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore & Order'),
        actions: [
          IconButton(
            onPressed: _openCart,
            icon: Badge(
              isLabelVisible: _cart.itemCount > 0,
              label: Text('${_cart.itemCount}'),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.space20,
              AppDimensions.space12,
              AppDimensions.space20,
              100, // padding for floating cart pill
            ),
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
                    Text('Search burgers, sushi, tacos...', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Categories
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

              // Popular Dishes with Customization
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Trending Dishes', style: AppTypography.titleMedium),
                  Text('View all', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),

              _buildDishItem(
                id: 'dish_burger',
                name: 'Truffle & Bacon Wagyu Burger',
                description: 'Double smashed wagyu patties, smoked gouda, black truffle mayo',
                price: 16.50,
                restaurant: 'Artisan Burger Co.',
              ),
              const SizedBox(height: 12),
              _buildDishItem(
                id: 'dish_pizza',
                name: 'Woodfired Margherita DOC',
                description: 'San Marzano tomatoes, buffalo mozzarella, fresh basil, EVOO',
                price: 14.00,
                restaurant: 'Trattoria Bella Napoli',
              ),
              const SizedBox(height: 12),
              _buildDishItem(
                id: 'dish_fries',
                name: 'Parmesan Herb Truffle Fries',
                description: 'Crispy russet fries tossed in black truffle butter & aged parmesan',
                price: 7.00,
                restaurant: 'Artisan Burger Co.',
              ),
              const SizedBox(height: 28),

              // Featured Restaurants
              const Text('Featured Restaurants', style: AppTypography.titleMedium),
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
            ],
          ),

          // Floating View Cart Pill if cart has items
          if (_cart.itemCount > 0)
            Positioned(
              left: AppDimensions.space20,
              right: AppDimensions.space20,
              bottom: AppDimensions.space16,
              child: InkWell(
                borderRadius: AppDimensions.roundedFull,
                onTap: _openCart,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: AppDimensions.roundedFull,
                    boxShadow: AppDimensions.elevatedShadow,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_cart.itemCount}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'View Basket',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ],
                      ),
                      Text(
                        '\$${_cart.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDishItem({
    required String id,
    required String name,
    required String description,
    required double price,
    required String restaurant,
  }) {
    return AppCard(
      onTap: () => ItemCustomizationSheet.show(
        context,
        id: id,
        name: name,
        description: description,
        basePrice: price,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.titleSmall),
                const SizedBox(height: 3),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$${price.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: AppColors.textMuted)),
                    const SizedBox(width: 8),
                    Text(restaurant, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 24),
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
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantDetailScreen(
              restaurantName: name,
              category: category,
              rating: rating,
              eta: eta,
              deliveryFee: deliveryFee,
            ),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 32),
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
