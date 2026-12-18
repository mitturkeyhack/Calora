import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/i18n.dart';
import 'food_models.dart';

/// Live Online Fallback Search via OpenFoodFacts Global Database (3M+ TR, EU & US products)
class OpenFoodFactsService {
  static Future<List<FoodItem>> searchOnline(String query, AppRegion region) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return [];

    try {
      final cc = region == AppRegion.tr
          ? 'tr'
          : region == AppRegion.us
              ? 'us'
              : 'world';
      final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
        'search_terms': trimmed,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '12',
        'cc': cc,
        'fields': 'code,product_name,product_name_tr,product_name_en,brands,nutriments,serving_quantity',
      });

      final res = await http.get(
        uri,
        headers: {'User-Agent': 'CaloraApp/1.0 (Android; support@calora.app)'},
      ).timeout(const Duration(seconds: 6));

      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final products = (decoded['products'] as List?) ?? [];

      final results = <FoodItem>[];
      for (final raw in products) {
        if (raw is! Map<String, dynamic>) continue;
        final nutr = raw['nutriments'] as Map<String, dynamic>?;
        if (nutr == null) continue;

        final kcal100 = (nutr['energy-kcal_100g'] as num?)?.toDouble() ??
            ((nutr['energy_100g'] as num?) != null ? ((nutr['energy_100g'] as num).toDouble() / 4.184) : null);
        if (kcal100 == null || kcal100 <= 0) continue;

        final p100 = (nutr['proteins_100g'] as num?)?.toDouble() ?? 0.0;
        final c100 = (nutr['carbohydrates_100g'] as num?)?.toDouble() ?? 0.0;
        final f100 = (nutr['fat_100g'] as num?)?.toDouble() ?? 0.0;

        final baseName = ((raw['product_name_tr'] as String?)?.trim().isNotEmpty == true
                ? raw['product_name_tr'] as String
                : (raw['product_name'] as String?) ?? (raw['product_name_en'] as String?) ?? '')
            .trim();
        if (baseName.isEmpty) continue;

        final brand = ((raw['brands'] as String?) ?? '').split(',').first.trim();
        final fullName = brand.isNotEmpty && !baseName.toLowerCase().contains(brand.toLowerCase())
            ? '$baseName ($brand)'
            : baseName;

        results.add(FoodItem(
          id: 'off_${raw['code'] ?? results.length}',
          category: FoodCategory.meal,
          culture: FoodCulture.global,
          icon: '🌐',
          nameTR: fullName,
          nameEN: fullName,
          aliases: brand,
          unitTR: '100g Porsiyon',
          unitEN: '100g Serving',
          servingGrams: 100,
          kcal: kcal100,
          protein: p100,
          carbs: c100,
          fat: f100,
          isOnlineResult: true,
        ));
      }
      return results;
    } catch (_) {
      return [];
    }
  }
}
