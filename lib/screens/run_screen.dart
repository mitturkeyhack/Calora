import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';
import 'run_lock_screen.dart';

class RunScreen extends StatefulWidget {
  final CaloraState state;

  const RunScreen({super.key, required this.state});

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _openLockScreen() async {
    await widget.state.ensureRunActive();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RunLockScreen(state: widget.state)),
    );
  }

  Future<void> _finishRun() async {
    final tr = CaloraI18n.isTR(widget.state.region);
    final burned = await widget.state.finishRunAndSync();
    if (!mounted) return;
    widget.state.setTab(0);
    showCaloraUndoPill(
      context,
      message: tr ? '✓ Koşu kaydedildi (+$burned aktif kcal)' : '✓ Workout saved (+$burned active kcal)',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tr = CaloraI18n.isTR(s.region);

    final gpsBadgeText = s.runActive
        ? (tr ? 'Akıllı GPS • ±${s.gpsAccuracyM}m' : 'Smart GPS • ±${s.gpsAccuracyM}m')
        : (tr ? 'Akıllı GPS Hazır' : 'Smart GPS Ready');

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Title + GPS Precision + 1-Tap OLED Lock Button (ZERO ADS!)
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr ? 'Koşu & Kardiyo' : 'Run & Cardio',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: context.cEmeraldSoft, borderRadius: BorderRadius.circular(999)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: s.runActive ? CaloraColors.emerald : CaloraColors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(gpsBadgeText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cEmerald)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: _openLockScreen,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: context.cSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.cBorder),
                    ),
                    child: Icon(Icons.lock_outline_rounded, size: 18, color: context.cInk),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Activity Switcher (Run / Walk / Cycle — 2024 Compendium)
            Row(
              children: [
                _ActivityBtn(
                  icon: '🏃',
                  label: tr ? 'Koşu' : 'Run',
                  active: s.runActivity == CardioActivity.run,
                  onTap: () => s.setRunActivity(CardioActivity.run),
                ),
                const SizedBox(width: 8),
                _ActivityBtn(
                  icon: '🚶',
                  label: tr ? 'Yürüyüş' : 'Walk',
                  active: s.runActivity == CardioActivity.walk,
                  onTap: () => s.setRunActivity(CardioActivity.walk),
                ),
                const SizedBox(width: 8),
                _ActivityBtn(
                  icon: '🚴',
                  label: tr ? 'Bisiklet' : 'Cycle',
                  active: s.runActivity == CardioActivity.cycle,
                  onTap: () => s.setRunActivity(CardioActivity.cycle),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tactical Vector GPS Route Map
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 196,
                decoration: BoxDecoration(border: Border.all(color: context.cBorder), borderRadius: BorderRadius.circular(24)),
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, __) => CustomPaint(
                        size: const Size(double.infinity, 196),
                        painter: GpsMapPainter(
                          points: s.gpsPoints,
                          isDark: context.isDark,
                          isActive: s.runActive,
                          pulsePhase: _pulseCtrl.value,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: context.cSurface.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '↗ +${s.runElevationM.round()}m ${tr ? 'Rakım' : 'Elev'}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.cInk),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xD9121815),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '⚡ ${s.runCurrentMet.toStringAsFixed(1)} MET • ${s.runCadence} spm',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Live Pro Telemetry Card (Active + Total Scientific Calories)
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr ? 'GEÇEN SÜRE' : 'ELAPSED TIME', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.cInk2)),
                          const SizedBox(height: 2),
                          Text(
                            ScienceEngine.formatDuration(s.runSeconds),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: context.cInk,
                              height: 1.05,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tr ? 'Aktif / Toplam (${s.currentWeightKg.toStringAsFixed(0)}kg)' : 'Active / Total (${s.currentWeightKg.toStringAsFixed(0)}kg)',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.cInk2),
                          ),
                          Text(
                            '${s.runActiveKcal.round()} / ${s.runTotalKcal.round()} kcal',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: context.cCoral),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 4 Telemetry Metrics
                  Row(
                    children: [
                      Expanded(
                        child: _TelemetryTile(
                          label: tr ? 'Mesafe' : 'Distance',
                          value: ScienceEngine.formatDist(s.runDistanceKm, imperial: s.imperialUnits),
                          valueColor: context.cEmerald,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _TelemetryTile(
                          label: tr ? 'Anlık Tempo' : 'Current Pace',
                          value: ScienceEngine.formatPace(s.runInstPaceSec, imperial: s.imperialUnits),
                          valueColor: context.cWater,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _TelemetryTile(
                          label: tr ? 'Ort. Tempo' : 'Avg Pace',
                          value: ScienceEngine.formatPace(s.runAvgPaceSec, imperial: s.imperialUnits),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _TelemetryTile(
                          label: s.runActivity == CardioActivity.cycle ? (tr ? 'Kadans' : 'Cadence') : (tr ? 'Adım' : 'Steps'),
                          value: s.runActivity == CardioActivity.cycle ? '${s.runCadence} rpm' : '${s.runSteps}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Primary Controls
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: s.toggleRun,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: s.runActive ? CaloraColors.amber : CaloraColors.emerald,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(
                            s.runActive
                                ? (tr ? '⏸ Duraklat' : '⏸ Pause')
                                : (tr ? '▶ Koşuyu Başlat' : '▶ Start Run'),
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _finishRun,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.cEmeraldSoft,
                            foregroundColor: context.cEmerald,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(
                            tr ? '✓ Bitir & Kaydet' : '✓ Finish & Save',
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Dual-Layer Pace & Elevation Profile Chart
            Container(
              padding: const EdgeInsets.all(14),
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
                      Text(
                        tr ? 'Tempo & Rakım Profili' : 'Pace & Elevation Profile',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.cInk),
                      ),
                      Row(
                        children: [
                          _DotLegend(color: CaloraColors.emerald, label: tr ? 'Tempo' : 'Pace'),
                          const SizedBox(width: 10),
                          _DotLegend(color: CaloraColors.water, label: tr ? 'Rakım' : 'Elev'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 96,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: PaceElevationPainter(
                        paceSec: s.paceHistory,
                        elevM: s.elevHistory,
                        labelColor: context.cInk3,
                      ),
                    ),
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

class _ActivityBtn extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ActivityBtn({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? CaloraColors.emerald : context.cSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? CaloraColors.emerald : context.cBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: active ? Colors.white : context.cInk)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TelemetryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _TelemetryTile({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: context.cInk2)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: valueColor ?? context.cInk,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _DotLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
