import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';

enum AllergenType {
  dairy,
  gluten,
  peanuts,
  treeNuts,
  shellfish,
  soy,
  eggs,
  sesame,
}

extension AllergenTypeX on AllergenType {
  String get label {
    switch (this) {
      case AllergenType.dairy:
        return 'Dairy';
      case AllergenType.gluten:
        return 'Gluten';
      case AllergenType.peanuts:
        return 'Peanuts';
      case AllergenType.treeNuts:
        return 'Tree Nuts';
      case AllergenType.shellfish:
        return 'Shellfish';
      case AllergenType.soy:
        return 'Soy';
      case AllergenType.eggs:
        return 'Eggs';
      case AllergenType.sesame:
        return 'Sesame';
    }
  }

  String get emoji {
    switch (this) {
      case AllergenType.dairy:
        return '🥛';
      case AllergenType.gluten:
        return '🌾';
      case AllergenType.peanuts:
        return '🥜';
      case AllergenType.treeNuts:
        return '🌰';
      case AllergenType.shellfish:
        return '🦐';
      case AllergenType.soy:
        return '🫘';
      case AllergenType.eggs:
        return '🥚';
      case AllergenType.sesame:
        return '🥯';
    }
  }

  String get chipText => '$emoji $label';

  List<String> get keywords {
    switch (this) {
      case AllergenType.dairy:
        return [
          'cheese',
          'gouda',
          'cheddar',
          'parmesan',
          'mozzarella',
          'milk',
          'cream',
          'butter',
          'mayo',
          'yogurt',
          'dairy',
          'brie',
          'ricotta',
        ];
      case AllergenType.gluten:
        return [
          'brioche',
          'bun',
          'wheat',
          'bread',
          'flour',
          'gluten',
          'pasta',
          'crust',
          'batter',
          'crouton',
        ];
      case AllergenType.peanuts:
        return ['peanut', 'peanuts', 'satay', 'groundnut', 'peanut butter'];
      case AllergenType.treeNuts:
        return [
          'almond',
          'walnut',
          'cashew',
          'pecan',
          'hazelnut',
          'pistachio',
          'macadamia',
          'tree nut',
        ];
      case AllergenType.shellfish:
        return [
          'shrimp',
          'prawn',
          'crab',
          'lobster',
          'clam',
          'mussel',
          'oyster',
          'scallop',
          'shellfish',
        ];
      case AllergenType.soy:
        return [
          'soy',
          'tofu',
          'edamame',
          'soy sauce',
          'tamari',
          'miso',
          'tempeh',
        ];
      case AllergenType.eggs:
        return [
          'egg',
          'eggs',
          'mayo',
          'mayonnaise',
          'aioli',
          'meringue',
          'custard',
        ];
      case AllergenType.sesame:
        return ['sesame', 'tahini', 'sesame oil', 'sesame seed'];
    }
  }

  List<String> get substitutions {
    switch (this) {
      case AllergenType.dairy:
        return [
          'Swap with Dairy-Free Vegan Cheese',
          'Omit Smoked Gouda / Cheese',
          'Sub with Oat/Almond Crema',
        ];
      case AllergenType.gluten:
        return [
          'Swap with Gluten-Free Bun',
          'Lettuce Wrap (No Bun)',
          'Gluten-Free Rice Noodles',
        ];
      case AllergenType.peanuts:
      case AllergenType.treeNuts:
        return [
          'Omit Nuts & Peanuts completely',
          'Swap with Toasted Sunflower Seeds',
        ];
      case AllergenType.shellfish:
        return [
          'Swap with Grilled Chicken Breast',
          'Substitute with Crispy Tofu',
        ];
      case AllergenType.soy:
        return [
          'Swap with Coconut Aminos (Soy-Free)',
          'Omit Edamame / Soy sauce',
        ];
      case AllergenType.eggs:
        return ['Omit Mayo / Aioli', 'Swap with Vegan Egg-Free Mayo'];
      case AllergenType.sesame:
        return [
          'No Sesame seeds on bun/dish',
          'Omit Tahini / Sesame oil dressing',
        ];
    }
  }
}

enum DietaryTag {
  halal,
  vegetarian,
  vegan,
  glutenFree,
  dairyFree,
  lowCarb,
  keto,
}

extension DietaryTagX on DietaryTag {
  String get label {
    switch (this) {
      case DietaryTag.halal:
        return 'Halal';
      case DietaryTag.vegetarian:
        return 'Vegetarian';
      case DietaryTag.vegan:
        return 'Vegan';
      case DietaryTag.glutenFree:
        return 'Gluten-Free';
      case DietaryTag.dairyFree:
        return 'Dairy-Free';
      case DietaryTag.lowCarb:
        return 'Low Carb';
      case DietaryTag.keto:
        return 'Keto';
    }
  }

  String get emoji {
    switch (this) {
      case DietaryTag.halal:
        return '🥩';
      case DietaryTag.vegetarian:
        return '🥗';
      case DietaryTag.vegan:
        return '🌱';
      case DietaryTag.glutenFree:
        return '🌾';
      case DietaryTag.dairyFree:
        return '🥛';
      case DietaryTag.lowCarb:
        return '🥑';
      case DietaryTag.keto:
        return '🥓';
    }
  }

  String get chipText => '$emoji $label';

  List<String> get violatingKeywords {
    switch (this) {
      case DietaryTag.halal:
        return [
          'pork',
          'bacon',
          'ham',
          'prosciutto',
          'pancetta',
          'pepperoni',
          'lard',
          'pork belly',
          'gelatin',
          'wine',
          'alcohol',
          'beer',
          'bourbon',
          'rum',
        ];
      case DietaryTag.vegetarian:
        return [
          'beef',
          'wagyu',
          'bacon',
          'pork',
          'chicken',
          'turkey',
          'lamb',
          'patty',
          'patties',
          'steak',
          'meat',
          'pepperoni',
          'prosciutto',
          'shrimp',
          'prawn',
          'crab',
          'lobster',
          'salmon',
          'tuna',
          'fish',
          'seafood',
          'clam',
          'anchovy',
        ];
      case DietaryTag.vegan:
        return [
          'beef',
          'wagyu',
          'bacon',
          'pork',
          'chicken',
          'turkey',
          'lamb',
          'patty',
          'patties',
          'steak',
          'meat',
          'pepperoni',
          'prosciutto',
          'shrimp',
          'prawn',
          'crab',
          'lobster',
          'salmon',
          'tuna',
          'fish',
          'seafood',
          'cheese',
          'gouda',
          'cheddar',
          'parmesan',
          'milk',
          'cream',
          'butter',
          'dairy',
          'yogurt',
          'egg',
          'eggs',
          'mayo',
          'aioli',
          'honey',
        ];
      case DietaryTag.dairyFree:
        return AllergenType.dairy.keywords;
      case DietaryTag.glutenFree:
        return AllergenType.gluten.keywords;
      case DietaryTag.lowCarb:
      case DietaryTag.keto:
        return [
          'bun',
          'bread',
          'brioche',
          'pasta',
          'fries',
          'potato',
          'potatoes',
          'rice',
          'sugar',
          'noodle',
          'noodles',
          'crust',
          'flour',
        ];
    }
  }

  List<String> get substitutions {
    switch (this) {
      case DietaryTag.halal:
        return [
          'Substitute with Halal Certified Beef Bacon',
          'Omit Pork/Bacon from dish',
        ];
      case DietaryTag.vegetarian:
        return [
          'Swap patty for Beyond Meat / Plant patty',
          'Omit meat and bacon',
        ];
      case DietaryTag.vegan:
        return [
          'Make 100% Vegan (Plant patty + Dairy-free cheese)',
          'Omit cheese, mayo, and meat',
        ];
      case DietaryTag.dairyFree:
        return AllergenType.dairy.substitutions;
      case DietaryTag.glutenFree:
        return AllergenType.gluten.substitutions;
      case DietaryTag.lowCarb:
      case DietaryTag.keto:
        return [
          'Wrap burger in crisp lettuce (No Bun)',
          'Substitute fries with steamed greens or garden salad',
        ];
    }
  }
}

enum ConflictSeverity {
  critical, // Direct match with a declared allergy (e.g. Peanuts, Dairy)
  preference, // Mismatch with a lifestyle preference (e.g. Vegan, Halal)
}

class DietaryConflict {
  final String itemId;
  final String itemName;
  final List<AllergenType> detectedAllergens;
  final List<DietaryTag> violatedTags;
  final ConflictSeverity severity;
  final List<String> recommendedSubstitutions;
  final String suggestedChefNote;

  const DietaryConflict({
    required this.itemId,
    required this.itemName,
    required this.detectedAllergens,
    required this.violatedTags,
    required this.severity,
    required this.recommendedSubstitutions,
    required this.suggestedChefNote,
  });

  String get summaryText {
    final names = detectedAllergens.map((a) => a.label).toList();
    if (names.isNotEmpty) {
      return 'Contains ${names.join(", ")}';
    }
    return 'Conflicts with ${violatedTags.map((t) => t.label).join(", ")}';
  }

  Color get badgeColor => severity == ConflictSeverity.critical
      ? AppColors.statusError
      : const Color(0xFFFFA000);
}

class UserDietaryProfile {
  final Set<AllergenType> allergens;
  final Set<DietaryTag> dietaryTags;
  final bool strictSanitizationNotice;
  final String? customAllergyNotes;

  const UserDietaryProfile({
    this.allergens = const {},
    this.dietaryTags = const {},
    this.strictSanitizationNotice = true,
    this.customAllergyNotes,
  });

  UserDietaryProfile copyWith({
    Set<AllergenType>? allergens,
    Set<DietaryTag>? dietaryTags,
    bool? strictSanitizationNotice,
    String? customAllergyNotes,
  }) {
    return UserDietaryProfile(
      allergens: allergens ?? this.allergens,
      dietaryTags: dietaryTags ?? this.dietaryTags,
      strictSanitizationNotice:
          strictSanitizationNotice ?? this.strictSanitizationNotice,
      customAllergyNotes: customAllergyNotes ?? this.customAllergyNotes,
    );
  }
}
