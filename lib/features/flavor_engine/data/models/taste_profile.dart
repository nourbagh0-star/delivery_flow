import 'package:flutter/material.dart';

enum FlavorNote {
  savory,
  spicy,
  sweet,
  truffleUmami,
  smoky,
  crispy,
  herbalFresh,
  tangy,
}

extension FlavorNoteX on FlavorNote {
  String get label {
    switch (this) {
      case FlavorNote.savory:
        return 'Savory 🥩';
      case FlavorNote.spicy:
        return 'Spicy 🔥';
      case FlavorNote.sweet:
        return 'Sweet 🍯';
      case FlavorNote.truffleUmami:
        return 'Truffle Umami 🍄';
      case FlavorNote.smoky:
        return 'Smoky BBQ 🪵';
      case FlavorNote.crispy:
        return 'Crispy Golden 🍟';
      case FlavorNote.herbalFresh:
        return 'Herbal Fresh 🌿';
      case FlavorNote.tangy:
        return 'Zesty Tangy 🍋';
    }
  }

  String get shortName {
    switch (this) {
      case FlavorNote.savory:
        return 'Savory';
      case FlavorNote.spicy:
        return 'Spicy';
      case FlavorNote.sweet:
        return 'Sweet';
      case FlavorNote.truffleUmami:
        return 'Truffle';
      case FlavorNote.smoky:
        return 'Smoky';
      case FlavorNote.crispy:
        return 'Crispy';
      case FlavorNote.herbalFresh:
        return 'Herbal';
      case FlavorNote.tangy:
        return 'Tangy';
    }
  }
}

enum MealContextTime {
  morningBoost,
  middayFuel,
  dinnerDelight,
  lateNightCravings,
  rainyComfort,
}

extension MealContextTimeX on MealContextTime {
  String get title {
    switch (this) {
      case MealContextTime.morningBoost:
        return 'Morning Energy Boost ☀️';
      case MealContextTime.middayFuel:
        return 'Midday Focus & Fuel 🥗';
      case MealContextTime.dinnerDelight:
        return 'Evening Dinner Delight 🍽️';
      case MealContextTime.lateNightCravings:
        return 'Late Night Cravings 🌙';
      case MealContextTime.rainyComfort:
        return 'Cozy Rainy Comfort 🌧️';
    }
  }

  String get subtitle {
    switch (this) {
      case MealContextTime.morningBoost:
        return 'High-protein breakfasts & freshly brewed sips';
      case MealContextTime.middayFuel:
        return 'Balanced gourmet bowls & speedy artisanal sandwiches';
      case MealContextTime.dinnerDelight:
        return 'Hearty wagyu burgers, woodfired pizzas & sushi rolls';
      case MealContextTime.lateNightCravings:
        return 'Hot cheesy fries, milkshakes & savory indulgence';
      case MealContextTime.rainyComfort:
        return 'Steaming artisan broths, creamy pastas & sweet churros';
    }
  }

  IconData get icon {
    switch (this) {
      case MealContextTime.morningBoost:
        return Icons.wb_sunny_rounded;
      case MealContextTime.middayFuel:
        return Icons.lunch_dining_rounded;
      case MealContextTime.dinnerDelight:
        return Icons.dinner_dining_rounded;
      case MealContextTime.lateNightCravings:
        return Icons.nightlight_round;
      case MealContextTime.rainyComfort:
        return Icons.umbrella_rounded;
    }
  }
}

class DishRecommendation {
  final String id;
  final String name;
  final String restaurantName;
  final String category;
  final String description;
  final double price;
  final double rating;
  final String imageUrl;
  final List<FlavorNote> flavorTags;
  final int matchScorePercent;
  final String recommendationReason;
  final int calories;
  final List<String> containsIngredients;
  final List<String> pairedWithCategories;

  const DishRecommendation({
    required this.id,
    required this.name,
    required this.restaurantName,
    required this.category,
    required this.description,
    required this.price,
    required this.rating,
    required this.imageUrl,
    required this.flavorTags,
    required this.matchScorePercent,
    required this.recommendationReason,
    required this.calories,
    this.containsIngredients = const [],
    this.pairedWithCategories = const [],
  });
}

class QuickReorderItem {
  final String id;
  final String dishId;
  final String name;
  final String restaurantName;
  final double price;
  final String lastOrderedDate;
  final int orderCount;
  final List<String> defaultModifiers;

  const QuickReorderItem({
    required this.id,
    required this.dishId,
    required this.name,
    required this.restaurantName,
    required this.price,
    required this.lastOrderedDate,
    required this.orderCount,
    this.defaultModifiers = const [],
  });
}

class UserTasteProfile {
  final String personaTitle;
  final int spiceTolerance;
  final Set<FlavorNote> preferredFlavors;
  final int totalOrdersAnalyzed;
  final double aiMatchAccuracy;

  const UserTasteProfile({
    this.personaTitle = 'Umami Connoisseur 🍄',
    this.spiceTolerance = 3,
    this.preferredFlavors = const {
      FlavorNote.truffleUmami,
      FlavorNote.savory,
      FlavorNote.crispy,
    },
    this.totalOrdersAnalyzed = 14,
    this.aiMatchAccuracy = 96.4,
  });

  UserTasteProfile copyWith({
    String? personaTitle,
    int? spiceTolerance,
    Set<FlavorNote>? preferredFlavors,
    int? totalOrdersAnalyzed,
    double? aiMatchAccuracy,
  }) {
    return UserTasteProfile(
      personaTitle: personaTitle ?? this.personaTitle,
      spiceTolerance: spiceTolerance ?? this.spiceTolerance,
      preferredFlavors: preferredFlavors ?? this.preferredFlavors,
      totalOrdersAnalyzed: totalOrdersAnalyzed ?? this.totalOrdersAnalyzed,
      aiMatchAccuracy: aiMatchAccuracy ?? this.aiMatchAccuracy,
    );
  }
}
