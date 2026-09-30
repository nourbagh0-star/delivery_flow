class MealSubscriptionPlan {
  final String id;
  final String title;
  final String restaurantName;
  final String description;
  final List<String> daysOfWeek;
  final String timeSlot;
  final double pricePerDelivery;
  final int savingsPercent;
  final bool isActive;
  final DateTime nextDeliveryDate;
  final String emoji;

  const MealSubscriptionPlan({
    required this.id,
    required this.title,
    required this.restaurantName,
    required this.description,
    required this.daysOfWeek,
    required this.timeSlot,
    required this.pricePerDelivery,
    this.savingsPercent = 15,
    this.isActive = true,
    required this.nextDeliveryDate,
    required this.emoji,
  });

  MealSubscriptionPlan copyWith({
    String? id,
    String? title,
    String? restaurantName,
    String? description,
    List<String>? daysOfWeek,
    String? timeSlot,
    double? pricePerDelivery,
    int? savingsPercent,
    bool? isActive,
    DateTime? nextDeliveryDate,
    String? emoji,
  }) {
    return MealSubscriptionPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      restaurantName: restaurantName ?? this.restaurantName,
      description: description ?? this.description,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      timeSlot: timeSlot ?? this.timeSlot,
      pricePerDelivery: pricePerDelivery ?? this.pricePerDelivery,
      savingsPercent: savingsPercent ?? this.savingsPercent,
      isActive: isActive ?? this.isActive,
      nextDeliveryDate: nextDeliveryDate ?? this.nextDeliveryDate,
      emoji: emoji ?? this.emoji,
    );
  }
}
