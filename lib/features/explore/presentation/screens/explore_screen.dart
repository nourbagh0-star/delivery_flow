import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:delivery_flow/features/explore/presentation/widgets/item_customization_sheet.dart';
import 'package:delivery_flow/features/explore/presentation/screens/restaurant_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final CartController _cart = CartController();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String? _selectedCategory;
  int _activeFilterIndex =
      0; // 0: All, 1: Free Delivery, 2: Under 25m, 3: Top Rated

  final List<Map<String, dynamic>> _allDishes = [
    {
      'id': 'dish_burger',
      'name': 'Truffle & Bacon Wagyu Burger',
      'category': 'Burgers',
      'description':
          'Double smashed wagyu patties, smoked gouda, black truffle mayo',
      'price': 16.50,
      'restaurant': 'Artisan Burger Co.',
      'rating': 4.9,
      'eta': '20-30 min',
      'freeDelivery': true,
    },
    {
      'id': 'dish_pizza',
      'name': 'Woodfired Margherita DOC',
      'category': 'Pizza',
      'description':
          'San Marzano tomatoes, buffalo mozzarella, fresh basil, EVOO',
      'price': 14.00,
      'restaurant': 'Trattoria Bella Napoli',
      'rating': 4.9,
      'eta': '25-35 min',
      'freeDelivery': false,
    },
    {
      'id': 'dish_sushi',
      'name': 'Dragon Roll & Spicy Salmon Combo',
      'category': 'Sushi',
      'description': 'Fresh Atlantic salmon, avocado, unagi eel sauce, tobiko',
      'price': 19.50,
      'restaurant': 'Tokyo Ramen & Sushi Bar',
      'rating': 4.8,
      'eta': '15-25 min',
      'freeDelivery': true,
    },
    {
      'id': 'dish_fries',
      'name': 'Parmesan Herb Truffle Fries',
      'category': 'Burgers',
      'description':
          'Crispy russet fries tossed in black truffle butter & aged parmesan',
      'price': 7.00,
      'restaurant': 'Artisan Burger Co.',
      'rating': 4.8,
      'eta': '20-30 min',
      'freeDelivery': true,
    },
    {
      'id': 'dish_healthy',
      'name': 'Avocado Green Goddess Bowl',
      'category': 'Healthy',
      'description':
          'Organic quinoa, Hass avocado, edamame, baby spinach, tahini lime dressing',
      'price': 13.00,
      'restaurant': 'Green Bowl Salad Co.',
      'rating': 4.7,
      'eta': '15-20 min',
      'freeDelivery': true,
    },
    {
      'id': 'dish_dessert',
      'name': 'Warm Salted Caramel Churros',
      'category': 'Desserts',
      'description':
          'Crispy golden loops tossed in cinnamon sugar with dulce de leche dip',
      'price': 6.50,
      'restaurant': 'Trattoria Bella Napoli',
      'rating': 4.8,
      'eta': '25-35 min',
      'freeDelivery': false,
    },
  ];

  final List<Map<String, dynamic>> _allRestaurants = [
    {
      'name': 'Artisan Burger Co.',
      'category': 'Burgers',
      'cuisine': 'Gourmet Wagyu Burgers • American',
      'rating': '4.8 (850+)',
      'eta': '20-30 min',
      'deliveryFee': 'Free Delivery',
      'isFreeDelivery': true,
      'isUnder25': false,
      'isTopRated': true,
    },
    {
      'name': 'Trattoria Bella Napoli',
      'category': 'Pizza',
      'cuisine': 'Woodfired Pizza • Italian • Pastas',
      'rating': '4.9 (1.2k+)',
      'eta': '25-35 min',
      'deliveryFee': '\$1.99 Delivery',
      'isFreeDelivery': false,
      'isUnder25': false,
      'isTopRated': true,
    },
    {
      'name': 'Tokyo Ramen & Sushi Bar',
      'category': 'Sushi',
      'cuisine': 'Authentic Ramen • Japanese Rolls',
      'rating': '4.7 (420+)',
      'eta': '15-25 min',
      'deliveryFee': 'Free Delivery',
      'isFreeDelivery': true,
      'isUnder25': true,
      'isTopRated': false,
    },
    {
      'name': 'Green Bowl Salad Co.',
      'category': 'Healthy',
      'cuisine': 'Organic Bowls • Smoothies • Vegan',
      'rating': '4.8 (310+)',
      'eta': '15-20 min',
      'deliveryFee': 'Free Delivery',
      'isFreeDelivery': true,
      'isUnder25': true,
      'isTopRated': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _cart.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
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

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = null;
      _activeFilterIndex = 0;
    });
  }

  List<Map<String, dynamic>> get _filteredDishes {
    return _allDishes.where((dish) {
      // 1. Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final name = (dish['name'] as String).toLowerCase();
        final desc = (dish['description'] as String).toLowerCase();
        final rest = (dish['restaurant'] as String).toLowerCase();
        if (!name.contains(query) &&
            !desc.contains(query) &&
            !rest.contains(query)) {
          return false;
        }
      }

      // 2. Category Filter
      if (_selectedCategory != null) {
        if (dish['category'] != _selectedCategory) {
          return false;
        }
      }

      // 3. Quick Filter Pill
      if (_activeFilterIndex == 1 && !(dish['freeDelivery'] as bool)) {
        return false;
      }
      if (_activeFilterIndex == 2) {
        final eta = dish['eta'] as String;
        if (!eta.contains('15-20') && !eta.contains('15-25')) return false;
      }
      if (_activeFilterIndex == 3 && (dish['rating'] as double) < 4.8) {
        return false;
      }

      return true;
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredRestaurants {
    return _allRestaurants.where((rest) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final name = (rest['name'] as String).toLowerCase();
        final cuisine = (rest['cuisine'] as String).toLowerCase();
        if (!name.contains(query) && !cuisine.contains(query)) {
          return false;
        }
      }

      if (_selectedCategory != null) {
        if (rest['category'] != _selectedCategory) {
          return false;
        }
      }

      if (_activeFilterIndex == 1 && !(rest['isFreeDelivery'] as bool)) {
        return false;
      }
      if (_activeFilterIndex == 2 && !(rest['isUnder25'] as bool)) {
        return false;
      }
      if (_activeFilterIndex == 3 && !(rest['isTopRated'] as bool)) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredDishes = _filteredDishes;
    final filteredRestaurants = _filteredRestaurants;
    final hasNoResults = filteredDishes.isEmpty && filteredRestaurants.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore & Order'),
        actions: [
          ListenableBuilder(
            listenable: NotificationController.instance,
            builder: (context, _) {
              final unread = NotificationController.instance.unreadCount;
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  backgroundColor: AppColors.primary,
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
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
              // Interactive Live Search Bar
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: AppDimensions.roundedMedium,
                  border: Border.all(
                    color: _searchQuery.isNotEmpty
                        ? AppColors.primary
                        : AppColors.borderLight,
                    width: _searchQuery.isNotEmpty ? 1.5 : 1.0,
                  ),
                  boxShadow: AppDimensions.cardShadow,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val.trim();
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search burgers, ramen, salads, pizza...',
                          hintStyle: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      IconButton(
                        icon: const Icon(
                          Icons.cancel_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Filter Chips Bar
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildFilterPill('All Filters', 0),
                    const SizedBox(width: 8),
                    _buildFilterPill('Free Delivery 🏷️', 1),
                    const SizedBox(width: 8),
                    _buildFilterPill('Under 25 min ⚡', 2),
                    const SizedBox(width: 8),
                    _buildFilterPill('Top Rated ★ 4.8+', 3),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Top Categories Carousel
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Top Categories',
                    style: AppTypography.titleMedium,
                  ),
                  if (_selectedCategory != null)
                    TextButton(
                      onPressed: () => setState(() => _selectedCategory = null),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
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

              // Empty Search State
              if (hasNoResults) ...[
                const SizedBox(height: 32),
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_off_rounded,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Matching Dishes Found',
                        style: AppTypography.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Try adjusting your search query or reset the filters.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 18),
                      AppButton(
                        label: 'Reset All Filters',
                        width: 170,
                        height: 44,
                        variant: ButtonVariant.outline,
                        onPressed: _clearAllFilters,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Trending Dishes Section
                if (filteredDishes.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Trending Dishes (${filteredDishes.length})',
                        style: AppTypography.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...filteredDishes.map((dish) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildDishItem(
                        id: dish['id'] as String,
                        name: dish['name'] as String,
                        description: dish['description'] as String,
                        price: dish['price'] as double,
                        restaurant: dish['restaurant'] as String,
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],

                // Featured Restaurants Section
                if (filteredRestaurants.isNotEmpty) ...[
                  Text(
                    'Featured Restaurants (${filteredRestaurants.length})',
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...filteredRestaurants.map((rest) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildRestaurantItem(
                        name: rest['name'] as String,
                        category: rest['cuisine'] as String,
                        rating: rest['rating'] as String,
                        eta: rest['eta'] as String,
                        deliveryFee: rest['deliveryFee'] as String,
                      ),
                    );
                  }),
                ],
              ],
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_cart.itemCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'View Basket',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '\$${_cart.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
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

  Widget _buildFilterPill(String label, int index) {
    final isSelected = _activeFilterIndex == index;
    return InkWell(
      borderRadius: AppDimensions.roundedFull,
      onTap: () {
        setState(() {
          _activeFilterIndex = isSelected ? 0 : index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceLight,
          borderRadius: AppDimensions.roundedFull,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
          ),
          boxShadow: isSelected ? AppDimensions.cardShadow : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, IconData icon) {
    final isSelected = _selectedCategory == title;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        borderRadius: AppDimensions.roundedMedium,
        onTap: () {
          setState(() {
            _selectedCategory = isSelected ? null : title;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 82,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryLight : AppColors.surfaceLight,
            borderRadius: AppDimensions.roundedMedium,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.borderLight,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? AppDimensions.cardShadow : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primaryDark : AppColors.primary,
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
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
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '•',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      restaurant,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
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
            child: const Icon(
              Icons.add_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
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
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.primary,
              size: 32,
            ),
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
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      rating,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '•',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      eta,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '•',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      deliveryFee,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.statusSuccess,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
