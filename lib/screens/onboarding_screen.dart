import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';

class OnboardingScreen extends StatefulWidget {
  final CaloraState state;
  final bool isEditMode;

  const OnboardingScreen({
    super.key,
    required this.state,
    this.isEditMode = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _curWeightCtrl;
  late TextEditingController _targetWeightCtrl;
  late TextEditingController _heightCtrl;
  late GoalType _goal;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.state.userName);
    _curWeightCtrl = TextEditingController(text: widget.state.currentWeightKg.toStringAsFixed(1));
    _targetWeightCtrl = TextEditingController(text: widget.state.targetWeightKg.toStringAsFixed(1));
    _heightCtrl = TextEditingController(text: widget.state.heightCm.round().toString());
    _goal = widget.state.goalType;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _curWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  double get _curW => double.tryParse(_curWeightCtrl.text.replaceAll(',', '.')) ?? widget.state.currentWeightKg;
  double get _tarW => double.tryParse(_targetWeightCtrl.text.replaceAll(',', '.')) ?? widget.state.targetWeightKg;
  double get _hCm => double.tryParse(_heightCtrl.text.replaceAll(',', '.')) ?? widget.state.heightCm;

  void _syncGoalFromWeights() {
    setState(() {
      if (_tarW < _curW - 0.5) {
        _goal = GoalType.lose;
      } else if (_tarW > _curW + 0.5) {
        _goal = GoalType.gain;
      } else {
        _goal = GoalType.maintain;
      }
    });
  }

  void _submit() {
    widget.state.completeOnboarding(
      name: _nameCtrl.text,
      currentW: _curW.clamp(38.0, 220.0),
      targetW: _tarW.clamp(38.0, 220.0),
      height: _hCm.clamp(130.0, 225.0),
      goal: _goal,
    );
    if (widget.isEditMode && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = CaloraI18n.isTR(widget.state.region);
    final preview = ScienceEngine.computeDailyTargets(
      currentWeightKg: _curW,
      targetWeightKg: _tarW,
      heightCm: _hCm,
      goalType: _goal,
    );

    return Scaffold(
      backgroundColor: context.cBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand Top Bar
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset('assets/images/calora_icon.png', width: 44, height: 44, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Calora', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk)),
                        Text(
                          tr ? 'Kişisel Sağlık & Koşu Planı' : 'Personal Health & Run Plan',
                          style: TextStyle(fontSize: 12, color: context.cInk2),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isEditMode)
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, color: context.cInk),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                tr ? 'Kişisel Sağlık Planını Oluştur' : 'Build Your Personal Plan',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.15, color: context.cInk),
              ),
              const SizedBox(height: 6),
              Text(
                tr
                    ? 'Bilgilerine göre günlük kalori, su ve hedef süreni bilimsel Mifflin-St Jeor formülüyle hesaplayalım.'
                    : 'We calculate your exact daily calories, hydration, and timeline with Mifflin-St Jeor science.',
                style: TextStyle(fontSize: 13, color: context.cInk2, height: 1.4),
              ),
              const SizedBox(height: 20),

              // Input Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.cBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr ? 'Adın' : 'Your Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.cInk2)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameCtrl,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: context.cInk),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: context.cSurface2,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _NumberBox(
                            label: tr ? 'Mevcut (kg)' : 'Current (kg)',
                            controller: _curWeightCtrl,
                            onChanged: _syncGoalFromWeights,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _NumberBox(
                            label: tr ? 'Hedef (kg)' : 'Target (kg)',
                            controller: _targetWeightCtrl,
                            accentColor: context.cEmerald,
                            onChanged: _syncGoalFromWeights,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _NumberBox(
                            label: tr ? 'Boy (cm)' : 'Height (cm)',
                            controller: _heightCtrl,
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Goal Pills
              Row(
                children: [
                  _GoalChip(
                    label: tr ? '🔥 Kilo Ver' : '🔥 Lose Fat',
                    active: _goal == GoalType.lose,
                    onTap: () => setState(() => _goal = GoalType.lose),
                  ),
                  const SizedBox(width: 8),
                  _GoalChip(
                    label: tr ? '⚖️ Form Koru' : '⚖️ Maintain',
                    active: _goal == GoalType.maintain,
                    onTap: () => setState(() => _goal = GoalType.maintain),
                  ),
                  const SizedBox(width: 8),
                  _GoalChip(
                    label: tr ? '💪 Kas Kazan' : '💪 Build',
                    active: _goal == GoalType.gain,
                    onTap: () => setState(() => _goal = GoalType.gain),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Live Calculated Plan Preview Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cEmeraldSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: CaloraColors.emerald.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr ? 'Hesaplanan Günlük Planın' : 'Your Science-Backed Plan',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.cEmerald),
                        ),
                        Text(
                          preview.estimatedWeeks > 0
                              ? (tr ? '~${preview.estimatedWeeks} hafta' : '~${preview.estimatedWeeks} wks')
                              : (tr ? 'Denge Modu' : 'Balanced'),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.cInk),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _PlanStat(value: '${preview.calories}', label: 'kcal / gün', color: context.cEmerald),
                        const SizedBox(width: 8),
                        _PlanStat(value: '${(preview.waterMl / 1000).toStringAsFixed(2)} L', label: tr ? 'Su Hedefi' : 'Water', color: context.cWater),
                        const SizedBox(width: 8),
                        _PlanStat(value: '${preview.proteinG}g', label: 'Protein', color: context.cAmber),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // CTA Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CaloraColors.emerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 2,
                  ),
                  child: Text(
                    widget.isEditMode
                        ? (tr ? 'Planımı Güncelle ✓' : 'Update My Plan ✓')
                        : (tr ? 'Planımı Oluştur & Başla →' : 'Create My Plan & Start →'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Color? accentColor;
  final VoidCallback onChanged;

  const _NumberBox({
    required this.label,
    required this.controller,
    this.accentColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accentColor ?? context.cInk2)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => onChanged(),
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: accentColor ?? context.cInk),
          decoration: InputDecoration(
            filled: true,
            fillColor: context.cSurface2,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class _GoalChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _GoalChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? CaloraColors.emerald : context.cSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? CaloraColors.emerald : context.cBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : context.cInk,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _PlanStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _PlanStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: context.cSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11.5, color: context.cInk2)),
          ],
        ),
      ),
    );
  }
}
