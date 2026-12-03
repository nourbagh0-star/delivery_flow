import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/core/theme/theme_controller.dart';
import 'package:delivery_flow/features/profile/presentation/screens/rewards_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/help_center_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/refund/presentation/screens/wallet_screen.dart';
import 'package:delivery_flow/features/refund/presentation/controllers/refund_controller.dart';
import 'package:delivery_flow/features/address/presentation/controllers/address_controller.dart';
import 'package:delivery_flow/features/address/presentation/screens/saved_addresses_screen.dart';
import 'package:delivery_flow/features/dietary/presentation/controllers/dietary_controller.dart';
import 'package:delivery_flow/features/dietary/presentation/widgets/allergen_preference_sheet.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/sustainability_impact_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ThemeController _themeController = ThemeController();

  String _userName = 'Nour Developer';
  String _userEmail = 'nour@example.com';
  String _userPhone = '+1 (555) 019-2834';

  Future<void> _openEditProfile() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          currentName: _userName,
          currentEmail: _userEmail,
          currentPhone: _userPhone,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _userName = result['name'] as String;
        _userEmail = result['email'] as String;
        _userPhone = result['phone'] as String;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _themeController.addListener(_onThemeChanged);
    RefundController.instance.addListener(_onThemeChanged);
    AddressController.instance.addListener(_onThemeChanged);
    DietaryController.instance.addListener(_onThemeChanged);
    EcoDispatchController.instance.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    _themeController.removeListener(_onThemeChanged);
    RefundController.instance.removeListener(_onThemeChanged);
    AddressController.instance.removeListener(_onThemeChanged);
    DietaryController.instance.removeListener(_onThemeChanged);
    EcoDispatchController.instance.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  void _showPaymentMethodsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(AppDimensions.space20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Payment Methods', style: AppTypography.titleLarge),
            const SizedBox(height: 16),
            AppCard(
              child: const Row(
                children: [
                  Icon(Icons.apple_rounded, size: 28),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Apple Pay',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Default 1-Tap checkout',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.statusSuccess,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: const Row(
                children: [
                  Icon(
                    Icons.credit_card_rounded,
                    size: 28,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Visa •••• 4242',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Expires 12/28',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: '+ Add New Card',
              variant: ButtonVariant.outline,
              onPressed: () => Navigator.pop(ctx),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeController.isDarkMode;

    return Scaffold(
      appBar: AppBar(title: const Text('Account & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // User Header Card
          AppCard(
            onTap: _openEditProfile,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    _userName.isNotEmpty ? _userName.substring(0, 1) : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _userName,
                              style: AppTypography.titleMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(_userEmail, style: AppTypography.bodySmall),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RewardsScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.workspace_premium_rounded,
                                size: 14,
                                color: Color(0xFFD97706),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'VIP Gold Member • 1,420 pts',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 8,
                                color: Color(0xFFD97706),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Theme Switcher Card (Dark Mode)
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: isDark ? AppColors.primary : Colors.amber,
                      size: 24,
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dark Theme',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          isDark ? 'Dark mode enabled' : 'Light mode enabled',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Switch.adaptive(
                  value: isDark,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {
                    _themeController.toggleTheme(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Setting Options
          _buildSettingTile(
            Icons.workspace_premium_outlined,
            'Rewards & Loyalty Hub',
            '1,420 Points available • Gold Tier',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RewardsScreen()),
              );
            },
          ),
          _buildSettingTile(
            Icons.account_balance_wallet_outlined,
            'DeliveryFlow Wallet',
            '\$${RefundController.instance.walletBalance.toStringAsFixed(2)} available • Instant credits',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              );
            },
          ),
          _buildSettingTile(
            Icons.location_on_outlined,
            'Saved Addresses',
            '${AddressController.instance.addresses.length} saved locations',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedAddressesScreen()),
              );
            },
          ),
          _buildSettingTile(
            Icons.credit_card_rounded,
            'Payment Methods',
            'Apple Pay, Visa •••• 4242',
            onTap: _showPaymentMethodsSheet,
          ),
          _buildSettingTile(
            Icons.health_and_safety_outlined,
            'Dietary & Allergen Guardrails',
            DietaryController.instance.hasGuardrailsActive
                ? '${DietaryController.instance.activeAllergens.length} Allergies • ${DietaryController.instance.activeDietaryTags.length} Preferences'
                : 'Configure safety alerts & chef instructions',
            onTap: () => AllergenPreferenceSheet.show(context),
          ),
          _buildSettingTile(
            Icons.energy_savings_leaf_outlined,
            'Sustainability & Carbon Impact',
            '${EcoDispatchController.instance.ecoProfile.kgCo2Saved.toStringAsFixed(1)} kg CO2 saved • ${EcoDispatchController.instance.ecoProfile.badgeRank}',
            onTap: () => SustainabilityImpactSheet.show(context),
          ),
          _buildSettingTile(
            Icons.notifications_none_rounded,
            'Notifications & Alerts',
            '${NotificationController.instance.unreadCount > 0 ? '${NotificationController.instance.unreadCount} unread • ' : ''}Push & SMS order updates',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          _buildSettingTile(
            Icons.security_rounded,
            'Security & Privacy',
            'Biometric Face ID enabled',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Security settings verified')),
              );
            },
          ),
          _buildSettingTile(
            Icons.support_agent_rounded,
            'Help Center',
            'FAQ & 24/7 Live Support',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: AppColors.textPrimary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSmall),
                  Text(subtitle, style: AppTypography.bodySmall),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
