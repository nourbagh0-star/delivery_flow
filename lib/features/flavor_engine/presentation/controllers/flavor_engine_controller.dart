import 'package:flutter/foundation.dart';
import '../../data/models/taste_profile.dart';
import '../../../cart/data/models/cart_item.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../dietary/presentation/controllers/dietary_controller.dart';
import '../../../dietary/data/models/dietary_profile.dart';

class FlavorEngineController extends ChangeNotifier {
  static final FlavorEngineController _instance = FlavorEngineController._internal();
  factory FlavorEngineController() => _instance;
  static FlavorEngineController get instance => _instance;

  FlavorEngineController._internal() {
    _initCatalog();
  }

  UserTasteProfile _tasteProfile = const UserTasteProfile();
  MealContextTime _currentContextTime = MealContextTime.dinnerDelight;
  final List<DishRecommendation> _allCatalogDishes = [];
  final List<QuickReorderItem> _reorderItems = [];

  UserTasteProfile get tasteProfile => _tasteProfile;
  MealContextTime get currentContextTime => _currentContextTime;
  List<DishRecommendation> get allCatalogDishes => List.unmodifiable(_allCatalogDishes);
  List<QuickReorderItem> get reorderItems => List.unmodifiable(_reorderItems);

  void _initCatalog() {
    _allCatalogDishes.clear();
    _allCatalogDishes.addAll([
      const DishRecommendation(
        id: 'dish_fries',
        name: 'Parmesan Herb Truffle Fries',
        restaurantName: 'Artisan Burger Co.',
        category: 'Sides',
        description: 'Crispy russet fries tossed in black truffle butter & aged parmesan',
        price: 7.00,
        rating: 4.9,
        imageUrl: 'assets/images/fries.png',
        flavorTags: [FlavorNote.truffleUmami, FlavorNote.crispy, FlavorNote.savory],
        matchScorePercent: 98,
        recommendationReason: 'Top Pairing: 86% of customers pair with Wagyu Burgers ✨',
        calories: 380,
        containsIngredients: ['potato', 'truffle butter', 'parmesan', 'dairy'],
        pairedWithCategories: ['Burgers', 'Sandwiches'],
      ),
      const DishRecommendation(
        id: 'dish_soda',
        name: 'Organic Sparkling Blood Orange',
        restaurantName: 'Artisan Burger Co.',
        category: 'Beverages',
        description: 'Cold-pressed Sicilian blood orange with crisp sparkling water',
        price: 4.25,
        rating: 4.8,
        imageUrl: 'assets/images/soda.png',
        flavorTags: [FlavorNote.tangy, FlavorNote.sweet],
        matchScorePercent: 95,
        recommendationReason: 'Zesty citrus cuts rich savoriness for a balanced meal 🍊',
        calories: 90,
        containsIngredients: ['blood orange', 'sparkling water'],
        pairedWithCategories: ['Burgers', 'Pizza', 'Healthy'],
      ),
      const DishRecommendation(
        id: 'dish_churros',
        name: 'Warm Salted Caramel Churros',
        restaurantName: 'Trattoria Bella Napoli',
        category: 'Desserts',
        description: 'Crispy golden loops tossed in cinnamon sugar with dulce de leche dip',
        price: 6.50,
        rating: 4.9,
        imageUrl: 'assets/images/churros.png',
        flavorTags: [FlavorNote.sweet, FlavorNote.crispy],
        matchScorePercent: 96,
        recommendationReason: 'Sweet tooth match based on your dessert ratings 🍯',
        calories: 420,
        containsIngredients: ['wheat', 'gluten', 'dairy', 'caramel', 'sugar'],
        pairedWithCategories: ['Burgers', 'Pizza', 'Sushi'],
      ),
      const DishRecommendation(
        id: 'dish_wings',
        name: 'Crispy Garlic Parmesan Wings',
        restaurantName: 'Artisan Burger Co.',
        category: 'Sides',
        description: 'Jumbo wings glazed in garlic herb butter & grated parmesan',
        price: 10.50,
        rating: 4.8,
        imageUrl: 'assets/images/wings.png',
        flavorTags: [FlavorNote.savory, FlavorNote.crispy],
        matchScorePercent: 93,
        recommendationReason: 'High-protein side matched with your savory persona 🍗',
        calories: 540,
        containsIngredients: ['chicken', 'garlic', 'dairy'],
        pairedWithCategories: ['Burgers', 'Pizza'],
      ),
      const DishRecommendation(
        id: 'dish_shake',
        name: 'Madagascar Vanilla Shake',
        restaurantName: 'Artisan Burger Co.',
        category: 'Beverages',
        description: 'Spun whole milk ice cream with real bourbon vanilla bean',
        price: 5.75,
        rating: 4.9,
        imageUrl: 'assets/images/shake.png',
        flavorTags: [FlavorNote.sweet],
        matchScorePercent: 94,
        recommendationReason: 'Late-night comfort pairing for wagyu burgers 🥛',
        calories: 480,
        containsIngredients: ['milk', 'dairy', 'ice cream'],
        pairedWithCategories: ['Burgers'],
      ),
      const DishRecommendation(
        id: 'dish_salad_side',
        name: 'Organic Petite Arugula Salad',
        restaurantName: 'Green Bowl Salad Co.',
        category: 'Sides',
        description: 'Baby wild arugula, shaved parmesan, lemon vinaigrette',
        price: 5.50,
        rating: 4.7,
        imageUrl: 'assets/images/salad.png',
        flavorTags: [FlavorNote.herbalFresh, FlavorNote.tangy],
        matchScorePercent: 91,
        recommendationReason: 'Fresh herbal greens to complement heavy mains 🥗',
        calories: 140,
        containsIngredients: ['arugula', 'olive oil', 'lemon', 'dairy'],
        pairedWithCategories: ['Pizza', 'Burgers'],
      ),
    ]);

    _reorderItems.clear();
    _reorderItems.addAll([
      const QuickReorderItem(
        id: 'reorder_1',
        dishId: 'dish_burger',
        name: 'Truffle & Bacon Wagyu Burger',
        restaurantName: 'Artisan Burger Co.',
        price: 16.50,
        lastOrderedDate: '3 days ago',
        orderCount: 4,
        defaultModifiers: ['Smoked Gouda', 'Truffle Mayo'],
      ),
      const QuickReorderItem(
        id: 'reorder_2',
        dishId: 'dish_pizza',
        name: 'Woodfired Margherita DOC',
        restaurantName: 'Trattoria Bella Napoli',
        price: 14.00,
        lastOrderedDate: 'Last Friday',
        orderCount: 3,
        defaultModifiers: ['Extra Basil'],
      ),
      const QuickReorderItem(
        id: 'reorder_3',
        dishId: 'dish_sushi',
        name: 'Dragon Roll & Spicy Salmon Combo',
        restaurantName: 'Tokyo Ramen & Sushi Bar',
        price: 19.50,
        lastOrderedDate: '2 weeks ago',
        orderCount: 2,
        defaultModifiers: ['Spicy Mayo'],
      ),
    ]);
  }

  void setContextTime(MealContextTime time) {
    if (_currentContextTime != time) {
      _currentContextTime = time;
      notifyListeners();
    }
  }

  void toggleFlavorPreference(FlavorNote flavor) {
    final updated = Set<FlavorNote>.from(_tasteProfile.preferredFlavors);
    if (updated.contains(flavor)) {
      if (updated.length > 1) {
        updated.remove(flavor);
      }
    } else {
      updated.add(flavor);
    }
    _tasteProfile = _tasteProfile.copyWith(preferredFlavors: updated);
    notifyListeners();
  }

  void setSpiceTolerance(int level) {
    _tasteProfile = _tasteProfile.copyWith(spiceTolerance: level.clamp(1, 5));
    notifyListeners();
  }

  bool _isDishSafeFromAllergens(DishRecommendation dish) {
    final activeAllergens = DietaryController.instance.activeAllergens;
    if (activeAllergens.isEmpty) return true;

    for (final allergen in activeAllergens) {
      for (final kw in allergen.keywords) {
        final lowerKw = kw.toLowerCase();
        final matchesIng = dish.containsIngredients.any((ing) => ing.toLowerCase().contains(lowerKw));
        final matchesDesc = dish.description.toLowerCase().contains(lowerKw);
        final matchesName = dish.name.toLowerCase().contains(lowerKw);
        if (matchesIng || matchesDesc || matchesName) {
          return false;
        }
      }
    }
    return true;
  }

  List<DishRecommendation> getPairingsForCart(List<CartItem> cartItems) {
    if (cartItems.isEmpty) {
      return getRecommendationsForCurrentContext();
    }

    final cartItemNames = cartItems.map((c) => c.name.toLowerCase()).toSet();
    final cartItemIds = cartItems.map((c) => c.id.toLowerCase()).toSet();

    return _allCatalogDishes.where((dish) {
      // 1. Check if item is already in cart
      if (cartItemNames.contains(dish.name.toLowerCase()) ||
          cartItemIds.contains(dish.id.toLowerCase())) {
        return false;
      }

      // 2. Filter out active allergen conflicts
      if (!_isDishSafeFromAllergens(dish)) {
        return false;
      }

      return true;
    }).toList()
      ..sort((a, b) => b.matchScorePercent.compareTo(a.matchScorePercent));
  }

  List<DishRecommendation> getRecommendationsForCurrentContext() {
    return _allCatalogDishes.where((dish) {
      return _isDishSafeFromAllergens(dish);
    }).toList()
      ..sort((a, b) => b.matchScorePercent.compareTo(a.matchScorePercent));
  }

  void addRecommendationToCart(DishRecommendation dish, {CartController? cartController}) {
    final cart = cartController ?? CartController();
    cart.addItem(
      CartItem(
        id: dish.id,
        name: dish.name,
        description: dish.description,
        basePrice: dish.price,
        imageUrl: dish.imageUrl,
        quantity: 1,
      ),
    );
    notifyListeners();
  }

  void addReorderItemToCart(QuickReorderItem item, {CartController? cartController}) {
    final cart = cartController ?? CartController();
    cart.addItem(
      CartItem(
        id: item.dishId,
        name: item.name,
        description: 'Quick reorder favorite from ${item.restaurantName}',
        basePrice: item.price,
        imageUrl: 'assets/images/reorder_${item.dishId}.png',
        quantity: 1,
        selectedModifiers: item.defaultModifiers
            .map((m) => CartModifier(id: m.toLowerCase(), name: m, price: 0.0))
            .toList(),
      ),
    );
    notifyListeners();
  }

  void reset() {
    _tasteProfile = const UserTasteProfile();
    _currentContextTime = MealContextTime.dinnerDelight;
    _initCatalog();
    notifyListeners();
  }
}
