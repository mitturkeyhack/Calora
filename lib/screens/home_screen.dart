import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../core/theme.dart';
import '../data/food_models.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';
import 'food_search_screen.dart';
import 'paywall_screen.dart';
import 'profile_screen.dart';
import 'water_screen.dart';

class HomeScreen extends StatelessWidget {
  final CaloraState state;

  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final tr = CaloraI18n.isTR(state.region);
    final greeting = CaloraI18n.timeGreeting(state.region);
    final today = CaloraI18n.formattedToday(state.region);
    final calProgress = (state.caloriesIn / state.targets.calories).clamp(0.0, 1.0);
    final waterPct = ((state.waterMl / state.targets.waterMl) * 100).round().clamp(0, 100);
    final initial = state.userName.isNotEmpty ? state.userName[0].toUpperCase() : 'K';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tier 1: Date + Streak + PRO + Top-Right Profile Avatar
            Row(
              children: [
                Expanded(
                  child: Text(
                    today,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.cInk2),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: context.cAmberSoft, borderRadius: BorderRadius.circular(999)),
                  child: Text('🔥 12', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cAmber)),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('PRO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ProfileScreen(state: state)),
                  ),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: context.cSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: CaloraColors.emerald, width: 1.8),
                    ),
                    alignment: Alignment.center,
                    child: Text(initial, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: context.cEmerald)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Tier 2: Full-width adaptive greeting (never clips!)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '$greeting, ${state.userName}',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -0.4, color: context.cInk),
              ),
            ),
            const SizedBox(height: 14),

            // Main Calorie Ring & Macro Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: context.cBorder),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 116,
                        height: 116,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(116, 116),
                              painter: RingGaugePainter(
                                progress: calProgress,
                                trackColor: context.cSurface2,
                                progressColor: context.cEmerald,
                                strokeWidth: 11,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${state.caloriesRemaining}',
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: context.cInk),
                                ),
                                Text(
                                  tr ? 'kalan kcal' : 'left kcal',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.cInk2),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniKcalTile(
                                    label: tr ? 'Alınan' : 'Eaten',
                                    value: '${state.caloriesIn}',
                                    color: context.cInk,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniKcalTile(
                                    label: tr ? 'Yakılan' : 'Burned',
                                    value: '+${state.caloriesBurned}',
                                    color: context.cEmerald,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _MacroBar(
                              label: 'Protein',
                              value: state.proteinIn,
                              goal: state.targets.proteinG,
                              color: CaloraColors.emerald,
                            ),
                            const SizedBox(height: 6),
                            _MacroBar(
                              label: tr ? 'Karb' : 'Carbs',
                              value: state.carbsIn,
                              goal: state.targets.carbsG,
                              color: CaloraColors.amber,
                            ),
                            const SizedBox(height: 6),
                            _MacroBar(
                              label: tr ? 'Yağ' : 'Fat',
                              value: state.fatIn,
                              goal: state.targets.fatG,
                              color: CaloraColors.coral,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Quick GPS Run Banner
            GestureDetector(
              onTap: () => state.setTab(1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E9F6E), Color(0xFF047857)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.directions_run_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr ? 'Koşu & Yürüyüş Başlat' : 'Start Run & Walk',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                          Text(
                            tr ? 'Gerçek GPS, 2024 MET & eğim analizi' : 'Real GPS, 2024 MET & grade analysis',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Water & Fasting Twin Action Widgets
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => WaterScreen(state: state)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.cSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: context.cBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(tr ? '💧 Su Takibi' : '💧 Hydration', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.cInk2)),
                              Text('$waterPct%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cWater)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(state.waterMl / 1000).toStringAsFixed(2)} L',
                            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: context.cInk),
                          ),
                          Text(
                            '/ ${(state.targets.waterMl / 1000).toStringAsFixed(2)} L',
                            style: TextStyle(fontSize: 12, color: context.cInk3),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: InkWell(
                              onTap: () => state.addWater(250),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 7),
                                decoration: BoxDecoration(color: context.cWaterSoft, borderRadius: BorderRadius.circular(12)),
                                alignment: Alignment.center,
                                child: Text('+250 ml', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cWater)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => state.setTab(3),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.cSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: context.cBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(tr ? '⏱ Oruç' : '⏱ Fasting', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.cInk2)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: context.cAmberSoft, borderRadius: BorderRadius.circular(6)),
                                child: Text(state.fastingPlan, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: context.cAmber)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ScienceEngine.formatDuration(state.fastingSeconds),
                            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: context.cInk, fontFeatures: const [FontFeature.tabularFigures()]),
                          ),
                          Text(
                            state.fastingActive ? (tr ? '🔥 Yağ Yakımı' : '🔥 Fat Burn') : (tr ? 'Duraklatıldı' : 'Paused'),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.cAmber),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(color: context.cAmberSoft, borderRadius: BorderRadius.circular(12)),
                            alignment: Alignment.center,
                            child: Text(tr ? 'Fazları Gör →' : 'View Phases →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cAmber)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Today's Meals Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr ? 'Bugünkü Öğünler' : "Today's Meals",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: context.cInk),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => FoodSearchScreen(state: state)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: context.cEmeraldSoft, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      tr ? '+ Besin Ara' : '+ Search Food',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.cEmerald),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (state.meals.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.cSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: context.cBorder),
                ),
                child: Text(
                  tr ? 'Henüz öğün eklenmedi. "+ Besin Ara" ile hemen ekle!' : 'No meals logged yet. Tap "+ Search Food" to start!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: context.cInk2),
                ),
              )
            else
              ...state.meals.map((meal) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: context.cSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.cBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(12)),
                            alignment: Alignment.center,
                            child: Text(meal.icon, style: const TextStyle(fontSize: 20)),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meal.name,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.cInk),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${mealSlotLabel(meal.slot, state.region)} • P ${meal.protein.round()}g • K ${meal.carbs.round()}g • Y ${meal.fat.round()}g',
                                  style: TextStyle(fontSize: 11.5, color: context.cInk2),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${meal.kcal}',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: context.cEmerald),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(Icons.close_rounded, size: 17, color: context.cInk3),
                            onPressed: () {
                              final removed = state.removeMeal(meal.id);
                              if (removed != null) {
                                showCaloraUndoPill(
                                  context,
                                  message: tr ? 'Öğün kaldırıldı' : 'Meal removed',
                                  undoLabel: tr ? 'Geri Al' : 'Undo',
                                  onUndo: () => state.restoreMeal(removed),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  )),

            const SizedBox(height: 6),

            // Clean Native Sponsored Card (Premium Monetization Slot)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.cBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr ? 'Sponsorlu • Doğal Öneri' : 'Sponsored • Native Ad',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.cInk3),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                        ),
                        child: Text(
                          tr ? 'Reklamsız Pro' : 'Go Ad-Free',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cEmerald),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Nordic Pure Whey & Omega-3', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.cInk)),
                  const SizedBox(height: 2),
                  Text(
                    tr ? 'Temiz içerikli günlük protein desteği. Calora üyelerine %20 indirim.' : 'Clean European protein & omega support. 20% off for Calora members.',
                    style: TextStyle(fontSize: 12, color: context.cInk2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniKcalTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniKcalTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11.5, color: context.cInk2)),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final int value;
  final int goal;
  final Color color;

  const _MacroBar({required this.label, required this.value, required this.goal, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = (value / (goal > 0 ? goal : 1)).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.cInk2)),
            Text('${value}g / ${goal}g', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.cInk)),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 5.5,
            backgroundColor: context.cSurface2,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
