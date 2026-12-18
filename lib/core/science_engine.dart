import 'dart:math' as math;

enum GoalType { lose, maintain, gain }

enum CardioActivity { run, walk, cycle }

class DailyTargets {
  final int calories;
  final int waterMl;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int estimatedWeeks;
  final double bmi;

  const DailyTargets({
    required this.calories,
    required this.waterMl,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.estimatedWeeks,
    required this.bmi,
  });
}

class CalorieBurnResult {
  final double activeKcal; // Net calories (above resting 1.0 MET — Apple Health/Garmin standard)
  final double totalKcal;  // Gross calories (including resting BMR during exercise)
  final double met;
  final String intensityZoneTR;
  final String intensityZoneEN;
  final int zoneIndex; // 1..5

  const CalorieBurnResult({
    required this.activeKcal,
    required this.totalKcal,
    required this.met,
    required this.intensityZoneTR,
    required this.intensityZoneEN,
    required this.zoneIndex,
  });
}

/// Scientific Energy Expenditure & Nutrition Engine
/// Based on:
/// 1) 2024 Adult Compendium of Physical Activities (Herrmann, Ainsworth et al., JSHS 2024)
/// 2) ACSM Metabolic Equations for Walking & Running (speed + elevation grade)
/// 3) Mifflin-St Jeor (1990) BMR & EFSA Hydration guidelines
class ScienceEngine {
  static DailyTargets computeDailyTargets({
    required double currentWeightKg,
    required double targetWeightKg,
    required double heightCm,
    required GoalType goalType,
    int ageYears = 29,
  }) {
    final w = currentWeightKg.clamp(38.0, 220.0);
    final h = heightCm.clamp(130.0, 225.0);
    // Mifflin-St Jeor neutral baseline
    final bmr = (10.0 * w) + (6.25 * h) - (5.0 * ageYears) - 10.0;
    final tdee = (bmr * 1.45).round();

    int cal;
    if (goalType == GoalType.lose) {
      cal = math.max(1350, tdee - 450);
    } else if (goalType == GoalType.gain) {
      cal = tdee + 300;
    } else {
      cal = tdee;
    }

    // EFSA baseline ~33 ml/kg rounded to nearest 50 ml
    final waterMl = ((w * 33.0) / 50.0).round() * 50;
    final proteinG = math.max(80, (w * 1.65).round());
    final fatG = math.max(40, ((cal * 0.25) / 9.0).round());
    final carbsG = math.max(90, ((cal - (proteinG * 4) - (fatG * 9)) / 4.0).round());

    final diffKg = (w - targetWeightKg).abs();
    final weeks = diffKg < 0.4 ? 0 : math.max(2, (diffKg / 0.55).round());
    final hm = h / 100.0;
    final bmi = w / (hm * hm);

    return DailyTargets(
      calories: cal,
      waterMl: waterMl.clamp(1600, 4500),
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      estimatedWeeks: weeks,
      bmi: bmi,
    );
  }

  /// 2024 Adult Compendium + ACSM Grade-Adjusted Instantaneous MET & Calorie Rate (per second)
  static CalorieBurnResult computeInstantBurn({
    required CardioActivity activity,
    required double speedKmh,
    required double gradeDecimal, // positive incline fraction e.g. 0.05 = 5% hill
    required double weightKg,
    required double durationSeconds,
  }) {
    final w = weightKg.clamp(35.0, 220.0);
    final grade = gradeDecimal.clamp(0.0, 0.25);
    final speedMPerMin = (speedKmh * 1000.0) / 60.0;

    double met;
    if (activity == CardioActivity.walk) {
      // 2024 Adult Compendium walking codes + ACSM vertical incline term (1.8 * v * grade)
      double baseMet;
      if (speedKmh < 3.2) {
        baseMet = 2.3;
      } else if (speedKmh < 4.0) {
        baseMet = 3.0;
      } else if (speedKmh < 4.8) {
        baseMet = 3.5;
      } else if (speedKmh < 5.6) {
        baseMet = 3.8;
      } else if (speedKmh < 6.4) {
        baseMet = 4.8; // 2024 Compendium updated from 4.3 -> 4.8
      } else if (speedKmh < 7.2) {
        baseMet = 5.5;
      } else {
        baseMet = 7.5;
      }
      final verticalVo2 = 1.8 * speedMPerMin * grade;
      met = baseMet + (verticalVo2 / 3.5);
    } else if (activity == CardioActivity.run) {
      // ACSM Running Metabolic Equation: VO2 = 3.5 + 0.2*v + 0.9*v*grade
      final effectiveSpeed = math.max(speedMPerMin, 110.0); // >= ~6.6 km/h jog floor
      final vo2 = 3.5 + (0.2 * effectiveSpeed) + (0.9 * effectiveSpeed * grade);
      met = (vo2 / 3.5).clamp(6.5, 19.0);
    } else {
      // 2024 Adult Compendium Outdoor Cycling codes + hill adjustment
      double baseMet;
      if (speedKmh < 16.0) {
        baseMet = 4.0;
      } else if (speedKmh < 19.3) {
        baseMet = 6.8;
      } else if (speedKmh < 22.5) {
        baseMet = 8.0;
      } else if (speedKmh < 25.7) {
        baseMet = 10.0;
      } else {
        baseMet = 12.0;
      }
      met = baseMet + (grade * 38.0);
    }

    // Standard ACSM / Compendium formula: kcal/min = (MET * 3.5 * kg) / 200
    final minutes = durationSeconds / 60.0;
    final totalKcal = (met * 3.5 * w / 200.0) * minutes;
    final activeKcal = (math.max(0.5, met - 1.0) * 3.5 * w / 200.0) * minutes;

    final zone = _classifyZone(met);
    return CalorieBurnResult(
      activeKcal: activeKcal,
      totalKcal: totalKcal,
      met: met,
      intensityZoneTR: zone.$1,
      intensityZoneEN: zone.$2,
      zoneIndex: zone.$3,
    );
  }

  static (String, String, int) _classifyZone(double met) {
    if (met < 3.0) return ('Bölge 1 • Hafif Isınma', 'Zone 1 • Easy Warmup', 1);
    if (met < 5.0) return ('Bölge 2 • Yağ Yakım Temposu', 'Zone 2 • Fat Burn Pace', 2);
    if (met < 8.5) return ('Bölge 3 • Aerobik Dayanıklılık', 'Zone 3 • Aerobic Endurance', 3);
    if (met < 11.5) return ('Bölge 4 • Yüksek Efor', 'Zone 4 • Threshold Tempo', 4);
    return ('Bölge 5 • Maksimum Performans', 'Zone 5 • Peak Output', 5);
  }

  /// Real Earth-surface GPS Haversine distance in kilometers
  static double haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) * math.cos(_toRad(lat2)) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;

  /// Estimate steps from distance & height (0.415 * height for walk, 0.56 * height for run)
  static int estimateSteps({
    required double distanceKm,
    required double heightCm,
    required CardioActivity activity,
  }) {
    if (activity == CardioActivity.cycle) return 0;
    final hm = (heightCm / 100.0).clamp(1.4, 2.2);
    final strideM = activity == CardioActivity.run ? hm * 0.62 : hm * 0.415;
    return ((distanceKm * 1000.0) / strideM).round();
  }

  static String formatDuration(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static String formatPace(double secPerKm, {bool imperial = false}) {
    if (secPerKm <= 0 || !secPerKm.isFinite) return "--'--\"";
    final sec = imperial ? secPerKm * 1.60934 : secPerKm;
    final mins = sec ~/ 60;
    final rem = (sec % 60).round();
    final safeM = rem == 60 ? mins + 1 : mins;
    final safeS = rem == 60 ? 0 : rem;
    return "$safeM'${safeS.toString().padLeft(2, '0')}\"";
  }

  static String formatDist(double km, {bool imperial = false}) {
    if (imperial) return '${(km * 0.621371).toStringAsFixed(2)} mi';
    return '${km.toStringAsFixed(2)} km';
  }

  static String formatWeight(double kg, {bool imperial = false}) {
    if (imperial) return '${(kg * 2.20462).toStringAsFixed(1)} lb';
    return '${kg.toStringAsFixed(1)} kg';
  }
}
