import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/dietary/data/models/dietary_profile.dart';
import 'package:delivery_flow/features/dietary/presentation/controllers/dietary_controller.dart';
import 'package:delivery_flow/features/dietary/presentation/widgets/allergen_preference_sheet.dart';
import 'package:delivery_flow/features/dietary/presentation/widgets/allergen_safety_banner.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    DietaryController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  tearDown(() {
    DietaryController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  group('Week 17: Smart Allergen Safety & Dietary Guardrails Engine', () {
    test('DietaryController manages allergens, tags, and profile updates', () {
      final controller = DietaryController.instance;

      expect(controller.hasGuardrailsActive, isFalse);
      expect(controller.activeAllergens, isEmpty);
      expect(controller.activeDietaryTags, isEmpty);

      // Toggle allergens
      controller.toggleAllergen(AllergenType.dairy);
      controller.toggleAllergen(AllergenType.peanuts);
      expect(controller.hasGuardrailsActive, isTrue);
      expect(controller.activeAllergens.contains(AllergenType.dairy), isTrue);
      expect(controller.activeAllergens.contains(AllergenType.peanuts), isTrue);

      controller.toggleAllergen(AllergenType.dairy);
      expect(controller.activeAllergens.contains(AllergenType.dairy), isFalse);

      // Toggle dietary tags
      controller.toggleDietaryTag(DietaryTag.halal);
      controller.toggleDietaryTag(DietaryTag.vegan);
      expect(controller.activeDietaryTags.contains(DietaryTag.halal), isTrue);
      expect(controller.activeDietaryTags.contains(DietaryTag.vegan), isTrue);

      controller.toggleDietaryTag(DietaryTag.vegan);
      expect(controller.activeDietaryTags.contains(DietaryTag.vegan), isFalse);

      // Profile update and custom notes
      controller.setCustomAllergyNotes('Carry EpiPen for severe reactions');
      expect(
        controller.customAllergyNotes,
        equals('Carry EpiPen for severe reactions'),
      );

      controller.setStrictSanitization(false);
      expect(controller.strictSanitizationNotice, isFalse);

      controller.reset();
      expect(controller.hasGuardrailsActive, isFalse);
      expect(controller.activeAllergens, isEmpty);
      expect(controller.strictSanitizationNotice, isTrue);
    });

    test(
      'DietaryController detects allergen conflicts and assigns correct severity',
      () {
        final controller = DietaryController.instance;
        controller.setAllergens({AllergenType.dairy, AllergenType.gluten});

        const burger = CartItem(
          id: 'item_burger',
          name: 'Truffle & Bacon Wagyu Burger',
          description: 'Brioche bun, double wagyu patties, smoked gouda cheese',
          basePrice: 15.00,
          imageUrl: '',
        );

        final conflict = controller.checkItemConflict(burger);
        expect(conflict, isNotNull);
        expect(conflict!.severity, equals(ConflictSeverity.critical));
        expect(conflict.detectedAllergens.contains(AllergenType.dairy), isTrue);
        expect(
          conflict.detectedAllergens.contains(AllergenType.gluten),
          isTrue,
        );
        expect(conflict.recommendedSubstitutions.isNotEmpty, isTrue);
        expect(conflict.summaryText, contains('Contains'));
      },
    );

    test('DietaryController detects lifestyle dietary tag violations', () {
      final controller = DietaryController.instance;
      controller.setDietaryTags({DietaryTag.halal});

      const porkDish = CartItem(
        id: 'item_bacon_fries',
        name: 'Loaded Bacon Cheddar Fries',
        description: 'Crispy russet fries with smoked bacon bits',
        basePrice: 8.50,
        imageUrl: '',
      );

      final conflict = controller.checkItemConflict(porkDish);
      expect(conflict, isNotNull);
      expect(conflict!.severity, equals(ConflictSeverity.preference));
      expect(conflict.violatedTags.contains(DietaryTag.halal), isTrue);
      expect(conflict.summaryText, contains('Conflicts with Halal'));
      expect(
        conflict.recommendedSubstitutions,
        contains('Substitute with Halal Certified Beef Bacon'),
      );
    });

    test('DietaryController generates automated chef allergy kitchen notes', () {
      final controller = DietaryController.instance;
      controller.setAllergens({AllergenType.peanuts, AllergenType.shellfish});
      controller.setDietaryTags({DietaryTag.halal});
      controller.setCustomAllergyNotes('Very sensitive to cross-contact');

      const shrimpPadThai = CartItem(
        id: 'item_thai',
        name: 'Shrimp Pad Thai',
        description:
            'Rice noodles with fresh tiger shrimp, crushed peanuts, and sprouts',
        basePrice: 14.00,
        imageUrl: '',
      );

      final notes = controller.generateChefAllergyNotes([shrimpPadThai]);
      expect(notes, contains('⚠️ KITCHEN ALLERGY NOTICE'));
      expect(notes, contains('Sanitize preparation surfaces and utensils'));
      expect(notes, contains('Peanuts'));
      expect(notes, contains('Shellfish'));
      expect(notes, contains('Shrimp Pad Thai'));
      expect(notes, contains('Very sensitive to cross-contact'));
    });

    test('DietaryController applies safe substitution to CartController', () {
      final controller = DietaryController.instance;
      final cart = CartController();

      cart.addItem(
        const CartItem(
          id: 'item_burger_sub',
          name: 'Artisan Cheeseburger',
          description: 'Brioche bun, cheddar cheese',
          basePrice: 12.00,
          imageUrl: '',
        ),
      );

      expect(cart.items.first.specialInstructions, isNull);

      final success = controller.applySafeSubstitution(
        'item_burger_sub',
        'Swap with Gluten-Free Bun',
        cartController: cart,
      );

      expect(success, isTrue);
      expect(
        cart.items.first.specialInstructions,
        equals('Swap with Gluten-Free Bun'),
      );

      // Apply secondary substitution
      controller.applySafeSubstitution(
        'item_burger_sub',
        'Omit Cheddar Cheese',
        cartController: cart,
      );
      expect(
        cart.items.first.specialInstructions,
        contains('Swap with Gluten-Free Bun | Omit Cheddar Cheese'),
      );
    });

    testWidgets(
      'AllergenPreferenceSheet renders chips and saves user preferences',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => AllergenPreferenceSheet.show(ctx),
                  child: const Text('Open Sheet'),
                ),
              ),
            ),
          ),
        );

        // Open sheet
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        expect(find.text('Dietary Guardrails'), findsOneWidget);
        expect(find.text('Declared Allergens'), findsOneWidget);
        expect(find.text('Lifestyle & Dietary Tags'), findsOneWidget);

        // Select Dairy and Halal
        final dairyChip = find.text('🥛 Dairy');
        expect(dairyChip, findsOneWidget);
        await tester.tap(dairyChip);
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, -180));
        await tester.pumpAndSettle();

        final halalChip = find.text('🥩 Halal');
        expect(halalChip, findsOneWidget);
        await tester.tap(halalChip);
        await tester.pumpAndSettle();

        // Tap Save
        final saveBtn = find.text('Save Dietary Guardrails');
        expect(saveBtn, findsOneWidget);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(
          DietaryController.instance.activeAllergens.contains(
            AllergenType.dairy,
          ),
          isTrue,
        );
        expect(
          DietaryController.instance.activeDietaryTags.contains(
            DietaryTag.halal,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'AllergenSafetyBanner reflects no guardrails, all-clear, and active conflict states',
      (tester) async {
        final cart = CartController();
        cart.clearCart();
        DietaryController.instance.reset();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(child: AllergenSafetyBanner()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. No guardrails state
        expect(find.text('Dietary & Allergen Guardrails'), findsOneWidget);
        expect(find.text('Setup'), findsOneWidget);

        // 2. All-clear state (Guardrails active but no conflicts with empty cart or non-conflicting dish)
        DietaryController.instance.setAllergens({AllergenType.shellfish});
        cart.addItem(
          const CartItem(
            id: 'fries',
            name: 'Golden Russet Fries',
            description: 'Crispy salted potatoes with rosemary herbs',
            basePrice: 5.00,
            imageUrl: '',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Allergen Safe • 0 Conflicts'), findsOneWidget);

        // 3. Conflict warning state
        DietaryController.instance.setAllergens({AllergenType.dairy});
        cart.addItem(
          const CartItem(
            id: 'cheese_burger',
            name: 'Gouda Bacon Burger',
            description:
                'Double beef patty, aged smoked gouda cheese, brioche bun',
            basePrice: 14.00,
            imageUrl: '',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Allergen Warning'), findsOneWidget);
        expect(find.text('Gouda Bacon Burger'), findsOneWidget);
        expect(find.text('Copy Kitchen Note'), findsOneWidget);
        expect(find.text('1-Tap Safe Substitutions:'), findsOneWidget);

        // Tap substitution chip
        final subChip = find.text('Omit Smoked Gouda / Cheese');
        if (subChip.evaluate().isNotEmpty) {
          await tester.tap(subChip);
          await tester.pumpAndSettle();
          expect(
            cart.items.last.specialInstructions,
            contains('Omit Smoked Gouda / Cheese'),
          );
        }
      },
    );

    testWidgets(
      'CartScreen mounts AllergenSafetyBanner and displays conflicts',
      (tester) async {
        final cart = CartController();
        cart.clearCart();
        cart.addItem(
          const CartItem(
            id: 'cart_item_1',
            name: 'Smoked Gouda Burger',
            description: 'Truffle gouda cheese melt',
            basePrice: 15.00,
            imageUrl: '',
          ),
        );

        DietaryController.instance.setAllergens({AllergenType.dairy});

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CartScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AllergenSafetyBanner), findsOneWidget);
        expect(find.textContaining('Allergen Warning'), findsOneWidget);
        expect(find.text('Smoked Gouda Burger'), findsWidgets);
      },
    );

    testWidgets(
      'CheckoutScreen mounts AllergenSafetyBanner and alerts customer',
      (tester) async {
        final cart = CartController();
        cart.clearCart();
        cart.addItem(
          const CartItem(
            id: 'cart_item_chk',
            name: 'Wagyu Brioche Burger',
            description: 'Brioche bun with cheddar cheese',
            basePrice: 16.00,
            imageUrl: '',
          ),
        );

        DietaryController.instance.setAllergens({AllergenType.gluten});

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CheckoutScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AllergenSafetyBanner), findsOneWidget);
        expect(find.textContaining('Allergen Warning'), findsOneWidget);
      },
    );
  });
}
