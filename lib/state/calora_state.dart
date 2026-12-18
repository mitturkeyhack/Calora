import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../data/food_models.dart';

class GpsTrackPoint {
  final double lat;
  final double lon;
  final double alt;
  final DateTime time;

  const GpsTrackPoint({
    required this.lat,
    required this.lon,
    required this.alt,
    required this.time,
  });
}

class CaloraState extends ChangeNotifier {
  // Navigation & App Preferences
  bool onboardingDone = false;
  ThemeMode themeMode = ThemeMode.light;
  AppRegion region = CaloraI18n.detectSystemRegion();
  bool imperialUnits = false;
  bool notifWater = true;
  bool notifFasting = true;
  bool healthSync = true;
  int currentTabIndex = 0; // 0: Home, 1: Run, 2: AI Scan, 3: Fasting, 4: Analytics

  // User Profile & Scientific Targets
  String userName = 'Kerem';
  double currentWeightKg = 76.4;
  double targetWeightKg = 70.0;
  double heightCm = 178.0;
  GoalType goalType = GoalType.lose;
  late DailyTargets targets;

  // Daily Nutrition & Water Logs
  int caloriesBurned = 240;
  int waterMl = 1500;
  int freeScansLeft = 2;
  bool mealLoggedFromScan = false;
  List<LoggedMeal> meals = [];

  // Fasting Timer
  String fastingPlan = '16:8';
  bool fastingActive = true;
  int fastingSeconds = 13 * 3600 + 42 * 60 + 18;

  // Pro GPS Cardio Session (2024 Compendium + ACSM Engine)
  CardioActivity runActivity = CardioActivity.run;
  bool runActive = false;
  bool gpsSignalLive = false;
  int gpsAccuracyM = 4;
  int runSeconds = 0;
  double runDistanceKm = 0.0;
  double runElevationM = 0.0;
  double runActiveKcal = 0.0;
  double runTotalKcal = 0.0;
  double runInstPaceSec = 0.0;
  double runAvgPaceSec = 0.0;
  double runCurrentSpeedKmh = 0.0;
  double runCurrentMet = 9.8;
  int runZoneIndex = 3;
  String runZoneLabelTR = 'Bölge 3 • Aerobik Dayanıklılık';
  String runZoneLabelEN = 'Zone 3 • Aerobic Endurance';
  List<GpsTrackPoint> gpsPoints = [];
  List<double> paceHistory = [368, 359, 351, 344, 349, 338, 344];
  List<double> elevHistory = [12, 18, 29, 36, 31, 42, 46];

  Timer? _ticker;
  StreamSubscription<Position>? _gpsSub;

  CaloraState() {
    targets = ScienceEngine.computeDailyTargets(
      currentWeightKg: currentWeightKg,
      targetWeightKg: targetWeightKg,
      heightCm: heightCm,
      goalType: goalType,
    );
    _seedDefaultMeals();
    _loadFromPrefs();
    _startTicker();
  }

  void _seedDefaultMeals() {
    final tr = CaloraI18n.isTR(region);
    meals = [
      LoggedMeal(
        id: 'seed_1',
        icon: '🥑',
        name: tr ? 'Avokadolu Ekşi Maya Tost (1 Dilim)' : 'Avocado Sourdough Toast (1 Toast)',
        slot: MealSlot.breakfast,
        kcal: 235,
        protein: 5.8,
        carbs: 26.5,
        fat: 12.2,
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      LoggedMeal(
        id: 'seed_2',
        icon: '🥚',
        name: tr ? 'Haşlanmış Yumurta (2 Adet)' : 'Boiled Egg (2 Large)',
        slot: MealSlot.breakfast,
        kcal: 156,
        protein: 12.6,
        carbs: 1.2,
        fat: 10.6,
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      LoggedMeal(
        id: 'seed_3',
        icon: '🐟',
        name: tr ? 'Izgara Somon & Kinoa (AI Tarandı)' : 'Grilled Salmon & Quinoa (AI Scan)',
        slot: MealSlot.lunch,
        kcal: 488,
        protein: 39.6,
        carbs: 31.9,
        fat: 21.7,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  int get caloriesIn => meals.fold(0, (sum, m) => sum + m.kcal);
  int get proteinIn => meals.fold<double>(0, (s, m) => s + m.protein).round();
  int get carbsIn => meals.fold<double>(0, (s, m) => s + m.carbs).round();
  int get fatIn => meals.fold<double>(0, (s, m) => s + m.fat).round();
  int get caloriesRemaining => math.max(0, targets.calories - caloriesIn + caloriesBurned);

  int get runSteps => ScienceEngine.estimateSteps(
        distanceKm: runDistanceKm,
        heightCm: heightCm,
        activity: runActivity,
      );

  int get runCadence {
    if (runActivity == CardioActivity.cycle) return 86;
    if (runSeconds > 10 && runSteps > 0) {
      return ((runSteps / runSeconds) * 60).round().clamp(90, 205);
    }
    return runActivity == CardioActivity.run ? 172 : 114;
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      onboardingDone = prefs.getBool('onboardingDone') ?? false;
      userName = prefs.getString('userName') ?? userName;
      currentWeightKg = prefs.getDouble('currentWeightKg') ?? currentWeightKg;
      targetWeightKg = prefs.getDouble('targetWeightKg') ?? targetWeightKg;
      heightCm = prefs.getDouble('heightCm') ?? heightCm;
      final goalStr = prefs.getString('goalType');
      if (goalStr != null) {
        goalType = GoalType.values.firstWhere((e) => e.name == goalStr, orElse: () => GoalType.lose);
      }
      final regStr = prefs.getString('region');
      if (regStr != null) {
        region = AppRegion.values.firstWhere((e) => e.name == regStr, orElse: () => region);
      }
      final dark = prefs.getBool('darkMode');
      if (dark != null) themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      imperialUnits = prefs.getBool('imperialUnits') ?? false;
      waterMl = prefs.getInt('waterMl') ?? waterMl;
      caloriesBurned = prefs.getInt('caloriesBurned') ?? caloriesBurned;
      fastingPlan = prefs.getString('fastingPlan') ?? fastingPlan;
      final mealsRaw = prefs.getString('mealsJson');
      if (mealsRaw != null) {
        final decoded = jsonDecode(mealsRaw) as List;
        meals = decoded.map((e) => LoggedMeal.fromJson(e as Map<String, dynamic>)).toList();
      }
      _recalcTargets();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboardingDone', onboardingDone);
      await prefs.setString('userName', userName);
      await prefs.setDouble('currentWeightKg', currentWeightKg);
      await prefs.setDouble('targetWeightKg', targetWeightKg);
      await prefs.setDouble('heightCm', heightCm);
      await prefs.setString('goalType', goalType.name);
      await prefs.setString('region', region.name);
      await prefs.setBool('darkMode', themeMode == ThemeMode.dark);
      await prefs.setBool('imperialUnits', imperialUnits);
      await prefs.setInt('waterMl', waterMl);
      await prefs.setInt('caloriesBurned', caloriesBurned);
      await prefs.setString('fastingPlan', fastingPlan);
      await prefs.setString('mealsJson', jsonEncode(meals.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  void _recalcTargets() {
    targets = ScienceEngine.computeDailyTargets(
      currentWeightKg: currentWeightKg,
      targetWeightKg: targetWeightKg,
      heightCm: heightCm,
      goalType: goalType,
    );
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      bool changed = false;
      if (fastingActive) {
        fastingSeconds += 1;
        changed = true;
      }
      if (runActive) {
        runSeconds += 1;
        // If GPS hasn't moved recently (indoor test or acquiring fix), keep smooth cadence/science estimate
        final defaultSpeed = runActivity == CardioActivity.run
            ? 9.8
            : runActivity == CardioActivity.walk
                ? 5.2
                : 20.5;
        final speedToUse = gpsSignalLive && runCurrentSpeedKmh > 0.8 ? runCurrentSpeedKmh : defaultSpeed;
        if (!gpsSignalLive) {
          runDistanceKm += speedToUse / 3600.0;
          if (runSeconds % 18 == 0) runElevationM += 1.0;
          runInstPaceSec = (3600.0 / speedToUse) + math.sin(runSeconds / 6.0) * 6.0;
        }
        final burn = ScienceEngine.computeInstantBurn(
          activity: runActivity,
          speedKmh: speedToUse,
          gradeDecimal: (runSeconds % 18 == 0) ? 0.03 : 0.0,
          weightKg: currentWeightKg,
          durationSeconds: 1.0,
        );
        runActiveKcal += burn.activeKcal;
        runTotalKcal += burn.totalKcal;
        runCurrentMet = burn.met;
        runZoneIndex = burn.zoneIndex;
        runZoneLabelTR = burn.intensityZoneTR;
        runZoneLabelEN = burn.intensityZoneEN;
        if (runDistanceKm > 0.03) {
          runAvgPaceSec = runSeconds / runDistanceKm;
        }
        changed = true;
      }
      if (changed) notifyListeners();
    });
  }

  // ---------- USER ACTIONS ----------

  void setTab(int idx) {
    HapticFeedback.selectionClick();
    currentTabIndex = idx;
    notifyListeners();
  }

  void completeOnboarding({
    required String name,
    required double currentW,
    required double targetW,
    required double height,
    required GoalType goal,
  }) {
    HapticFeedback.mediumImpact();
    userName = name.trim().isEmpty ? 'Kerem' : name.trim();
    currentWeightKg = currentW;
    targetWeightKg = targetW;
    heightCm = height;
    goalType = goal;
    onboardingDone = true;
    _recalcTargets();
    _saveToPrefs();
    notifyListeners();
  }

  void updateProfile({
    String? name,
    double? currentW,
    double? targetW,
    double? height,
    GoalType? goal,
  }) {
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    if (currentW != null) currentWeightKg = currentW;
    if (targetW != null) targetWeightKg = targetW;
    if (height != null) heightCm = height;
    if (goal != null) {
      goalType = goal;
    } else if (targetWeightKg < currentWeightKg - 0.5) {
      goalType = GoalType.lose;
    } else if (targetWeightKg > currentWeightKg + 0.5) {
      goalType = GoalType.gain;
    } else {
      goalType = GoalType.maintain;
    }
    _recalcTargets();
    _saveToPrefs();
    notifyListeners();
  }

  void setRegion(AppRegion r) {
    HapticFeedback.selectionClick();
    region = r;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleTheme() {
    HapticFeedback.selectionClick();
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleUnits() {
    HapticFeedback.lightImpact();
    imperialUnits = !imperialUnits;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleBoolSetting(String key) {
    HapticFeedback.lightImpact();
    if (key == 'notifWater') notifWater = !notifWater;
    if (key == 'notifFasting') notifFasting = !notifFasting;
    if (key == 'healthSync') healthSync = !healthSync;
    notifyListeners();
  }

  /// Silent haptic water addition — zero noisy top toast!
  void addWater(int ml) {
    HapticFeedback.lightImpact();
    waterMl = (waterMl + ml).clamp(0, 6000);
    _saveToPrefs();
    notifyListeners();
  }

  LoggedMeal addFoodMeal({
    required FoodItem food,
    required MealSlot slot,
    required bool byGram,
    required double qty,
    required double customGrams,
  }) {
    final m = food.computeMacros(byGram: byGram, qty: qty, customGrams: customGrams);
    final amountText = byGram
        ? '${customGrams.round()}g'
        : '${qty == qty.roundToDouble() ? qty.round() : qty} ${food.displayUnit(region)}';
    final entry = LoggedMeal(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      icon: food.icon,
      name: '${food.displayName(region)} ($amountText)',
      slot: slot,
      kcal: m.kcal,
      protein: m.p,
      carbs: m.c,
      fat: m.f,
      timestamp: DateTime.now(),
    );
    meals.insert(0, entry);
    HapticFeedback.mediumImpact();
    _saveToPrefs();
    notifyListeners();
    return entry;
  }

  LoggedMeal logAiScannedMeal() {
    mealLoggedFromScan = true;
    freeScansLeft = math.max(0, freeScansLeft - 1);
    final tr = CaloraI18n.isTR(region);
    final entry = LoggedMeal(
      id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
      icon: '🐟',
      name: tr ? 'Akdeniz Somon & Kinoa Kasesi (AI)' : 'Mediterranean Salmon Bowl (AI)',
      slot: MealSlot.lunch,
      kcal: 585,
      protein: 42.0,
      carbs: 36.0,
      fat: 28.0,
      timestamp: DateTime.now(),
    );
    meals.insert(0, entry);
    HapticFeedback.mediumImpact();
    _saveToPrefs();
    notifyListeners();
    return entry;
  }

  void grantRewardedScan() {
    freeScansLeft += 1;
    mealLoggedFromScan = false;
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  LoggedMeal? removeMeal(String id) {
    final idx = meals.indexWhere((m) => m.id == id);
    if (idx == -1) return null;
    final removed = meals.removeAt(idx);
    HapticFeedback.lightImpact();
    _saveToPrefs();
    notifyListeners();
    return removed;
  }

  void restoreMeal(LoggedMeal meal) {
    meals.insert(0, meal);
    HapticFeedback.selectionClick();
    _saveToPrefs();
    notifyListeners();
  }

  void setFastingPlan(String plan) {
    HapticFeedback.lightImpact();
    fastingPlan = plan;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleFasting() {
    HapticFeedback.mediumImpact();
    fastingActive = !fastingActive;
    notifyListeners();
  }

  // ---------- PRO GPS CARDIO ENGINE ----------

  void setRunActivity(CardioActivity act) {
    HapticFeedback.lightImpact();
    runActivity = act;
    notifyListeners();
  }

  Future<void> toggleRun() async {
    HapticFeedback.mediumImpact();
    runActive = !runActive;
    if (runActive) {
      await _startRealGps();
    } else {
      await _stopRealGps();
    }
    notifyListeners();
  }

  Future<void> ensureRunActive() async {
    if (!runActive) {
      runActive = true;
      await _startRealGps();
      notifyListeners();
    }
  }

  Future<void> _startRealGps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        return;
      }

      _gpsSub?.cancel();
      _gpsSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 4,
        ),
      ).listen((pos) {
        gpsSignalLive = true;
        gpsAccuracyM = pos.accuracy.round().clamp(3, 50);
        final speedKmh = math.max(0.0, pos.speed * 3.6);
        runCurrentSpeedKmh = speedKmh;
        if (speedKmh > 1.2) {
          runInstPaceSec = 3600.0 / speedKmh;
        }
        if (gpsPoints.isNotEmpty) {
          final prev = gpsPoints.last;
          final dKm = ScienceEngine.haversineKm(prev.lat, prev.lon, pos.latitude, pos.longitude);
          if (dKm > 0.003 && dKm < 0.35) {
            runDistanceKm += dKm;
            final dAlt = pos.altitude - prev.alt;
            if (dAlt > 0.4 && dAlt < 25.0) {
              runElevationM += dAlt;
            }
          }
        }
        gpsPoints.add(GpsTrackPoint(
          lat: pos.latitude,
          lon: pos.longitude,
          alt: pos.altitude,
          time: DateTime.now(),
        ));
        notifyListeners();
      });
    } catch (_) {
      gpsSignalLive = false;
    }
  }

  Future<void> _stopRealGps() async {
    await _gpsSub?.cancel();
    _gpsSub = null;
  }

  Future<int> finishRunAndSync() async {
    await _stopRealGps();
    final burned = runActiveKcal.round();
    runActive = false;
    gpsSignalLive = false;
    if (burned > 0) {
      caloriesBurned += burned;
    }
    runSeconds = 0;
    runDistanceKm = 0;
    runElevationM = 0;
    runActiveKcal = 0;
    runTotalKcal = 0;
    gpsPoints.clear();
    HapticFeedback.mediumImpact();
    _saveToPrefs();
    notifyListeners();
    return burned;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _gpsSub?.cancel();
    super.dispose();
  }
}
