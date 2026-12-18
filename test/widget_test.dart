import 'package:flutter_test/flutter_test.dart';
import 'package:calora/core/i18n.dart';
import 'package:calora/core/science_engine.dart';
import 'package:calora/data/food_catalog.dart';
import 'package:calora/main.dart';

void main() {
  test('ScienceEngine 2024 Compendium walking & uphill ACSM equations are accurate', () {
    final flat = ScienceEngine.computeInstantBurn(
      activity: CardioActivity.walk,
      speedKmh: 5.8,
      gradeDecimal: 0.0,
      weightKg: 70.0,
      durationSeconds: 1800, // 30 min
    );
    expect(flat.met, closeTo(4.8, 0.05));
    expect(flat.totalKcal, inInclusiveRange(170, 185));
    expect(flat.activeKcal, lessThan(flat.totalKcal));

    final hill = ScienceEngine.computeInstantBurn(
      activity: CardioActivity.walk,
      speedKmh: 5.0,
      gradeDecimal: 0.06,
      weightKg: 70.0,
      durationSeconds: 1800,
    );
    expect(hill.totalKcal, greaterThan(flat.totalKcal));
  });

  test('Food catalog has 180+ items and cross-cultural search works TR/EU/US', () {
    expect(kFoodCatalog.length, greaterThanOrEqualTo(180));

    final croissantMatches = kFoodCatalog.where((f) => f.matchesQuery('kruvasan')).toList();
    expect(croissantMatches, isNotEmpty);

    final donerMatches = kFoodCatalog.where((f) => f.matchesQuery('doner')).toList();
    expect(donerMatches, isNotEmpty);

    final bread = kFoodCatalog.firstWhere((f) => f.id == 'tam_bugday');
    final m2 = bread.computeMacros(byGram: false, qty: 2, customGrams: 100);
    expect(m2.kcal, equals(148));
    expect(bread.regionPriority(AppRegion.tr), equals(0));
  });

  testWidgets('CaloraApp renders onboarding cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const CaloraApp());
    await tester.pump();
    expect(find.text('Calora'), findsOneWidget);
  });
}
