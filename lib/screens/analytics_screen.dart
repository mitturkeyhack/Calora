import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';

class AnalyticsScreen extends StatefulWidget {
  final CaloraState state;

  const AnalyticsScreen({super.key, required this.state});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedDay = 4;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tr = CaloraI18n.isTR(s.region);
    final days = tr ? ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'] : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final kcalVals = [1920, 2040, 1840, 1960, 1790, 2110, s.caloriesIn.clamp(1550, 2250)];

    final totalMacros = (s.proteinIn + s.carbsIn + s.fatIn).clamp(1, 9999);
    final pRatio = s.proteinIn / totalMacros;
    final cRatio = s.carbsIn / totalMacros;
    final fRatio = s.fatIn / totalMacros;

    // Personalized 2024 Compendium Walking/Running 30-Min Active Burn Table for user's real weight!
    final walkNormal = ScienceEngine.computeInstantBurn(
      activity: CardioActivity.walk,
      speedKmh: 4.5,
      gradeDecimal: 0.0,
      weightKg: s.currentWeightKg,
      durationSeconds: 1800,
    );
    final walkBrisk = ScienceEngine.computeInstantBurn(
      activity: CardioActivity.walk,
      speedKmh: 5.8,
      gradeDecimal: 0.0,
      weightKg: s.currentWeightKg,
      durationSeconds: 1800,
    );
    final walkHill = ScienceEngine.computeInstantBurn(
      activity: CardioActivity.walk,
      speedKmh: 5.0,
      gradeDecimal: 0.06,
      weightKg: s.currentWeightKg,
      durationSeconds: 1800,
    );
    final runSteady = ScienceEngine.computeInstantBurn(
      activity: CardioActivity.run,
      speedKmh: 9.5,
      gradeDecimal: 0.0,
      weightKg: s.currentWeightKg,
      durationSeconds: 1800,
    );

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tr ? 'Analiz & Grafikler' : 'Analytics & Charts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: context.cEmeraldSoft, borderRadius: BorderRadius.circular(999)),
                  child: Text('BMI ${s.targets.bmi.toStringAsFixed(1)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cEmerald)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Weekly Calorie Area Chart
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.cBorder),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr ? 'Haftalık Kalori Trendi' : 'Weekly Calorie Trend', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.cInk)),
                      Text(
                        '${days[_selectedDay]}: ${kcalVals[_selectedDay]} kcal',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: context.cEmerald),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTapUp: (d) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box == null) return;
                      final frac = (d.localPosition.dx / (box.size.width - 62)).clamp(0.0, 1.0);
                      setState(() => _selectedDay = (frac * 6).round().clamp(0, 6));
                    },
                    child: SizedBox(
                      height: 132,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: WeeklyCalorieChartPainter(
                          values: kcalVals,
                          labels: days,
                          selectedIndex: _selectedDay,
                          textColor: context.cInk2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Macro Split + Weight Target Row
            Row(
              children: [
                Expanded(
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
                        Text(tr ? 'Makro Dağılımı' : 'Macro Split', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.cInk)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            SizedBox(
                              width: 60,
                              height: 60,
                              child: CustomPaint(
                                painter: MacroDonutPainter(
                                  proteinRatio: pRatio,
                                  carbsRatio: cRatio,
                                  fatRatio: fRatio,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('P ${(pRatio * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: CaloraColors.emerald)),
                                Text('K ${(cRatio * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: CaloraColors.amber)),
                                Text('Y ${(fRatio * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: CaloraColors.coral)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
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
                        Text(tr ? 'Kilo Hedefi' : 'Weight Goal', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.cInk)),
                        const SizedBox(height: 8),
                        Text(
                          ScienceEngine.formatWeight(s.currentWeightKg, imperial: s.imperialUnits),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk),
                        ),
                        Text(
                          '→ ${ScienceEngine.formatWeight(s.targetWeightKg, imperial: s.imperialUnits)}',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.cEmerald),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.targets.estimatedWeeks > 0
                              ? (tr ? 'Tahmini: ~${s.targets.estimatedWeeks} hafta' : 'Est: ~${s.targets.estimatedWeeks} wks')
                              : (tr ? 'Hedef Koruma' : 'Maintaining'),
                          style: TextStyle(fontSize: 11.5, color: context.cInk2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Personalized 2024 Adult Compendium + ACSM Scientific Calorie Burn Guide!
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.cBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr ? 'Kişisel 30 Dk Yakım Rehberi (2024 MET)' : 'Your 30-Min Burn Guide (2024 MET)',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: context.cInk),
                        ),
                      ),
                      Text(
                        '${s.currentWeightKg.toStringAsFixed(0)} kg',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cEmerald),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr ? '2024 Compendium + ACSM eğim formülü (Aktif / Toplam kcal)' : '2024 Compendium + ACSM grade formula (Active / Total kcal)',
                    style: TextStyle(fontSize: 11.5, color: context.cInk2),
                  ),
                  const SizedBox(height: 10),
                  _BurnRefRow(icon: '🚶', title: tr ? 'Normal Yürüyüş (4.5 km/sa)' : 'Normal Walk (4.5 km/h)', met: '3.5 MET', active: walkNormal.activeKcal.round(), total: walkNormal.totalKcal.round()),
                  _BurnRefRow(icon: '⚡', title: tr ? 'Tempolu Yürüyüş (5.8 km/sa)' : 'Brisk Walk (5.8 km/h)', met: '4.8 MET', active: walkBrisk.activeKcal.round(), total: walkBrisk.totalKcal.round()),
                  _BurnRefRow(icon: '⛰️', title: tr ? 'Yokuş Yürüyüş (%6 eğim)' : 'Uphill Walk (6% grade)', met: '${walkHill.met.toStringAsFixed(1)} MET', active: walkHill.activeKcal.round(), total: walkHill.totalKcal.round()),
                  _BurnRefRow(icon: '🏃', title: tr ? 'Koşu (9.5 km/sa • 6\'19"/km)' : 'Running (9.5 km/h)', met: '${runSteady.met.toStringAsFixed(1)} MET', active: runSteady.activeKcal.round(), total: runSteady.totalKcal.round()),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 14-Day Consistency Heatmap
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.cBorder),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr ? '14 Günlük Tutarlılık' : '14-Day Consistency', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.cInk)),
                      Text(tr ? '%86 Başarı' : '86% Streak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cEmerald)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.5,
                    children: [0.9, 1.0, 0.7, 1.0, 0.4, 1.0, 1.0, 0.85, 1.0, 1.0, 0.9, 0.6, 1.0, 1.0]
                        .map((op) => Container(
                              decoration: BoxDecoration(
                                color: CaloraColors.emerald.withValues(alpha: op),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ))
                        .toList(),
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

class _BurnRefRow extends StatelessWidget {
  final String icon;
  final String title;
  final String met;
  final int active;
  final int total;

  const _BurnRefRow({
    required this.icon,
    required this.title,
    required this.met,
    required this.active,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.cInk)),
                Text(met, style: TextStyle(fontSize: 11, color: context.cInk2)),
              ],
            ),
          ),
          Text('$active / $total kcal', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: context.cEmerald)),
        ],
      ),
    );
  }
}
