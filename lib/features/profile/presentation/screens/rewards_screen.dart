import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _userPoints = 1420;
  final CartController _cart = CartController();

  final List<Map<String, dynamic>> _vouchers = [
    {
      'title': '\$5 Off Any Order',
      'cost': 500,
      'code': 'SAVE5',
      'description': 'Applicable on orders above \$20',
      'icon': Icons.discount_rounded,
      'color': AppColors.primary,
    },
    {
      'title': 'Free Delivery Pass',
      'cost': 300,
      'code': 'DELIVERYFREE',
      'description': 'Valid on all partner restaurants',
      'icon': Icons.delivery_dining_rounded,
      'color': AppColors.statusSuccess,
    },
    {
      'title': 'Free Gourmet Dessert',
      'cost': 450,
      'code': 'SWEETTOOTH',
      'description': 'Enjoy warm churros or mochi donuts',
      'icon': Icons.icecream_rounded,
      'color': Colors.purple,
    },
  ];

  final List<Map<String, String>> _pointsHistory = [
    {
      'title': 'Order #DF-8924 Completed',
      'date': 'Today, 7:45 PM',
      'points': '+48 pts',
    },
    {
      'title': '5-Star Courier Review Bonus',
      'date': 'Today, 7:50 PM',
      'points': '+20 pts',
    },
    {
      'title': 'Order #DF-7812 Completed',
      'date': 'Sep 25, 1:30 PM',
      'points': '+23 pts',
    },
  ];

  void _redeemVoucher(Map<String, dynamic> voucher) {
    final cost = voucher['cost'] as int;
    final code = voucher['code'] as String;

    if (_userPoints < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough points to redeem this voucher.'),
          backgroundColor: AppColors.statusError,
        ),
      );
      return;
    }

    setState(() {
      _userPoints -= cost;
    });

    _cart.applyPromo(code);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Voucher "${voucher['title']}" redeemed and applied to cart!',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.statusSuccess,
        action: SnackBarAction(
          label: 'View Cart',
          textColor: Colors.white,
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
      appBar: AppBar(title: const Text('Rewards & Loyalty')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // VIP Gold Member Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2A231C), Color(0xFF161311)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppDimensions.roundedLarge,
              boxShadow: AppDimensions.elevatedShadow,
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFFD4AF37),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'VIP GOLD TIER',
                          style: TextStyle(
                            color: Color(0xFFD4AF37),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'FLOW PASS',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Available Reward Points',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$_userPoints',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'points',
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '≈ \$${(_userPoints / 100).toStringAsFixed(2)} value',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tier Progress
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    value: 0.82,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFD4AF37),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Gold Status',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    Text(
                      '80 pts to Platinum 💎',
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Redeem Rewards Section
          const Text('Redeem Vouchers', style: AppTypography.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'Convert points into instant savings at checkout',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 12),

          ..._vouchers.map((voucher) {
            final canAfford = _userPoints >= (voucher['cost'] as int);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (voucher['color'] as Color).withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        voucher['icon'] as IconData,
                        color: voucher['color'] as Color,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            voucher['title'] as String,
                            style: AppTypography.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            voucher['description'] as String,
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${voucher['cost']} pts',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAfford
                            ? AppColors.primary
                            : AppColors.borderLight,
                        foregroundColor: canAfford
                            ? Colors.white
                            : AppColors.textMuted,
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        elevation: 0,
                      ),
                      onPressed: canAfford
                          ? () => _redeemVoucher(voucher)
                          : null,
                      child: const Text(
                        'Redeem',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),

          // Points History Section
          const Text(
            'Recent Points Activity',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: 12),

          AppCard(
            padding: const EdgeInsets.all(AppDimensions.space16),
            child: Column(
              children: List.generate(_pointsHistory.length, (index) {
                final item = _pointsHistory[index];
                final isLast = index == _pointsHistory.length - 1;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title']!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['date']!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item['points']!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.statusSuccess,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast) const Divider(height: 16),
                  ],
                );
              }),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
