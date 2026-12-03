import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';
import 'package:delivery_flow/features/group_order/presentation/controllers/group_order_controller.dart';
import 'package:delivery_flow/features/group_order/data/models/group_order_session.dart';
import 'package:delivery_flow/features/receipt/data/models/order_receipt.dart';
import 'package:delivery_flow/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/address/data/models/delivery_address.dart';
import 'package:delivery_flow/features/address/presentation/controllers/address_controller.dart';
import 'package:delivery_flow/features/address/presentation/screens/saved_addresses_screen.dart';
import 'package:delivery_flow/features/schedule/presentation/controllers/schedule_controller.dart';
import 'package:delivery_flow/features/schedule/presentation/screens/scheduled_deliveries_hub_screen.dart';
import 'package:delivery_flow/features/dietary/presentation/widgets/allergen_safety_banner.dart';
import 'package:delivery_flow/features/safedrop/presentation/widgets/drop_off_preference_selector.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/delivery_speed_tier_selector.dart';
import 'package:delivery_flow/features/checkout/presentation/widgets/slide_to_pay_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CartController _cart = CartController();
  final GroupOrderController _group = GroupOrderController.instance;
  final AddressController _addressController = AddressController.instance;

  int _selectedPaymentIndex = 0;
  bool _includeUtensils = false;

  // Scheduled Delivery State
  bool _isScheduled = false;
  int _selectedDayIndex = 0;
  int _selectedTimeSlotIndex = 1;
  bool _repeatWeekly = false;
  final List<String> _recurringDays = ['Mon', 'Wed', 'Fri'];

  final List<String> _days = ['Today', 'Tomorrow', 'Thu, Oct 2'];
  final List<String> _timeSlots = [
    '12:00 PM - 12:30 PM',
    '1:00 PM - 1:30 PM',
    '6:00 PM - 6:30 PM',
    '7:30 PM - 8:00 PM',
    '8:30 PM - 9:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _addressController.addListener(_onStateChanged);
    _cart.addListener(_onStateChanged);
    _group.addListener(_onStateChanged);
    EcoDispatchController.instance.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _addressController.removeListener(_onStateChanged);
    _cart.removeListener(_onStateChanged);
    _group.removeListener(_onStateChanged);
    EcoDispatchController.instance.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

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

  double get _finalTotal {
    double base;
    if (_group.isGroupOrderActive) {
      final session = _group.session!;
      final memberCount = session.members.isEmpty ? 1 : session.members.length;
      switch (session.paymentPolicy) {
        case PaymentPolicy.hostPaysAll:
          base = session.groupSubtotal + _cart.deliveryFee + _cart.serviceFee;
          break;
        case PaymentPolicy.splitEvenly:
          base =
              session.splitPerPerson +
              ((_cart.deliveryFee + _cart.serviceFee) / memberCount);
          break;
        case PaymentPolicy.payForSelf:
          base =
              (session.members.isNotEmpty
                  ? session.members.first.memberTotal
                  : 0.0) +
              ((_cart.deliveryFee + _cart.serviceFee) / memberCount);
          break;
      }
    } else {
      base = _cart.grandTotal;
    }

    // Apply 15% recurring meal plan subscription discount
    if (_isScheduled && _repeatWeekly) {
      base = base * 0.85;
    }

    final tierAdj = !_isScheduled
        ? EcoDispatchController.instance.currentTierAdjustment
        : 0.0;
    final total = base + tierAdj;
    return total > 0 ? total : 0.0;
  }

  Future<void> _processOrder() async {
    // Simulate real order processing delay
    await Future.delayed(const Duration(milliseconds: 1400));

    if (!mounted) return;

    final isGroup = _group.isGroupOrderActive;
    final groupSession = _group.session;

    final scheduledSummary = _isScheduled
        ? '${_days[_selectedDayIndex]} between ${_timeSlots[_selectedTimeSlotIndex]}${_repeatWeekly ? " (Weekly on ${_recurringDays.join(', ')})" : ""}'
        : null;

    if (_isScheduled) {
      final scheduledDate = DateTime.now().add(
        Duration(days: _selectedDayIndex),
      );
      ScheduleController.instance.scheduleOrder(
        restaurantName: 'Artisan Burger Co.',
        restaurantAddress: '742 Evergreen Terrace',
        destinationAddress: _addressController.activeAddress.fullAddress,
        scheduledDate: scheduledDate,
        timeSlot: _timeSlots[_selectedTimeSlotIndex],
        itemNames: _cart.items.isNotEmpty
            ? _cart.items.map((i) => '${i.quantity}x ${i.name}').toList()
            : const ['Classic Truffle Burger', 'Crispy Truffle Fries'],
        totalPrice: _finalTotal,
        isRecurring: _repeatWeekly,
        recurringDays: _repeatWeekly ? _recurringDays : const [],
        recurringDiscountPercent: 15,
      );
    }

    // Initialize SafeDrop verification profile for active order
    SafeDropController.instance.initSession(
      orderId: '#DF-8924',
      method: SafeDropController.instance.currentSession.method,
      requiresPin: SafeDropController.instance.currentSession.requiresPin,
      gateCode: SafeDropController.instance.currentSession.gateCode,
      customInstructions:
          SafeDropController.instance.currentSession.customInstructions,
      doNotRingBell: SafeDropController.instance.currentSession.doNotRingBell,
    );

    // Record eco impact analytics
    EcoDispatchController.instance.recordCompletedOrder(
      EcoDispatchController.instance.selectedTier,
    );

    // Register active order receipt for digital VAT invoice
    final paymentTitle =
        '${_paymentMethods[_selectedPaymentIndex]['title']} (${_paymentMethods[_selectedPaymentIndex]['subtitle']})';
    ReceiptController.instance.addReceipt(
      OrderReceipt(
        orderId: '#DF-8924',
        restaurantName: 'Artisan Burger Co.',
        storeAddress: '108 Downtown Market St, Metro City',
        vatNumber: 'VAT-94819402',
        orderDate: DateTime.now(),
        deliveryAddress: _addressController.activeAddress.fullAddress,
        courierName: 'Alex Vance',
        paymentMethod: paymentTitle,
        items: _cart.items.isNotEmpty
            ? _cart.items
                  .map(
                    (i) => OrderReceiptItem(
                      name: i.name,
                      quantity: i.quantity,
                      unitPrice: i.basePrice,
                      modifiers: i.selectedModifiers
                          .map((m) => m.name)
                          .toList(),
                    ),
                  )
                  .toList()
            : const [
                OrderReceiptItem(
                  name: 'Truffle & Bacon Wagyu Burger',
                  quantity: 1,
                  unitPrice: 16.50,
                  modifiers: ['Extra Smoked Gouda', 'Well Done'],
                ),
                OrderReceiptItem(
                  name: 'Parmesan Herb Truffle Fries',
                  quantity: 1,
                  unitPrice: 7.00,
                ),
              ],
        subtotal: isGroup
            ? (groupSession?.groupSubtotal ?? _cart.subtotal)
            : _cart.subtotal,
        deliveryFee: _cart.deliveryFee,
        serviceFee: _cart.serviceFee,
        tip: _cart.tip,
        discount:
            _cart.promoDiscount +
            (_repeatWeekly ? _cart.grandTotal * 0.15 : 0.0) +
            (!_isScheduled && EcoDispatchController.instance.isEcoSaver
                ? 1.50
                : 0.0),
      ),
    );

    String notifTitle;
    String notifMessage;
    if (isGroup) {
      notifTitle = 'Group Order Placed! 👥';
      notifMessage =
          'Group order ${groupSession?.groupCode} with ${groupSession?.members.length} members confirmed at Artisan Burger Co.';
    } else if (_isScheduled) {
      notifTitle = _repeatWeekly
          ? 'Meal Subscription Active! 🍱'
          : 'Order Scheduled! 🗓️';
      notifMessage =
          'Your order with Artisan Burger Co. is set for $scheduledSummary.';
    } else {
      notifTitle = 'Order Confirmed! 🍔';
      notifMessage = 'Artisan Burger Co. has begun preparing your food.';
    }

    // Trigger in-app push notification
    NotificationController.instance.pushNotification(
      title: notifTitle,
      message: notifMessage,
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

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
              decoration: BoxDecoration(
                color: isGroup
                    ? const Color(0xFFF3E5F5)
                    : (_isScheduled
                          ? const Color(0xFFE3F2FD)
                          : const Color(0xFFE8F5E9)),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isGroup
                    ? Icons.groups_rounded
                    : (_isScheduled
                          ? Icons.calendar_today_rounded
                          : Icons.check_circle_rounded),
                color: isGroup
                    ? const Color(0xFF8E24AA)
                    : (_isScheduled
                          ? const Color(0xFF1976D2)
                          : AppColors.statusSuccess),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isGroup
                  ? 'Group Order Placed!'
                  : (_isScheduled
                        ? (_repeatWeekly
                              ? 'Meal Plan Subscribed!'
                              : 'Order Scheduled!')
                        : 'Order Confirmed!'),
              style: AppTypography.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isGroup
                  ? 'Group ${groupSession?.groupCode} with ${groupSession?.members.length} friends (${groupSession?.totalItemsCount} items) has been received.'
                  : (_isScheduled
                        ? 'Artisan Burger Co. will prepare your order for delivery on $scheduledSummary.'
                        : 'Artisan Burger Co. has received your order and started cooking.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedMedium,
                      ),
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                    icon: const Icon(Icons.receipt_long_rounded, size: 16),
                    label: const Text(
                      'Receipt',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onPressed: () {
                      _cart.clearCart();
                      _group.cancelGroupOrder();
                      Navigator.of(ctx).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const OrderReceiptScreen(orderId: '#DF-8924'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedMedium,
                      ),
                    ),
                    onPressed: () {
                      _cart.clearCart();
                      _group.cancelGroupOrder();
                      Navigator.of(ctx).pop(); // dismiss modal
                      Navigator.of(context).popUntil(
                        (route) => route.isFirst,
                      ); // back to root tracking screen
                    },
                    child: Text(
                      _isScheduled ? 'Done' : 'Track Live',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isScheduled) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFF1976D2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDimensions.roundedMedium,
                    ),
                  ),
                  icon: const Icon(
                    Icons.calendar_month_rounded,
                    size: 18,
                    color: Color(0xFF1976D2),
                  ),
                  label: const Text(
                    'View in Scheduled Deliveries Hub',
                    style: TextStyle(
                      color: Color(0xFF1976D2),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  onPressed: () {
                    _cart.clearCart();
                    _group.cancelGroupOrder();
                    Navigator.of(ctx).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScheduledDeliveriesHubScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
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
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: 'Scheduled Hub',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScheduledDeliveriesHubScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // Group Order Summary (if active)
          if (_group.isGroupOrderActive) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E5F5),
                borderRadius: AppDimensions.roundedLarge,
                border: Border.all(color: const Color(0xFFCE93D8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            color: Color(0xFF7B1FA2),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Group Order: ${_group.session!.groupCode}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: Color(0xFF4A148C),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _group.session!.paymentPolicy.label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7B1FA2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_group.session!.members.length} members • ${_group.session!.totalItemsCount} items • Subtotal: \$${_group.session!.groupSubtotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6A1B9A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _group.session!.members.map((m) {
                      return Chip(
                        avatar: CircleAvatar(
                          backgroundColor: m.avatarColor,
                          child: Text(
                            m.name[0],
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        label: Text(
                          '${m.name} (\$${m.memberTotal.toStringAsFixed(2)})',
                        ),
                        labelStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Delivery Address Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Delivery Address', style: AppTypography.titleMedium),
              TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(
                  Icons.add_location_alt_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: const Text(
                  'Manage',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const SavedAddressesScreen(isSelectionMode: true),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppCard(
            child: Column(
              children: [
                ...(() {
                  final active = _addressController.activeAddress;
                  final others = _addressController.addresses
                      .where((a) => a.id != active.id)
                      .toList();
                  final displayed = [
                    active,
                    if (others.isNotEmpty) others.first,
                  ];
                  return List.generate(displayed.length, (index) {
                    final addr = displayed[index];
                    final isSelected = active.id == addr.id;
                    return InkWell(
                      onTap: () => _addressController.setActiveAddress(addr.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.borderLight,
                                  width: isSelected ? 6 : 2,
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
                                        addr.type.iconEmoji,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        addr.label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        const SizedBox(width: 8),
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
                                            'Selected',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    addr.fullAddress,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.backgroundLight,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          addr.dropOffPreference.badge,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (addr.gateCode != null &&
                                          addr.gateCode!.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          'Gate: ${addr.gateCode}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                })(),
                if (_addressController.addresses.length > 2) ...[
                  const Divider(height: 14),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const SavedAddressesScreen(isSelectionMode: true),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '+ ${_addressController.addresses.length - 2} more saved locations',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Dietary & Allergen Safety Guardrails Banner
          const AllergenSafetyBanner(),

          const SizedBox(height: 20),

          // Delivery Timing Selector
          const Text('Delivery Timing', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildTimingOptionCard(
                  icon: Icons.electric_bolt_rounded,
                  title: 'Now (ASAP)',
                  subtitle: '20-30 min',
                  isSelected: !_isScheduled,
                  onTap: () => setState(() => _isScheduled = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTimingOptionCard(
                  icon: Icons.calendar_month_rounded,
                  title: 'Schedule Ahead',
                  subtitle: 'Pick date & slot',
                  isSelected: _isScheduled,
                  onTap: () => setState(() => _isScheduled = true),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Conditional UI: Scheduling Day & Slot OR ASAP Speed Selector
          if (_isScheduled) ...[
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Delivery Date',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_days.length, (idx) {
                        final isSel = _selectedDayIndex == idx;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(_days[idx]),
                            selected: isSel,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: isSel
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            backgroundColor: AppColors.surfaceLight,
                            onSelected: (_) =>
                                setState(() => _selectedDayIndex = idx),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Select Delivery Window',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_timeSlots.length, (idx) {
                      final isSel = _selectedTimeSlotIndex == idx;
                      return ChoiceChip(
                        label: Text(_timeSlots[idx]),
                        selected: isSel,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        backgroundColor: AppColors.surfaceLight,
                        onSelected: (_) =>
                            setState(() => _selectedTimeSlotIndex = idx),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.repeat_rounded,
                            size: 18,
                            color: Color(0xFF7B1FA2),
                          ),
                          SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Repeat Weekly',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Save 15% on recurring subscription',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _repeatWeekly,
                        activeTrackColor: const Color(0xFF7B1FA2),
                        onChanged: (val) => setState(() => _repeatWeekly = val),
                      ),
                    ],
                  ),
                  if (_repeatWeekly) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Recurring Delivery Days',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children:
                          ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map(
                            (day) {
                              final isSel = _recurringDays.contains(day);
                              return FilterChip(
                                label: Text(day),
                                selected: isSel,
                                selectedColor: const Color(0xFFE1BEE7),
                                checkmarkColor: const Color(0xFF7B1FA2),
                                labelStyle: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isSel
                                      ? const Color(0xFF4A148C)
                                      : AppColors.textPrimary,
                                ),
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _recurringDays.add(day);
                                    } else if (_recurringDays.length > 1) {
                                      _recurringDays.remove(day);
                                    }
                                  });
                                },
                              );
                            },
                          ).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            DeliverySpeedTierSelector(onTierChanged: (_) => setState(() {})),
          ],

          const SizedBox(height: 20),

          // SafeDrop Delivery Preferences
          const DropOffPreferenceSelector(),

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
                        Icon(
                          payment['icon'] as IconData,
                          size: 24,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment['title'] as String,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                payment['subtitle'] as String,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.borderLight,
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
                    Icon(
                      Icons.eco_outlined,
                      color: AppColors.statusSuccess,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Include Cutlery & Napkins',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Zero plastic waste initiative',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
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

          const SizedBox(height: 16),

          // Order Cost Breakdown Card
          AppCard(
            padding: const EdgeInsets.all(AppDimensions.space16),
            child: Column(
              children: [
                if (_group.isGroupOrderActive) ...[
                  ..._buildGroupOrderBreakdownRows(),
                ] else ...[
                  ..._buildStandardOrderBreakdownRows(),
                ],
                if (!_isScheduled &&
                    EcoDispatchController.instance.isEcoSaver) ...[
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.eco_rounded,
                            size: 14,
                            color: Color(0xFF16A34A),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Eco-Saver Green Discount',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '-\$1.50',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF16A34A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
                if (!_isScheduled && EcoDispatchController.instance.isRush) ...[
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.electric_bolt_rounded,
                            size: 14,
                            color: Color(0xFFD97706),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Direct Rush Priority',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFD97706),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '+\$2.49',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFD97706),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _group.isGroupOrderActive
                          ? (_group.session!.paymentPolicy ==
                                    PaymentPolicy.hostPaysAll
                                ? 'Total to Pay (Host)'
                                : _group.session!.paymentPolicy ==
                                      PaymentPolicy.splitEvenly
                                ? 'Total to Pay (Split)'
                                : 'Total to Pay (Your Share)')
                          : 'Total to Pay',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '\$${_finalTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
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

  Widget _buildTimingOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: AppDimensions.roundedLarge,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surfaceLight,
          borderRadius: AppDimensions.roundedLarge,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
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
                  Text(
                    subtitle,
                    style: const TextStyle(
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
    );
  }

  List<Widget> _buildStandardOrderBreakdownRows() {
    return [
      _buildBreakdownRow('Subtotal', '\$${_cart.subtotal.toStringAsFixed(2)}'),
      const SizedBox(height: 6),
      _buildBreakdownRow(
        'Delivery Fee',
        '\$${_cart.deliveryFee.toStringAsFixed(2)}',
      ),
      if (_cart.serviceFee > 0) ...[
        const SizedBox(height: 6),
        _buildBreakdownRow(
          'Estimated Taxes & Service Fee',
          '\$${_cart.serviceFee.toStringAsFixed(2)}',
        ),
      ],
      if (_cart.tip > 0) ...[
        const SizedBox(height: 6),
        _buildBreakdownRow('Courier Tip', '\$${_cart.tip.toStringAsFixed(2)}'),
      ],
      if (_cart.promoDiscount > 0) ...[
        const SizedBox(height: 6),
        _buildBreakdownRow(
          'Voucher Discount (${_cart.appliedPromo ?? 'PROMO'})',
          '-\$${_cart.promoDiscount.toStringAsFixed(2)}',
          color: const Color(0xFF16A34A),
          isBold: true,
        ),
      ],
      if (_isScheduled && _repeatWeekly) ...[
        const SizedBox(height: 6),
        _buildBreakdownRow(
          'Meal Subscription Savings (15%)',
          '-\$${(_cart.grandTotal * 0.15).toStringAsFixed(2)}',
          color: const Color(0xFF7B1FA2),
          isBold: true,
        ),
      ],
    ];
  }

  List<Widget> _buildGroupOrderBreakdownRows() {
    final session = _group.session!;
    final memberCount = session.members.isEmpty ? 1 : session.members.length;
    switch (session.paymentPolicy) {
      case PaymentPolicy.hostPaysAll:
        return [
          _buildBreakdownRow(
            'Group Subtotal (${session.members.length} members)',
            '\$${session.groupSubtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 6),
          _buildBreakdownRow(
            'Delivery Fee',
            '\$${_cart.deliveryFee.toStringAsFixed(2)}',
          ),
          if (_cart.serviceFee > 0) ...[
            const SizedBox(height: 6),
            _buildBreakdownRow(
              'Estimated Taxes & Service Fee',
              '\$${_cart.serviceFee.toStringAsFixed(2)}',
            ),
          ],
        ];
      case PaymentPolicy.splitEvenly:
        return [
          _buildBreakdownRow(
            'Your Equal Share (1 of $memberCount)',
            '\$${session.splitPerPerson.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 6),
          _buildBreakdownRow(
            'Split Delivery & Fees',
            '\$${((_cart.deliveryFee + _cart.serviceFee) / memberCount).toStringAsFixed(2)}',
          ),
        ];
      case PaymentPolicy.payForSelf:
        final myTotal = session.members.isNotEmpty
            ? session.members.first.memberTotal
            : 0.0;
        return [
          _buildBreakdownRow(
            'Your Items Subtotal',
            '\$${myTotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 6),
          _buildBreakdownRow(
            'Split Delivery & Fees',
            '\$${((_cart.deliveryFee + _cart.serviceFee) / memberCount).toStringAsFixed(2)}',
          ),
        ];
    }
  }

  Widget _buildBreakdownRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
