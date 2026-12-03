import 'package:flutter/foundation.dart';
import 'package:delivery_flow/features/dietary/data/models/dietary_profile.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';

class DietaryController extends ChangeNotifier {
  static final DietaryController _instance = DietaryController._internal();
  factory DietaryController() => _instance;
  static DietaryController get instance => _instance;

  DietaryController._internal();

  UserDietaryProfile _profile = const UserDietaryProfile();

  UserDietaryProfile get profile => _profile;
  Set<AllergenType> get activeAllergens => _profile.allergens;
  Set<DietaryTag> get activeDietaryTags => _profile.dietaryTags;
  bool get strictSanitizationNotice => _profile.strictSanitizationNotice;
  String? get customAllergyNotes => _profile.customAllergyNotes;

  bool get hasGuardrailsActive =>
      _profile.allergens.isNotEmpty || _profile.dietaryTags.isNotEmpty;

  void toggleAllergen(AllergenType allergen) {
    final updated = Set<AllergenType>.from(_profile.allergens);
    if (updated.contains(allergen)) {
      updated.remove(allergen);
    } else {
      updated.add(allergen);
    }
    _profile = _profile.copyWith(allergens: updated);
    notifyListeners();
  }

  void setAllergens(Set<AllergenType> allergens) {
    _profile = _profile.copyWith(allergens: Set<AllergenType>.from(allergens));
    notifyListeners();
  }

  void toggleDietaryTag(DietaryTag tag) {
    final updated = Set<DietaryTag>.from(_profile.dietaryTags);
    if (updated.contains(tag)) {
      updated.remove(tag);
    } else {
      updated.add(tag);
    }
    _profile = _profile.copyWith(dietaryTags: updated);
    notifyListeners();
  }

  void setDietaryTags(Set<DietaryTag> tags) {
    _profile = _profile.copyWith(dietaryTags: Set<DietaryTag>.from(tags));
    notifyListeners();
  }

  void setStrictSanitization(bool value) {
    _profile = _profile.copyWith(strictSanitizationNotice: value);
    notifyListeners();
  }

  void setCustomAllergyNotes(String? notes) {
    _profile = _profile.copyWith(customAllergyNotes: notes);
    notifyListeners();
  }

  void updateProfile(UserDietaryProfile newProfile) {
    _profile = newProfile;
    notifyListeners();
  }

  void reset() {
    _profile = const UserDietaryProfile();
    notifyListeners();
  }

  bool _matchesKeyword(String text, String keyword) {
    final pattern = RegExp(
      r'\b' + RegExp.escape(keyword) + r'\b',
      caseSensitive: false,
    );
    return pattern.hasMatch(text);
  }

  DietaryConflict? checkItemConflict(CartItem item) {
    if (!hasGuardrailsActive) return null;

    final fullText = [
      item.name,
      item.description,
      ...item.selectedModifiers.map((m) => m.name),
    ].join(' ').toLowerCase();

    final detectedAllergens = <AllergenType>[];
    for (final allergen in _profile.allergens) {
      final matches = allergen.keywords.any(
        (kw) => _matchesKeyword(fullText, kw),
      );
      if (matches) {
        detectedAllergens.add(allergen);
      }
    }

    final violatedTags = <DietaryTag>[];
    for (final tag in _profile.dietaryTags) {
      final matches = tag.violatingKeywords.any(
        (kw) => _matchesKeyword(fullText, kw),
      );
      if (matches) {
        violatedTags.add(tag);
      }
    }

    if (detectedAllergens.isEmpty && violatedTags.isEmpty) {
      return null;
    }

    final severity = detectedAllergens.isNotEmpty
        ? ConflictSeverity.critical
        : ConflictSeverity.preference;

    final substitutions = <String>{};
    for (final allergen in detectedAllergens) {
      substitutions.addAll(allergen.substitutions);
    }
    for (final tag in violatedTags) {
      substitutions.addAll(tag.substitutions);
    }

    // Suggested chef note
    final details = <String>[];
    if (detectedAllergens.isNotEmpty) {
      details.add(
        'Allergy: Contains ${detectedAllergens.map((a) => a.label).join(", ")}',
      );
    }
    if (violatedTags.isNotEmpty) {
      details.add(
        'Dietary: Conflicts with ${violatedTags.map((t) => t.label).join(", ")}',
      );
    }

    final topSub = substitutions.isNotEmpty
        ? substitutions.first
        : 'Omit allergen ingredients';
    final suggestedNote = '${details.join(". ")}. Recommendation: $topSub.';

    return DietaryConflict(
      itemId: item.id,
      itemName: item.name,
      detectedAllergens: detectedAllergens,
      violatedTags: violatedTags,
      severity: severity,
      recommendedSubstitutions: substitutions.toList(),
      suggestedChefNote: suggestedNote,
    );
  }

  List<DietaryConflict> checkCartConflicts(List<CartItem> items) {
    if (!hasGuardrailsActive) return const [];
    final conflicts = <DietaryConflict>[];
    for (final item in items) {
      final conflict = checkItemConflict(item);
      if (conflict != null) {
        conflicts.add(conflict);
      }
    }
    return conflicts;
  }

  bool hasCartConflicts(List<CartItem> items) =>
      checkCartConflicts(items).isNotEmpty;

  String generateChefAllergyNotes(List<CartItem> items) {
    final conflicts = checkCartConflicts(items);
    if (conflicts.isEmpty && activeAllergens.isEmpty) return '';

    final buffer = StringBuffer();
    if (_profile.strictSanitizationNotice) {
      buffer.writeln(
        '⚠️ KITCHEN ALLERGY NOTICE: Sanitize preparation surfaces and utensils.',
      );
    }

    if (activeAllergens.isNotEmpty) {
      buffer.writeln(
        'Customer declared severe allergies: ${activeAllergens.map((a) => a.label).join(", ")}.',
      );
    }

    if (activeDietaryTags.isNotEmpty) {
      buffer.writeln(
        'Lifestyle Dietary Preferences: ${activeDietaryTags.map((t) => t.label).join(", ")}.',
      );
    }

    for (final conflict in conflicts) {
      buffer.writeln('• ${conflict.itemName}: ${conflict.suggestedChefNote}');
    }

    if (_profile.customAllergyNotes != null &&
        _profile.customAllergyNotes!.trim().isNotEmpty) {
      buffer.writeln('Customer Note: ${_profile.customAllergyNotes!.trim()}');
    }

    return buffer.toString().trim();
  }

  bool applySafeSubstitution(
    String itemId,
    String substitution, {
    CartController? cartController,
  }) {
    final cart = cartController ?? CartController();
    final index = cart.items.indexWhere((i) => i.id == itemId);
    if (index == -1) return false;

    final currentInstructions = cart.items[index].specialInstructions;
    String newInstructions;
    if (currentInstructions == null || currentInstructions.trim().isEmpty) {
      newInstructions = substitution;
    } else if (!currentInstructions.contains(substitution)) {
      newInstructions = '$currentInstructions | $substitution';
    } else {
      newInstructions = currentInstructions;
    }

    cart.updateSpecialInstructions(index, newInstructions);
    return true;
  }
}
