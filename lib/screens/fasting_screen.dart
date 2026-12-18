import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';

class FastingScreen extends StatelessWidget {
  final CaloraState state;

  const FastingScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final tr = CaloraI18n.isTR(state.region);
    final planHours = int.tryParse(state.fastingPlan.split(':').first) ?? 16;
    final progress = (state.fastingSeconds / (planHours * 3600.0)).clamp(0.0, 1.0);
    final currentHours = state.fastingSeconds / 3600.0;

    final phases = [
      ('0–4s', tr ? 'Kan Şekeri Dengesi' : 'Blood Sugar Stabilizes', currentHours >= 4, currentHours < 4),
      ('4–12s', tr ? 'Glikojen Tüketimi' : 'Glycogen Depletion', currentHours >= 12, currentHours >= 4 && currentHours < 12),
      ('12–16s', tr ? 'Aktif Yağ Yakımı (Ketoz)' : 'Active Fat Burn', currentHours >= 16, currentHours >= 12 && currentHours < 16),
      ('16s+', tr ? 'Hücresel Yenilenme (Otofaji)' : 'Autophagy Renewal', false, currentHours >= 16),
    ];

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
                Text(tr ? 'Aralıklı Oruç' : 'Intermittent Fasting', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: context.cAmberSoft, borderRadius: BorderRadius.circular(999)),
                  child: Text(tr ? '🔥 Yağ Yakımı' : '🔥 Fat Burn', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cAmber)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Protocol Selector + Clear Scientific Guide Box
            Row(
              children: ['14:10', '16:8', '18:6', '20:4'].map((p) {
                final active = state.fastingPlan == p;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () => state.setFastingPlan(p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? CaloraColors.amber : context.cSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: active ? CaloraColors.amber : context.cBorder),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: active ? Colors.white : context.cInk),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(color: context.cAmberSoft, borderRadius: BorderRadius.circular(14)),
              child: Text(
                '${state.fastingPlan}: ${CaloraI18n.fastingGuide(state.fastingPlan, state.region)}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.cInk),
              ),
            ),
            const SizedBox(height: 14),

            // Main Circular Fasting Timer
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: context.cBorder),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: 178,
                    height: 178,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(178, 178),
                          painter: RingGaugePainter(
                            progress: progress,
                            trackColor: context.cSurface2,
                            progressColor: CaloraColors.amber,
                            strokeWidth: 13,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tr ? 'GEÇEN SÜRE' : 'ELAPSED', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.cInk3)),
                            const SizedBox(height: 3),
                            Text(
                              ScienceEngine.formatDuration(state.fastingSeconds),
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                color: context.cInk,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${(progress * 100).round()}% • ${state.fastingPlan}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cAmber),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.toggleFasting,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: state.fastingActive ? CaloraColors.amber : CaloraColors.emerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        state.fastingActive ? (tr ? 'Orucu Duraklat' : 'Pause Fast') : (tr ? 'Orucu Başlat' : 'Start Fast'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4 Metabolic Phases Card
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
                  Text(tr ? 'Metabolik Fazlar' : 'Metabolic Phases', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.cInk)),
                  const SizedBox(height: 10),
                  ...phases.map((ph) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                        decoration: BoxDecoration(
                          color: ph.$4 ? context.cAmberSoft : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: ph.$3
                                    ? CaloraColors.emerald
                                    : ph.$4
                                        ? CaloraColors.amber
                                        : context.cSurface2,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                ph.$3 ? '✓' : (ph.$4 ? '●' : '○'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: (ph.$3 || ph.$4) ? Colors.white : context.cInk3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                ph.$2,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: ph.$4 ? FontWeight.w800 : FontWeight.w600,
                                  color: context.cInk,
                                ),
                              ),
                            ),
                            Text(ph.$1, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.cInk2)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
