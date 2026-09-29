import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_card.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import '../widgets/slide_to_pay_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CartController _cart = CartController();
  int _selectedAddressIndex = 0;
  int _selectedPaymentIndex = 0;
  bool _isPriorityDelivery = false;
  bool _includeUtensils = false;

  final List<Map<String, String>> _addresses = [
    {
      'label': 'Home',
      'address': 'Apt 4B, 102 Sunset Boulevard, Metro City',
      'instructions': 'Leave at front door and ring buzzer #402',
    },
    {
      'label': 'Work Office',
      'address': 'Tech Park, Tower B, 14th Floor, Suite 1402',
      'instructions': 'Meet in reception lobby',
    },
  ];

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'title': 'Apple Pay',
      'subtitle': 'Default Payment',
      'icon': Icons.apple_rounded,
    },
    {
      'title': 'Visa Card',
      'subtitle': '•••• 4242 (Expires 12/28)',
      'icon': Icons.credit_card_rounded,
    },
    {
      'title': 'Cash on Delivery',
      'subtitle': 'Pay courier upon arrival',
      'icon': Icons.payments_outlined,
    },
  ];

  double get _finalTotal =>
      _cart.grandTotal + (_isPriorityDelivery ? 1.99 : 0.0);

  Future<void> _processOrder() async {
    // Simulate real order processing delay
    await Future.delayed(const Duration(milliseconds: 1400));

    if (!mounted) return;

    // Show celebratory confirmation sheet
    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(AppDimensions.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.statusSuccess, size: 48),
            ),
            const SizedBox(height: 16),
            const Text('Order Confirmed!', style: AppTypography.displayMedium),
            const SizedBox(height: 8),
            const Text(
              'Artisan Burger Co. has received your order and started cooking.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMedium),
              ),
              onPressed: () {
                _cart.clearCart();
                Navigator.of(ctx).pop(); // dismiss modal
                Navigator.of(context).popUntil((route) => route.isFirst); // back to root tracking screen
              },
              child: const Text('Track Delivery Live', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout & Delivery'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // Delivery Address Section
          const Text('Delivery Address', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: List.generate(_addresses.length, (index) {
                final addr = _addresses[index];
                final isSelected = _selectedAddressIndex == index;
                return InkWell(
                  onTap: () => setState(() => _selectedAddressIndex = index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.borderLight,
                              width: isSelected ? 6 : 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(addr['label']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  if (isSelected) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryLight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text('Selected', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(addr['address']!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text('Note: ${addr['instructions']!}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 20),

          // Delivery Speed
          const Text('Delivery Speed', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildSpeedCard(
                  title: 'Standard',
                  subtitle: '20-30 mins',
                  price: 'Included',
                  isSelected: !_isPriorityDelivery,
                  onTap: () => setState(() => _isPriorityDelivery = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSpeedCard(
                  title: 'Priority ⚡',
                  subtitle: '15-20 mins',
                  price: '+\$1.99',
                  isSelected: _isPriorityDelivery,
                  onTap: () => setState(() => _isPriorityDelivery = true),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Payment Methods
          const Text('Payment Method', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: List.generate(_paymentMethods.length, (index) {
                final payment = _paymentMethods[index];
                final isSelected = _selectedPaymentIndex == index;
                return InkWell(
                  onTap: () => setState(() => _selectedPaymentIndex = index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      children: [
                        Icon(payment['icon'] as IconData, size: 24, color: AppColors.textPrimary),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(payment['title'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                              Text(payment['subtitle'] as String, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.borderLight,
                              width: isSelected ? 6 : 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 20),

          // Utensils Eco Toggle
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.eco_outlined, color: AppColors.statusSuccess, size: 22),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Include Cutlery & Napkins', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('Zero plastic waste initiative', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                Switch.adaptive(
                  value: _includeUtensils,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) => setState(() => _includeUtensils = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Slide To Pay Micro-Interaction
          SlideToPayButton(
            label: 'Slide to Pay • \$${_finalTotal.toStringAsFixed(2)}',
            onConfirmed: _processOrder,
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSpeedCard({
    required String title,
    required String subtitle,
    required String price,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: AppDimensions.roundedLarge,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.space16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surfaceLight,
          borderRadius: AppDimensions.roundedLarge,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(
              price,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
