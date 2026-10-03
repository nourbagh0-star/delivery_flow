import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import 'package:delivery_flow/features/explore/presentation/screens/explore_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_flow/features/dietary/data/models/dietary_profile.dart';
import 'package:delivery_flow/features/dietary/presentation/controllers/dietary_controller.dart';
import 'package:delivery_flow/features/flavor_engine/data/models/taste_profile.dart';
import 'package:delivery_flow/features/flavor_engine/presentation/controllers/flavor_engine_controller.dart';
import 'package:delivery_flow/features/flavor_engine/presentation/widgets/smart_pairing_carousel.dart';
import 'package:delivery_flow/features/flavor_engine/presentation/widgets/quick_reorder_strip.dart';
import 'package:delivery_flow/features/flavor_engine/presentation/widgets/contextual_time_banner.dart';
import 'package:delivery_flow/features/flavor_engine/presentation/widgets/taste_profile_modal.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    FlavorEngineController.instance.reset();
    DietaryController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  tearDown(() {
    FlavorEngineController.instance.reset();
    DietaryController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  group('Week 20: AI Smart Dish Recommender & Dynamic Taste Profile ("Personalized Flavor Engine")', () {
    test('FlavorEngineController initializes taste profile, catalog, and context state', () {
      final controller = FlavorEngineController.instance;

      expect(controller.tasteProfile.personaTitle, equals('Umami Connoisseur 🍄'));
      expect(controller.tasteProfile.spiceTolerance, equals(3));
      expect(controller.tasteProfile.preferredFlavors.contains(FlavorNote.truffleUmami), isTrue);
      expect(controller.currentContextTime, equals(MealContextTime.dinnerDelight));
      expect(controller.allCatalogDishes.isNotEmpty, isTrue);
      expect(controller.reorderItems.length, equals(3));

      // Update spice tolerance
      controller.setSpiceTolerance(5);
      expect(controller.tasteProfile.spiceTolerance, equals(5));

      // Toggle flavor notes
      controller.toggleFlavorPreference(FlavorNote.spicy);
      expect(controller.tasteProfile.preferredFlavors.contains(FlavorNote.spicy), isTrue);

      // Change meal context
      controller.setContextTime(MealContextTime.lateNightCravings);
      expect(controller.currentContextTime, equals(MealContextTime.lateNightCravings));

      // Reset
      controller.reset();
      expect(controller.tasteProfile.spiceTolerance, equals(3));
      expect(controller.currentContextTime, equals(MealContextTime.dinnerDelight));
    });

    test('FlavorEngineController dynamically pairs complementary items with cart and excludes cart duplicates', () {
      final controller = FlavorEngineController.instance;
      final cart = CartController();

      // Initially empty cart -> returns all sorted catalog dishes
      final initialPairings = controller.getPairingsForCart(cart.items);
      expect(initialPairings.first.id, equals('dish_fries'));
      expect(initialPairings.first.matchScorePercent, equals(98));

      // Add truffle fries to cart
      controller.addRecommendationToCart(initialPairings.first, cartController: cart);
      expect(cart.items.length, equals(1));
      expect(cart.items.first.name, equals('Parmesan Herb Truffle Fries'));

      // New pairings should exclude the truffle fries already in cart
      final updatedPairings = controller.getPairingsForCart(cart.items);
      expect(updatedPairings.any((d) => d.id == 'dish_fries'), isFalse);
      expect(updatedPairings.first.id, equals('dish_churros'));
    });

    test('FlavorEngineController strictly filters recommendations against active dietary allergen guardrails', () {
      final controller = FlavorEngineController.instance;
      final cart = CartController();

      // Activate severe dairy allergy in DietaryController
      DietaryController.instance.toggleAllergen(AllergenType.dairy);
      expect(DietaryController.instance.activeAllergens.contains(AllergenType.dairy), isTrue);

      // Recommendations should now omit dairy items (Truffle Fries with parmesan/dairy butter, Vanilla Shake)
      final safePairings = controller.getPairingsForCart(cart.items);
      expect(safePairings.any((d) => d.id == 'dish_fries'), isFalse);
      expect(safePairings.any((d) => d.id == 'dish_shake'), isFalse);

      // Sparkling blood orange should be present (dairy-free)
      expect(safePairings.any((d) => d.id == 'dish_soda'), isTrue);
    });

    test('FlavorEngineController adds 1-tap quick reorder items into cart with default modifiers', () {
      final controller = FlavorEngineController.instance;
      final cart = CartController();

      final reorderItem = controller.reorderItems.first;
      controller.addReorderItemToCart(reorderItem, cartController: cart);

      expect(cart.items.length, equals(1));
      expect(cart.items.first.name, equals('Truffle & Bacon Wagyu Burger'));
      expect(cart.items.first.selectedModifiers.length, equals(2));
      expect(cart.items.first.selectedModifiers.first.name, equals('Smoked Gouda'));
    });

    testWidgets('SmartPairingCarousel renders AI recommendations and adds item to basket', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: SmartPairingCarousel(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Smart Meal Pairings'), findsOneWidget);
      expect(find.text('AI Curated ✨'), findsOneWidget);
      expect(find.text('98% Match'), findsOneWidget);
      expect(find.text('Parmesan Herb Truffle Fries'), findsOneWidget);

      // Tap + Add on first item
      await tester.tap(find.text('+ Add').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(CartController().items.length, equals(1));
      expect(CartController().items.first.name, equals('Parmesan Herb Truffle Fries'));
    });

    testWidgets('QuickReorderStrip renders previous favorite meals and supports 1-tap reorder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: QuickReorderStrip(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order Again'), findsOneWidget);
      expect(find.text('Ordered 4x'), findsOneWidget);
      expect(find.text('Truffle & Bacon Wagyu Burger'), findsOneWidget);

      // Tap Reorder button
      await tester.tap(find.text('Reorder').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(CartController().items.length, equals(1));
      expect(CartController().items.first.name, equals('Truffle & Bacon Wagyu Burger'));
    });

    testWidgets('ContextualTimeBanner renders current meal time and allows switching context', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: ContextualTimeBanner(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Evening Dinner Delight 🍽️'), findsOneWidget);

      // Tap tune icon to switch context
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Late Night Cravings 🌙'), findsOneWidget);

      // Select Late Night Cravings
      await tester.tap(find.text('Late Night Cravings 🌙'));
      await tester.pumpAndSettle();

      expect(FlavorEngineController.instance.currentContextTime, equals(MealContextTime.lateNightCravings));
      expect(find.text('Late Night Cravings 🌙'), findsOneWidget);
    });

    testWidgets('TasteProfileModal displays persona, spice slider, and flavor chips', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => TasteProfileModal.show(ctx),
                  child: const Text('Open Modal'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      expect(find.text('AI Taste Profile'), findsOneWidget);
      expect(find.text('Umami Connoisseur 🍄'), findsOneWidget);
      expect(find.text('Spice Tolerance'), findsOneWidget);
      expect(find.text('Preferred Flavor Notes'), findsOneWidget);
      expect(find.text('Truffle Umami 🍄'), findsOneWidget);

      // Tap Done button
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.byType(TasteProfileModal), findsNothing);
    });

    testWidgets('CartScreen mounts SmartPairingCarousel when items are present', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Add sample item to cart so cart screen is not empty
      CartController().addItem(
        const CartItem(
          id: 'dish_burger',
          name: 'Truffle Burger',
          description: 'Delicious burger',
          basePrice: 15.0,
          imageUrl: 'assets/images/burger.png',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const CartScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SmartPairingCarousel), findsOneWidget);
      expect(find.text('Smart Meal Pairings'), findsOneWidget);
    });

    testWidgets('ExploreScreen mounts ContextualTimeBanner and QuickReorderStrip in feed', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ExploreScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ContextualTimeBanner), findsOneWidget);
      expect(find.byType(QuickReorderStrip), findsOneWidget);
    });

    testWidgets('ProfileScreen renders AI Taste Profile tile and launches TasteProfileModal', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AI Taste Profile & Flavor Persona'), findsOneWidget);

      // Tap setting tile
      await tester.tap(find.text('AI Taste Profile & Flavor Persona'));
      await tester.pumpAndSettle();

      expect(find.byType(TasteProfileModal), findsOneWidget);
      expect(find.text('Umami Connoisseur 🍄'), findsOneWidget);
    });
  });
}
