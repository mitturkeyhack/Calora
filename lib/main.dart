import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/i18n.dart';
import 'core/theme.dart';
import 'screens/ai_scanner_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/fasting_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/run_screen.dart';
import 'state/calora_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const CaloraApp());
}

class CaloraApp extends StatefulWidget {
  const CaloraApp({super.key});

  @override
  State<CaloraApp> createState() => _CaloraAppState();
}

class _CaloraAppState extends State<CaloraApp> {
  final CaloraState _state = CaloraState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Calora',
          debugShowCheckedModeBanner: false,
          theme: CaloraTheme.light(),
          darkTheme: CaloraTheme.dark(),
          themeMode: _state.themeMode,
          home: _state.onboardingDone
              ? _CaloraMainShell(state: _state)
              : OnboardingScreen(state: _state),
        );
      },
    );
  }
}

class _CaloraMainShell extends StatelessWidget {
  final CaloraState state;

  const _CaloraMainShell({required this.state});

  @override
  Widget build(BuildContext context) {
    final tr = CaloraI18n.isTR(state.region);
    final screens = [
      HomeScreen(state: state),
      RunScreen(state: state),
      AiScannerScreen(state: state),
      FastingScreen(state: state),
      AnalyticsScreen(state: state),
    ];

    return Scaffold(
      backgroundColor: context.cBg,
      body: IndexedStack(
        index: state.currentTabIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.cSurface,
          border: Border(top: BorderSide(color: context.cBorder)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: tr ? 'Özet' : 'Home',
                  active: state.currentTabIndex == 0,
                  onTap: () => state.setTab(0),
                ),
                _NavItem(
                  icon: Icons.directions_run_rounded,
                  label: tr ? 'Koşu' : 'Run',
                  active: state.currentTabIndex == 1,
                  onTap: () => state.setTab(1),
                ),
                // Prominent Center AI Camera Scan Tab
                GestureDetector(
                  onTap: () => state.setTab(2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: CaloraColors.emerald.withValues(alpha: 0.32),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.center_focus_weak_rounded, color: Colors.white, size: 19),
                        const SizedBox(width: 5),
                        Text(
                          tr ? 'AI Tara' : 'Scan',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.timer_outlined,
                  label: tr ? 'Oruç' : 'Fast',
                  active: state.currentTabIndex == 3,
                  onTap: () => state.setTab(3),
                ),
                _NavItem(
                  icon: Icons.bar_chart_rounded,
                  label: tr ? 'Analiz' : 'Stats',
                  active: state.currentTabIndex == 4,
                  onTap: () => state.setTab(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? context.cEmerald : context.cInk3;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
