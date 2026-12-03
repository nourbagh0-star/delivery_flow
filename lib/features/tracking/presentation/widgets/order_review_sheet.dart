import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';

class OrderReviewSheet extends StatefulWidget {
  final DeliveryOrder order;

  const OrderReviewSheet({super.key, required this.order});

  static Future<void> show(
    BuildContext context, {
    required DeliveryOrder order,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => OrderReviewSheet(order: order),
    );
  }

  @override
  State<OrderReviewSheet> createState() => _OrderReviewSheetState();
}

class _OrderReviewSheetState extends State<OrderReviewSheet> {
  int _foodRating = 5;
  int _courierRating = 5;
  final Set<String> _selectedCompliments = {
    'Food was hot 🔥',
    'Super fast delivery ⚡',
  };
  final TextEditingController _feedbackController = TextEditingController();

  final List<String> _compliments = [
    'Food was hot 🔥',
    'Super fast delivery ⚡',
    'Careful packaging 📦',
    'Friendly courier 😊',
    'Followed instructions 🎯',
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _submitReview() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! Your feedback helps us improve.'),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDimensions.space20),
              children: [
                const Center(
                  child: Text(
                    'Rate Your Experience',
                    style: AppTypography.displayMedium,
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    'Order ${widget.order.id} from ${widget.order.restaurantName}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Food Rating Section
                _buildRatingBlock(
                  title: 'How was the food?',
                  subtitle: widget.order.restaurantName,
                  rating: _foodRating,
                  onRatingChanged: (r) => setState(() => _foodRating = r),
                ),

                const Divider(height: 32),

                // Courier Rating Section
                _buildRatingBlock(
                  title: 'How was your delivery partner?',
                  subtitle:
                      '${widget.order.courier.name} (${widget.order.courier.vehicle})',
                  rating: _courierRating,
                  onRatingChanged: (r) => setState(() => _courierRating = r),
                ),

                const SizedBox(height: 20),

                // Compliments Chips
                const Text('What went well?', style: AppTypography.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _compliments.map((comp) {
                    final isSelected = _selectedCompliments.contains(comp);
                    return FilterChip(
                      label: Text(comp),
                      selected: isSelected,
                      selectedColor: AppColors.primaryLight,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedFull,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.borderLight,
                        ),
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedCompliments.add(comp);
                          } else {
                            _selectedCompliments.remove(comp);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                // Optional text feedback
                TextField(
                  controller: _feedbackController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText:
                        'Add a note for the restaurant or driver (optional)...',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                AppButton(
                  label: 'Submit Review',
                  icon: const Icon(Icons.send_rounded, size: 18),
                  onPressed: _submitReview,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBlock({
    required String title,
    required String subtitle,
    required int rating,
    required ValueChanged<int> onRatingChanged,
  }) {
    return Column(
      children: [
        Text(title, style: AppTypography.titleMedium),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final star = index + 1;
            final isFilled = star <= rating;
            return IconButton(
              icon: Icon(
                isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                color: isFilled ? Colors.amber : AppColors.borderLight,
                size: 34,
              ),
              onPressed: () => onRatingChanged(star),
            );
          }),
        ),
      ],
    );
  }
}
