import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/science_engine.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import 'onboarding_screen.dart';
import 'paywall_screen.dart';

class ProfileScreen extends StatelessWidget {
  final CaloraState state;

  const ProfileScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final tr = CaloraI18n.isTR(state.region);
        final initial = state.userName.isNotEmpty ? state.userName[0].toUpperCase() : 'K';

        return Scaffold(
          backgroundColor: context.cBg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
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
                      Text(
                        tr ? 'Profil & Ayarlar' : 'Profile & Settings',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // User Summary & BMI Card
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
                            Container(
                              width: 54,
                              height: 54,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(initial, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(state.userName, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: context.cInk)),
                                  Text(
                                    'BMI ${state.targets.bmi.toStringAsFixed(1)} • ${state.heightCm.round()} cm',
                                    style: TextStyle(fontSize: 12.5, color: context.cInk2),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => OnboardingScreen(state: state, isEditMode: true)),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.cEmerald,
                                side: const BorderSide(color: CaloraColors.emerald),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(tr ? 'Düzenle' : 'Edit', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _StatPill(
                              label: tr ? 'Mevcut' : 'Current',
                              value: ScienceEngine.formatWeight(state.currentWeightKg, imperial: state.imperialUnits),
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              label: tr ? 'Hedef' : 'Target',
                              value: ScienceEngine.formatWeight(state.targetWeightKg, imperial: state.imperialUnits),
                              accent: context.cEmerald,
                            ),
                            const SizedBox(width: 8),
                            _StatPill(
                              label: tr ? 'Günlük' : 'Daily',
                              value: '${state.targets.calories} kcal',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Region & Language Card (Auto-detected + Manual Override)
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
                        Text(tr ? 'Dil & Bölge (Besin Önceliği)' : 'Language & Region (Food Priority)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.cInk)),
                        const SizedBox(height: 4),
                        Text(
                          tr
                              ? 'Dil otomatik algılanır. Bölge seçimi kültür yemeklerini üstte sıralar ama tüm kültürler her zaman aranabilir.'
                              : 'Language auto-detects from device. Region prioritizes local dishes while keeping all cultures searchable.',
                          style: TextStyle(fontSize: 11.5, color: context.cInk2),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: AppRegion.values.map((r) {
                            final active = state.region == r;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: GestureDetector(
                                  onTap: () => state.setRegion(r),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 9),
                                    decoration: BoxDecoration(
                                      color: active ? CaloraColors.emerald : context.cSurface2,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      r == AppRegion.tr ? 'TR ₺' : (r == AppRegion.eu ? 'EU €' : 'US \$'),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: active ? Colors.white : context.cInk,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Preferences Toggles Card
                  Container(
                    decoration: BoxDecoration(
                      color: context.cSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: context.cBorder),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text(tr ? 'Koyu Tema (Dark Mode)' : 'Dark Theme', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.cInk)),
                          value: state.themeMode == ThemeMode.dark,
                          activeThumbColor: CaloraColors.emerald,
                          onChanged: (_) => state.toggleTheme(),
                        ),
                        Divider(height: 1, color: context.cBorder),
                        SwitchListTile(
                          title: Text(tr ? 'Ölçü Birimi: Imperial (lb / mi)' : 'Imperial Units (lb / mi)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.cInk)),
                          value: state.imperialUnits,
                          activeThumbColor: CaloraColors.emerald,
                          onChanged: (_) => state.toggleUnits(),
                        ),
                        Divider(height: 1, color: context.cBorder),
                        SwitchListTile(
                          title: Text(tr ? 'Akıllı Su Hatırlatıcıları' : 'Smart Water Reminders', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.cInk)),
                          value: state.notifWater,
                          activeThumbColor: CaloraColors.emerald,
                          onChanged: (_) => state.toggleBoolSetting('notifWater'),
                        ),
                        Divider(height: 1, color: context.cBorder),
                        SwitchListTile(
                          title: Text(tr ? 'Oruç Faz Bildirimleri' : 'Fasting Phase Alerts', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.cInk)),
                          value: state.notifFasting,
                          activeThumbColor: CaloraColors.emerald,
                          onChanged: (_) => state.toggleBoolSetting('notifFasting'),
                        ),
                        Divider(height: 1, color: context.cBorder),
                        SwitchListTile(
                          title: Text(tr ? 'Google Health Connect Senkronu' : 'Health Connect Sync', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.cInk)),
                          value: state.healthSync,
                          activeThumbColor: CaloraColors.emerald,
                          onChanged: (_) => state.toggleBoolSetting('healthSync'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Pro Membership Banner
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tr ? 'Calora Pro’ya Geç' : 'Upgrade to Calora Pro', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
                                Text(
                                  tr ? 'Reklamsız + Sınırsız AI Tarama • ${CaloraI18n.yearlyPrice(state.region)}/yıl' : 'Ad-free + Unlimited AI • ${CaloraI18n.yearlyPrice(state.region)}/yr',
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: Colors.white),
                        ],
                      ),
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

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _StatPill({required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 11.5, color: context.cInk2)),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: accent ?? context.cInk)),
          ],
        ),
      ),
    );
  }
}
