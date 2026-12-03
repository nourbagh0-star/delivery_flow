import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/features/refund/presentation/screens/refund_portal_screen.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategory = 0;

  final List<String> _categories = [
    'All Topics',
    'Orders & Delivery',
    'Refunds & Payment',
    'Vouchers & Loyalty',
  ];

  final List<Map<String, dynamic>> _faqs = [
    {
      'category': 'Orders & Delivery',
      'question': 'How do I track my delivery in real time?',
      'answer':
          'Once your order is confirmed, open the "Tracking" tab in the bottom navigation bar. You will see a live GPS map displaying your courier\'s exact location and live countdown ETA.',
    },
    {
      'category': 'Orders & Delivery',
      'question': 'Can I change my delivery address or instructions?',
      'answer':
          'Yes! On the Tracking screen, tap "Need Help with your Order?" and select "Update Delivery Instructions" to modify your gate code or drop-off notes.',
    },
    {
      'category': 'Refunds & Payment',
      'question': 'What happens if I cancel my order?',
      'answer':
          'If you cancel before food preparation is finalized, 100% of your total payment is automatically refunded back to your original payment method within 1-3 business days.',
    },
    {
      'category': 'Refunds & Payment',
      'question': 'Which payment methods are accepted?',
      'answer':
          'We support Apple Pay, Google Pay, all major Credit/Debit Cards (Visa, Mastercard, Amex), and Cash on Delivery.',
    },
    {
      'category': 'Vouchers & Loyalty',
      'question': 'How do I earn and redeem VIP reward points?',
      'answer':
          'You earn 10 points for every \$1 spent on orders, plus bonus points for rating your couriers. Visit the "Rewards & Loyalty Hub" from your Profile to redeem points for \$5 vouchers, free delivery, and perks.',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showLiveChatDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedLarge),
        title: const Row(
          children: [
            Icon(Icons.support_agent_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('24/7 Priority Support'),
          ],
        ),
        content: const Text(
          'Connecting to Priority Agent Sarah...\n\n"Hello Nour! How can I assist you with your delivery today?"',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support ticket #TK-4029 opened')),
              );
            },
            child: const Text(
              'Reply in Chat',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredFaqs = _faqs.where((faq) {
      if (_selectedCategory != 0) {
        if (faq['category'] != _categories[_selectedCategory]) return false;
      }
      if (query.isNotEmpty) {
        final q = (faq['question'] as String).toLowerCase();
        final a = (faq['answer'] as String).toLowerCase();
        if (!q.contains(query) && !a.contains(query)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support Center')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // Help Search Bar
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: AppDimensions.roundedMedium,
              border: Border.all(color: AppColors.borderLight),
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
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search help topics, refunds, tracking...',
                      hintStyle: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Self-Service Issue & Refund Portal Quick Card
          AppCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RefundPortalScreen(orderId: '#DF-8924'),
                ),
              );
            },
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.statusError,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Self-Service Issue & Refund Portal',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Report missing or damaged items for instant wallet credit',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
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
          const SizedBox(height: 18),

          // Direct Contact Cards
          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Live Chat',
                  subtitle: '< 1m response',
                  color: AppColors.primary,
                  onTap: _showLiveChatDialog,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildContactCard(
                  icon: Icons.call_outlined,
                  title: 'Call Support',
                  subtitle: 'Toll-free 24/7',
                  color: AppColors.statusSuccess,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Dialing priority customer line 1-800-FLOW-APP...',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Categories Tabs
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = _selectedCategory == index;
                return ChoiceChip(
                  label: Text(_categories[index]),
                  selected: isSelected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = index),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // FAQ Accordion Section
          const Text(
            'Frequently Asked Questions',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: 12),

          if (filteredFaqs.isEmpty) ...[
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'No FAQs match your search query.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          ] else ...[
            ...filteredFaqs.map((faq) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(
                        faq['question'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Text(
                          faq['answer'] as String,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],

          const SizedBox(height: 24),

          // Still need help banner
          AppCard(
            backgroundColor: const Color(0xFFF0FDF4),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.statusSuccess,
                  size: 28,
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '100% Satisfaction Guarantee',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Late or missing items are refunded instantly.',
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

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
