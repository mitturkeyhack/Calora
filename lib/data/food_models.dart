import '../core/i18n.dart';

enum FoodCategory {
  all,
  fruit,
  veg,
  drink,
  bread,
  breakfast,
  meal,
  protein,
  snack,
}

enum FoodCulture { global, tr, eu, us }

enum MealSlot { breakfast, lunch, dinner, snack }

class FoodItem {
  final String id;
  final FoodCategory category;
  final FoodCulture culture;
  final String icon;
  final String nameTR;
  final String nameEN;
  final String aliases; // Cross-cultural search tags (TR, EN, DE, FR, ES, IT)
  final String unitTR;
  final String unitEN;
  final double servingGrams;
  final double kcal; // per 1 serving
  final double protein;
  final double carbs;
  final double fat;
  final bool isOnlineResult;

  const FoodItem({
    required this.id,
    required this.category,
    required this.culture,
    required this.icon,
    required this.nameTR,
    required this.nameEN,
    this.aliases = '',
    required this.unitTR,
    required this.unitEN,
    required this.servingGrams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.isOnlineResult = false,
  });

  String displayName(AppRegion region) => CaloraI18n.isTR(region) ? nameTR : nameEN;
  String displayUnit(AppRegion region) => CaloraI18n.isTR(region) ? unitTR : unitEN;

  /// Compute scaled macros for either serving count or custom grams
  ({int kcal, double p, double c, double f, double grams}) computeMacros({
    required bool byGram,
    required double qty,
    required double customGrams,
  }) {
    final safeGrams = servingGrams > 0 ? servingGrams : 100.0;
    final factor = byGram ? (customGrams / safeGrams) : qty;
    final totalG = byGram ? customGrams : (qty * safeGrams);
    return (
      kcal: (kcal * factor).round(),
      p: double.parse((protein * factor).toStringAsFixed(1)),
      c: double.parse((carbs * factor).toStringAsFixed(1)),
      f: double.parse((fat * factor).toStringAsFixed(1)),
      grams: totalG,
    );
  }

  /// Cultural priority score so local dishes appear first while ALL cultures remain searchable!
  int regionPriority(AppRegion region) {
    if (region == AppRegion.tr) {
      if (culture == FoodCulture.tr) return 0;
      if (culture == FoodCulture.global) return 1;
      if (culture == FoodCulture.eu) return 2;
      return 3;
    } else if (region == AppRegion.eu) {
      if (culture == FoodCulture.eu) return 0;
      if (culture == FoodCulture.global) return 1;
      if (culture == FoodCulture.tr) return 2;
      return 2;
    } else {
      if (culture == FoodCulture.us) return 0;
      if (culture == FoodCulture.global) return 1;
      if (culture == FoodCulture.eu) return 2;
      return 3;
    }
  }

  bool matchesQuery(String rawQuery) {
    if (rawQuery.trim().isEmpty) return true;
    final q = normalizeSearchText(rawQuery);
    final hay = normalizeSearchText('$nameTR $nameEN $aliases $unitTR $unitEN');
    return q.split(' ').where((w) => w.isNotEmpty).every((token) => hay.contains(token));
  }
}

class LoggedMeal {
  final String id;
  final String icon;
  final String name;
  final MealSlot slot;
  final int kcal;
  final double protein;
  final double carbs;
  final double fat;
  final DateTime timestamp;

  const LoggedMeal({
    required this.id,
    required this.icon,
    required this.name,
    required this.slot,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'icon': icon,
        'name': name,
        'slot': slot.name,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'timestamp': timestamp.toIso8601String(),
      };

  factory LoggedMeal.fromJson(Map<String, dynamic> m) => LoggedMeal(
        id: m['id'] as String,
        icon: (m['icon'] as String?) ?? '🍽️',
        name: m['name'] as String,
        slot: MealSlot.values.firstWhere((e) => e.name == m['slot'], orElse: () => MealSlot.lunch),
        kcal: (m['kcal'] as num).round(),
        protein: (m['protein'] as num).toDouble(),
        carbs: (m['carbs'] as num).toDouble(),
        fat: (m['fat'] as num).toDouble(),
        timestamp: DateTime.tryParse((m['timestamp'] as String?) ?? '') ?? DateTime.now(),
      );
}

String normalizeSearchText(String input) {
  return input
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('İ', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u')
      .replaceAll('é', 'e')
      .replaceAll('è', 'e')
      .replaceAll('ê', 'e')
      .replaceAll('á', 'a')
      .replaceAll('à', 'a')
      .replaceAll('ä', 'a')
      .replaceAll('ß', 'ss')
      .replaceAll('ñ', 'n');
}

String mealSlotLabel(MealSlot slot, AppRegion region) {
  final tr = CaloraI18n.isTR(region);
  switch (slot) {
    case MealSlot.breakfast:
      return tr ? 'Kahvaltı' : 'Breakfast';
    case MealSlot.lunch:
      return tr ? 'Öğle' : 'Lunch';
    case MealSlot.dinner:
      return tr ? 'Akşam' : 'Dinner';
    case MealSlot.snack:
      return tr ? 'Ara Öğün' : 'Snack';
  }
}

String mealSlotAddCta(MealSlot slot, AppRegion region) {
  final tr = CaloraI18n.isTR(region);
  switch (slot) {
    case MealSlot.breakfast:
      return tr ? 'Kahvaltıya Ekle' : 'Add to Breakfast';
    case MealSlot.lunch:
      return tr ? 'Öğleye Ekle' : 'Add to Lunch';
    case MealSlot.dinner:
      return tr ? 'Akşama Ekle' : 'Add to Dinner';
    case MealSlot.snack:
      return tr ? 'Ara Öğüne Ekle' : 'Add to Snack';
  }
}

String foodCategoryLabel(FoodCategory cat, AppRegion region) {
  final tr = CaloraI18n.isTR(region);
  switch (cat) {
    case FoodCategory.all:
      return tr ? 'Tümü' : 'All';
    case FoodCategory.fruit:
      return tr ? 'Meyve' : 'Fruits';
    case FoodCategory.veg:
      return tr ? 'Sebze' : 'Veggies';
    case FoodCategory.drink:
      return tr ? 'İçecek' : 'Drinks';
    case FoodCategory.bread:
      return tr ? 'Ekmek & Tahıl' : 'Bread & Grains';
    case FoodCategory.breakfast:
      return tr ? 'Kahvaltılık' : 'Breakfast';
    case FoodCategory.meal:
      return tr ? 'Yemekler' : 'Meals';
    case FoodCategory.protein:
      return tr ? 'Et & Balık' : 'Meat & Fish';
    case FoodCategory.snack:
      return tr ? 'Kuruyemiş & Tatlı' : 'Snacks & Sweets';
  }
}

String foodCategoryIcon(FoodCategory cat) {
  switch (cat) {
    case FoodCategory.all:
      return '✨';
    case FoodCategory.fruit:
      return '🍎';
    case FoodCategory.veg:
      return '🥗';
    case FoodCategory.drink:
      return '☕';
    case FoodCategory.bread:
      return '🍞';
    case FoodCategory.breakfast:
      return '🥚';
    case FoodCategory.meal:
      return '🍲';
    case FoodCategory.protein:
      return '🍗';
    case FoodCategory.snack:
      return '🥜';
  }
}
