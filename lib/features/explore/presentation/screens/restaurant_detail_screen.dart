import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import 'package:delivery_flow/features/explore/presentation/widgets/item_customization_sheet.dart';
import 'package:delivery_flow/features/group_order/presentation/screens/group_order_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final String restaurantName;
  final String category;
  final String rating;
  final String eta;
  final String deliveryFee;

  const RestaurantDetailScreen({
    super.key,
    this.restaurantName = 'Artisan Burger Co.',
    this.category = 'Gourmet Wagyu Burgers • American • Craft Fries',
    this.rating = '4.8 (850+ reviews)',
    this.eta = '20-30 min',
    this.deliveryFee = 'Free Delivery',
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CartController _cart = CartController();
  bool _isFavorite = false;

  final List<String> _categories = [
    'Popular',
    'Burgers',
    'Loaded Sides',
    'Beverages',
    'Desserts',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _cart.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Parallax Hero App Bar
              SliverAppBar(
                expandedHeight: 220.0,
                pinned: true,
                elevation: 0,
                backgroundColor: AppColors.surfaceLight,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: AppColors.surfaceLight.withValues(
                      alpha: 0.9,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  CircleAvatar(
                    backgroundColor: AppColors.surfaceLight.withValues(
                      alpha: 0.9,
                    ),
                    child: IconButton(
                      icon: Icon(
                        _isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _isFavorite
                            ? AppColors.statusError
                            : AppColors.textPrimary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() => _isFavorite = !_isFavorite);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _isFavorite
                                  ? 'Saved to Favorites!'
                                  : 'Removed from Favorites',
                            ),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.surfaceLight.withValues(
                      alpha: 0.9,
                    ),
                    child: IconButton(
                      tooltip: 'Group Order',
                      icon: const Icon(
                        Icons.groups_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GroupOrderScreen(
                              restaurantName: widget.restaurantName,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.surfaceLight.withValues(
                      alpha: 0.9,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.share_outlined,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Restaurant link copied to clipboard!',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: const Color(0xFF2C241D),
                        child: Center(
                          child: Icon(
                            Icons.lunch_dining_rounded,
                            size: 90,
                            color: AppColors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.4),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 20,
                        right: 20,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Top Rated',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Free Delivery Available',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Restaurant Header Info Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.space20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.restaurantName,
                        style: AppTypography.displayMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(widget.category, style: AppTypography.bodyMedium),
                      const SizedBox(height: 14),

                      // Metadata Row
                      Row(
                        children: [
                          _buildBadge(
                            Icons.star_rounded,
                            widget.rating,
                            Colors.amber,
                            AppColors.textPrimary,
                          ),
                          const SizedBox(width: 8),
                          _buildBadge(
                            Icons.access_time_rounded,
                            widget.eta,
                            AppColors.textSecondary,
                            AppColors.textPrimary,
                          ),
                          const SizedBox(width: 8),
                          _buildBadge(
                            Icons.delivery_dining_rounded,
                            widget.deliveryFee,
                            AppColors.statusSuccess,
                            AppColors.statusSuccess,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Group Order Banner Pill
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GroupOrderScreen(
                                restaurantName: widget.restaurantName,
                              ),
                            ),
                          );
                        },
                        borderRadius: AppDimensions.roundedMedium,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: AppDimensions.roundedMedium,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.groups_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Start a Group Order to invite friends & split the bill',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 12,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                    ],
                  ),
                ),
              ),

              // Sticky Categories Tab Bar
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyTabBarDelegate(
                  TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 3,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    tabs: _categories.map((cat) => Tab(text: cat)).toList(),
                  ),
                ),
              ),

              // Menu Items List
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.space20,
                  AppDimensions.space16,
                  AppDimensions.space20,
                  100, // room for floating cart bar
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildMenuItem(
                      id: 'menu_wagyu_burger',
                      name: 'Truffle & Bacon Wagyu Burger',
                      description:
                          'Double smashed wagyu patties, smoked gouda, black truffle mayo, brioche bun',
                      price: 16.50,
                      isPopular: true,
                    ),
                    const SizedBox(height: 12),
                    _buildMenuItem(
                      id: 'menu_crispy_chicken',
                      name: 'Nashville Hot Crispy Chicken',
                      description:
                          'Spicy buttermilk fried chicken breast, sweet pickle slaw, habanero drizzle',
                      price: 13.50,
                      isPopular: true,
                    ),
                    const SizedBox(height: 12),
                    _buildMenuItem(
                      id: 'menu_truffle_fries',
                      name: 'Parmesan Herb Truffle Fries',
                      description:
                          'Crispy skin-on russet potatoes tossed in white truffle oil and aged parmesan',
                      price: 7.00,
                      isPopular: false,
                    ),
                    const SizedBox(height: 12),
                    _buildMenuItem(
                      id: 'menu_onion_rings',
                      name: 'Beer-Battered Onion Rings',
                      description:
                          'Hand-cut jumbo sweet onions in crisp IPA batter with house ranch dip',
                      price: 6.50,
                      isPopular: false,
                    ),
                    const SizedBox(height: 12),
                    _buildMenuItem(
                      id: 'menu_cold_brew_shake',
                      name: 'Craft Cold Brew Milkshake',
                      description:
                          'Artisan cold brew espresso blended with premium Madagascar vanilla custard',
                      price: 6.50,
                      isPopular: true,
                    ),
                    const SizedBox(height: 12),
                    _buildMenuItem(
                      id: 'menu_caramel_churros',
                      name: 'Cinnamon Salted Caramel Churros',
                      description:
                          'Fresh fried golden churro loops dusted with cinnamon sugar & dulce de leche',
                      price: 5.50,
                      isPopular: false,
                    ),
                  ]),
                ),
              ),
            ],
          ),

          // Floating View Basket Bar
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

  Widget _buildBadge(
    IconData icon,
    String text,
    Color iconColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String id,
    required String name,
    required String description,
    required double price,
    required bool isPopular,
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
                if (isPopular) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Popular',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
                Text(name, style: AppTypography.titleSmall),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTypography.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.add_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: AppColors.surfaceLight, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return false;
  }
}
