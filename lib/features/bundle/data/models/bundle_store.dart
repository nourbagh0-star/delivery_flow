class BundleItem {
  final String id;
  final String storeId;
  final String storeName;
  final String name;
  final double price;
  final String emoji;
  final String description;
  final String category;

  const BundleItem({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.name,
    required this.price,
    required this.emoji,
    required this.description,
    required this.category,
  });
}

class BundleStore {
  final String id;
  final String name;
  final String emoji;
  final String category;
  final double rating;
  final double distanceKm;
  final int extraMinutes;
  final double standardDeliveryFee;
  final List<BundleItem> curatedItems;

  const BundleStore({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.rating,
    required this.distanceKm,
    required this.extraMinutes,
    required this.standardDeliveryFee,
    required this.curatedItems,
  });

  static List<BundleStore> get sampleStores => [
    const BundleStore(
      id: 'store-quickmart',
      name: 'Corner QuickMart',
      emoji: '🏪',
      category: 'Snacks & Cold Drinks',
      rating: 4.8,
      distanceKm: 0.2,
      extraMinutes: 4,
      standardDeliveryFee: 3.49,
      curatedItems: [
        BundleItem(
          id: 'item-coke-zero',
          storeId: 'store-quickmart',
          storeName: 'Corner QuickMart',
          name: 'Coca-Cola Zero (330ml Can)',
          price: 2.25,
          emoji: '🥤',
          description: 'Ice cold zero calorie crisp refreshment.',
          category: 'Beverages',
        ),
        BundleItem(
          id: 'item-chips-salt-vinegar',
          storeId: 'store-quickmart',
          storeName: 'Corner QuickMart',
          name: 'Kettle Cooked Sea Salt Crisps',
          price: 3.50,
          emoji: '🥔',
          description: 'Crunchy artisanal potato chips seasoned with sea salt.',
          category: 'Snacks',
        ),
        BundleItem(
          id: 'item-sparkling-water',
          storeId: 'store-quickmart',
          storeName: 'Corner QuickMart',
          name: 'San Pellegrino Sparkling (500ml)',
          price: 2.95,
          emoji: '🫧',
          description: 'Natural mineral water bottled at the source.',
          category: 'Beverages',
        ),
        BundleItem(
          id: 'item-dark-chocolate',
          storeId: 'store-quickmart',
          storeName: 'Corner QuickMart',
          name: 'Sea Salt Dark Chocolate Bar (70%)',
          price: 4.20,
          emoji: '🍫',
          description: 'Rich Belgian cocoa with crunchy Maldon salt flakes.',
          category: 'Sweets',
        ),
      ],
    ),
    const BundleStore(
      id: 'store-bakery',
      name: 'Sugar & Crumb Bakery',
      emoji: '🥐',
      category: 'Artisanal Bakery & Desserts',
      rating: 4.9,
      distanceKm: 0.4,
      extraMinutes: 6,
      standardDeliveryFee: 3.99,
      curatedItems: [
        BundleItem(
          id: 'item-croissant',
          storeId: 'store-bakery',
          storeName: 'Sugar & Crumb Bakery',
          name: 'Warm Butter Croissant',
          price: 3.80,
          emoji: '🥐',
          description: 'Flaky French pastry baked fresh every morning.',
          category: 'Pastries',
        ),
        BundleItem(
          id: 'item-fudge-brownie',
          storeId: 'store-bakery',
          storeName: 'Sugar & Crumb Bakery',
          name: 'Double Fudge Brownie Slice',
          price: 4.50,
          emoji: '🍰',
          description:
              'Decadent chocolate brownie topped with chocolate drizzle.',
          category: 'Dessert',
        ),
        BundleItem(
          id: 'item-cinnamon-roll',
          storeId: 'store-bakery',
          storeName: 'Sugar & Crumb Bakery',
          name: 'Glazed Cinnamon Brioche Roll',
          price: 4.95,
          emoji: '🥮',
          description: 'Gooey brown sugar swirl with cream cheese frosting.',
          category: 'Pastries',
        ),
      ],
    ),
    const BundleStore(
      id: 'store-boba',
      name: 'Boba Bliss Tea Bar',
      emoji: '🧋',
      category: 'Fresh Milk Teas & Shakes',
      rating: 4.7,
      distanceKm: 0.3,
      extraMinutes: 5,
      standardDeliveryFee: 2.99,
      curatedItems: [
        BundleItem(
          id: 'item-brown-sugar-boba',
          storeId: 'store-boba',
          storeName: 'Boba Bliss Tea Bar',
          name: 'Brown Sugar Tiger Milk Tea',
          price: 5.75,
          emoji: '🧋',
          description:
              'Organic whole milk, warm brown sugar pearls, cream mousse.',
          category: 'Boba',
        ),
        BundleItem(
          id: 'item-matcha-latte',
          storeId: 'store-boba',
          storeName: 'Boba Bliss Tea Bar',
          name: 'Uji Iced Matcha Latte',
          price: 5.50,
          emoji: '🍵',
          description: 'Ceremonial grade green tea over iced oat milk.',
          category: 'Tea',
        ),
      ],
    ),
  ];
}

class BundleSession {
  final String primaryOrderId;
  final String primaryStoreName;
  BundleStore? secondaryStore;
  final Map<String, int> selectedItems;
  final Map<String, BundleItem> itemDetails;
  final DateTime bundleExpiresAt;
  bool isLocked;
  bool isAddedToRoute;

  BundleSession({
    required this.primaryOrderId,
    required this.primaryStoreName,
    this.secondaryStore,
    Map<String, int>? selectedItems,
    Map<String, BundleItem>? itemDetails,
    required this.bundleExpiresAt,
    this.isLocked = false,
    this.isAddedToRoute = false,
  }) : selectedItems = selectedItems ?? {},
       itemDetails = itemDetails ?? {};

  int get totalItemsCount =>
      selectedItems.values.fold(0, (sum, count) => sum + count);

  double get subtotal {
    double sum = 0.0;
    selectedItems.forEach((itemId, count) {
      final item = itemDetails[itemId];
      if (item != null) {
        sum += item.price * count;
      }
    });
    return double.parse(sum.toStringAsFixed(2));
  }

  double get savedDeliveryFee => secondaryStore?.standardDeliveryFee ?? 3.49;

  bool get isExpired => DateTime.now().isAfter(bundleExpiresAt);

  Duration get remainingDuration {
    final diff = bundleExpiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }
}
