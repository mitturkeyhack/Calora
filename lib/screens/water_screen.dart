import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';

class WaterScreen extends StatefulWidget {
  final CaloraState state;

  const WaterScreen({super.key, required this.state});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> with SingleTickerProviderStateMixin {
  late AnimationController _waveCtrl;
  double _sphereScale = 1.0;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..repeat();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  void _addWithPop(int ml) {
    widget.state.addWater(ml); // Silent haptic, zero toast!
    setState(() => _sphereScale = 1.06);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _sphereScale = 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        final tr = CaloraI18n.isTR(s.region);
        final pct = ((s.waterMl / s.targets.waterMl) * 100).round().clamp(0, 100);
        final fill = (s.waterMl / s.targets.waterMl).clamp(0.05, 1.0);

        final week = [
          ('Pzt', 2.2, false),
          ('Sal', 2.5, false),
          ('Çar', 1.9, false),
          ('Per', 2.6, false),
          ('Cum', 2.3, false),
          ('Cmt', 2.1, false),
          (tr ? 'Bugün' : 'Today', s.waterMl / 1000.0, true),
        ];

        return Scaffold(
          backgroundColor: context.cBg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: context.cSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: context.cBorder),
                          ),
                          child: Icon(Icons.arrow_back_rounded, size: 20, color: context.cInk),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr ? 'Hidrasyon Merkezi' : 'Hydration Hub', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: context.cInk)),
                            Text(
                              '${tr ? 'Günlük Hedef' : 'Daily Goal'}: ${(s.targets.waterMl / 1000).toStringAsFixed(2)} L (${s.currentWeightKg.toStringAsFixed(0)}kg × 33ml)',
                              style: TextStyle(fontSize: 11.5, color: context.cInk2),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: context.cWaterSoft, borderRadius: BorderRadius.circular(999)),
                        child: Text('$pct%', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: context.cWater)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Animated Wave Sphere Card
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
                        AnimatedScale(
                          scale: _sphereScale,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutBack,
                          child: Container(
                            width: 186,
                            height: 186,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.cSurface2,
                              border: Border.all(color: context.cWaterSoft, width: 5),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: _waveCtrl,
                                  builder: (_, __) => CustomPaint(
                                    size: const Size(176, 176),
                                    painter: WaterWavePainter(
                                      fillFraction: fill,
                                      phase: _waveCtrl.value * 2 * math.pi,
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${s.waterMl} ml',
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        color: pct > 52 ? Colors.white : context.cInk,
                                      ),
                                    ),
                                    Text(
                                      '/ ${s.targets.waterMl} ml',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: pct > 52 ? Colors.white.withValues(alpha: 0.9) : context.cInk2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Quick Add Buttons (Silent Haptic + Smooth Wave Fill)
                        Row(
                          children: [
                            _DrinkBtn(icon: '💧', label: tr ? 'Su' : 'Water', ml: 250, onTap: () => _addWithPop(250)),
                            const SizedBox(width: 8),
                            _DrinkBtn(icon: '🍶', label: tr ? 'Matara' : 'Bottle', ml: 500, onTap: () => _addWithPop(500)),
                            const SizedBox(width: 8),
                            _DrinkBtn(icon: '🍵', label: tr ? 'Çay' : 'Tea', ml: 200, onTap: () => _addWithPop(200)),
                            const SizedBox(width: 8),
                            _DrinkBtn(icon: '☕', label: tr ? 'Kahve' : 'Coffee', ml: 150, onTap: () => _addWithPop(150)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 7-Day Hydration Chart
                  Container(
                    padding: const EdgeInsets.all(16),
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
                            Text(tr ? 'Son 7 Günlük Su Tüketimi' : '7-Day Hydration', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.cInk)),
                            Text('${(s.targets.waterMl / 1000).toStringAsFixed(2)} L', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cWater)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 126,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: week.map((item) {
                              final frac = (item.$2 / 3.2).clamp(0.08, 1.0);
                              return Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 260),
                                      width: 24,
                                      height: 92 * frac,
                                      decoration: BoxDecoration(
                                        color: item.$3 ? CaloraColors.water : context.cWaterSoft,
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.$1,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: item.$3 ? FontWeight.w800 : FontWeight.w600,
                                        color: item.$3 ? context.cWater : context.cInk3,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DrinkBtn extends StatelessWidget {
  final String icon;
  final String label;
  final int ml;
  final VoidCallback onTap;

  const _DrinkBtn({required this.icon, required this.label, required this.ml, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Text(icon, style: const TextStyle(fontSize: 19)),
              const SizedBox(height: 2),
              Text('+$ml', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: context.cInk)),
              Text(label, style: TextStyle(fontSize: 11.5, color: context.cInk2)),
            ],
          ),
        ),
      ),
    );
  }
}
