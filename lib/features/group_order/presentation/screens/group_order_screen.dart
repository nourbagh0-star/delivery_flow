import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/group_order/data/models/group_order_session.dart';
import 'package:delivery_flow/features/group_order/presentation/controllers/group_order_controller.dart';

class GroupOrderScreen extends StatefulWidget {
  final String restaurantName;

  const GroupOrderScreen({
    super.key,
    this.restaurantName = 'Artisan Burger Co.',
  });

  @override
  State<GroupOrderScreen> createState() => _GroupOrderScreenState();
}

class _GroupOrderScreenState extends State<GroupOrderScreen> {
  final GroupOrderController _groupController = GroupOrderController.instance;

  @override
  void initState() {
    super.initState();
    _groupController.addListener(_onGroupChanged);
    if (!_groupController.isGroupOrderActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_groupController.isGroupOrderActive) {
          _groupController.startGroupOrder(
            restaurantName: widget.restaurantName,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _groupController.removeListener(_onGroupChanged);
    super.dispose();
  }

  void _onGroupChanged() {
    if (mounted) setState(() {});
  }

  void _copyInviteLink() {
    final session = _groupController.session;
    if (session == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invite link copied! Code: ${session.groupCode}'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _proceedToCheckout() {
    _groupController.lockGroupCart();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = _groupController.session;

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group Order')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.group_off_rounded,
                size: 64,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 16),
              const Text(
                'No Active Group Order',
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Start New Group Order',
                onPressed: () {
                  _groupController.startGroupOrder(
                    restaurantName: widget.restaurantName,
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Group Order',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              session.restaurantName,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Share Invite',
            icon: const Icon(Icons.share_outlined, color: AppColors.primary),
            onPressed: _copyInviteLink,
          ),
          IconButton(
            tooltip: 'Cancel Group',
            icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
            onPressed: () {
              _groupController.cancelGroupOrder();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PIN Code & Share Hero Banner
            Container(
              padding: const EdgeInsets.all(AppDimensions.space16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.85),
                  ],
                ),
                borderRadius: AppDimensions.roundedLarge,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GROUP ORDER CODE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          session.groupCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Share this code with friends to add dishes',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: _copyInviteLink,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Copy',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Bill Splitting Policy Selector
            const Text('Bill Payment Policy', style: AppTypography.titleMedium),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _buildPolicyRadio(
                    policy: PaymentPolicy.hostPaysAll,
                    currentPolicy: session.paymentPolicy,
                    icon: Icons.workspace_premium_rounded,
                    title: 'Host Pays All',
                    description:
                        'You cover the total bill for all friends in this group.',
                  ),
                  const Divider(height: 12),
                  _buildPolicyRadio(
                    policy: PaymentPolicy.splitEvenly,
                    currentPolicy: session.paymentPolicy,
                    icon: Icons.pie_chart_outline_rounded,
                    title: 'Split Evenly',
                    description:
                        'Total is divided equally between all active members.',
                  ),
                  const Divider(height: 12),
                  _buildPolicyRadio(
                    policy: PaymentPolicy.payForSelf,
                    currentPolicy: session.paymentPolicy,
                    icon: Icons.credit_card_rounded,
                    title: 'Pay for Yourself',
                    description:
                        'Each member pays only for their individual selections.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Spending Limit per Guest
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Guest Spending Limit',
                  style: AppTypography.titleMedium,
                ),
                if (session.spendingLimitPerPerson != null)
                  Text(
                    'Max \$${session.spendingLimitPerPerson!.toStringAsFixed(0)}/person',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildLimitChip(
                  label: 'No Limit',
                  value: null,
                  selected: session.spendingLimitPerPerson == null,
                ),
                _buildLimitChip(
                  label: '\$20 Max',
                  value: 20.0,
                  selected: session.spendingLimitPerPerson == 20.0,
                ),
                _buildLimitChip(
                  label: '\$30 Max',
                  value: 30.0,
                  selected: session.spendingLimitPerPerson == 30.0,
                ),
                _buildLimitChip(
                  label: '\$40 Max',
                  value: 40.0,
                  selected: session.spendingLimitPerPerson == 40.0,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Live Members Roster
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Members (${session.members.length})',
                  style: AppTypography.titleMedium,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: session.isLocked
                        ? Colors.red.shade50
                        : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    session.isLocked ? '🔒 Cart Locked' : '🟢 Open for Orders',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: session.isLocked
                          ? AppColors.statusError
                          : AppColors.statusSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Member Cards List
            ...List.generate(session.members.length, (idx) {
              final member = session.members[idx];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: member.avatarColor,
                            child: Text(
                              member.name[0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      member.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (member.isHost) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: const Text(
                                          'HOST',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '${member.totalItemCount} items • \$${member.memberTotal.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () =>
                                _groupController.toggleMemberReady(member.id),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: member.isReady
                                    ? const Color(0xFFE8F5E9)
                                    : const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: member.isReady
                                      ? AppColors.statusSuccess
                                      : const Color(0xFFFFB74D),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    member.isReady
                                        ? Icons.check_circle_rounded
                                        : Icons.hourglass_top_rounded,
                                    size: 13,
                                    color: member.isReady
                                        ? AppColors.statusSuccess
                                        : const Color(0xFFE65100),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    member.isReady ? 'Ready' : 'Ordering',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: member.isReady
                                          ? AppColors.statusSuccess
                                          : const Color(0xFFE65100),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (member.items.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundLight,
                            borderRadius: AppDimensions.roundedMedium,
                          ),
                          child: Column(
                            children: member.items.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3.0,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${item.quantity}x',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        item.name +
                                            (item.customization != null
                                                ? ' (${item.customization})'
                                                : ''),
                                        style: const TextStyle(fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '\$${item.totalPrice.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 12),

            // Simulation Controls Toolbar
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: AppDimensions.roundedLarge,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Live Simulation Toolbar',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.person_add_rounded, size: 14),
                          label: const Text(
                            'Add Friend',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            final names = [
                              'David Kim',
                              'Maya Lin',
                              'Lucas Silva',
                              'Elena Rostova',
                            ];
                            final nextName =
                                names[session.members.length % names.length];
                            _groupController.simulateGuestJoin(nextName);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(
                            Icons.restaurant_menu_rounded,
                            size: 14,
                          ),
                          label: const Text(
                            'Friend Adds Dish',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            _groupController.simulateGuestAddingDish();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppDimensions.space16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          border: Border(top: BorderSide(color: AppColors.borderLight)),
          boxShadow: AppDimensions.cardShadow,
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${session.totalItemsCount} items • \$${session.groupSubtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        session.paymentPolicy == PaymentPolicy.splitEvenly
                            ? 'Split ${session.members.length} ways: \$${session.splitPerPerson.toStringAsFixed(2)}/each'
                            : session.paymentPolicy == PaymentPolicy.hostPaysAll
                            ? 'Host covers full total'
                            : 'Your share: \$${session.members.first.memberTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      session.paymentPolicy.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Lock & Checkout',
                icon: const Icon(Icons.lock_outline_rounded, size: 18),
                onPressed: _proceedToCheckout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPolicyRadio({
    required PaymentPolicy policy,
    required PaymentPolicy currentPolicy,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final isSelected = policy == currentPolicy;
    return InkWell(
      onTap: () => _groupController.setPaymentPolicy(policy),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.borderLight,
                  width: isSelected ? 5 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLimitChip({
    required String label,
    required double? value,
    required bool selected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceLight,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      onSelected: (_) => _groupController.setSpendingLimit(value),
    );
  }
}
