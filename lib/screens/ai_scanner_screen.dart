import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';
import 'food_search_screen.dart';

class AiScannerScreen extends StatefulWidget {
  final CaloraState state;

  const AiScannerScreen({super.key, required this.state});

  @override
  State<AiScannerScreen> createState() => _AiScannerScreenState();
}

class _AiScannerScreenState extends State<AiScannerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _scanCtrl;
  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: source, maxWidth: 1024, imageQuality: 85);
      if (xfile != null && mounted) {
        setState(() => _capturedImage = File(xfile.path));
      }
    } catch (_) {}
  }

  void _logMeal() {
    final tr = CaloraI18n.isTR(widget.state.region);
    final entry = widget.state.logAiScannedMeal();
    showCaloraUndoPill(
      context,
      message: tr ? '✓ Günlüğe eklendi (+585 kcal)' : '✓ Logged to diary (+585 kcal)',
      undoLabel: tr ? 'Geri Al' : 'Undo',
      onUndo: () => widget.state.removeMeal(entry.id),
    );
  }

  Future<void> _watchRewardedVideo() async {
    final tr = CaloraI18n.isTR(widget.state.region);
    int sec = 5;
    Timer? timer;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (sec > 0) {
                setModalState(() => sec -= 1);
              } else {
                t.cancel();
              }
            });
            return Dialog(
              backgroundColor: const Color(0xFF0E1B16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                          child: Text(tr ? 'Ödüllü Video' : 'Rewarded Ad', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                        Text(
                          sec > 0 ? '${sec}s' : '✓',
                          style: const TextStyle(color: CaloraColors.emeraldGlow, fontSize: 14, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 34),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tr ? '+1 Ücretsiz AI Yemek Tarama' : '+1 Free AI Meal Scan',
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr ? 'Kısa sponsorlu önizleme tamamlanınca tarama hakkın anında açılır.' : 'Your free AI scan unlocks immediately once countdown completes.',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 12.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (5 - sec) / 5.0,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation(CaloraColors.emeraldGlow),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: sec > 0
                            ? null
                            : () {
                                timer?.cancel();
                                widget.state.grantRewardedScan();
                                Navigator.of(ctx).pop();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CaloraColors.emerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          sec > 0 ? (tr ? 'Ödüle $sec sn...' : 'Reward in ${sec}s...') : (tr ? '✓ Ödülü Al (+1 Tarama)' : '✓ Claim +1 Scan'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tr = CaloraI18n.isTR(s.region);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + Vector Search Button
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr ? 'AI Yemek Tarayıcı' : 'AI Meal Scanner', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk)),
                      Text(
                        tr ? 'Tabağı fotoğrafla, anında makro analizi al' : 'Snap your plate for instant macro breakdown',
                        style: TextStyle(fontSize: 12, color: context.cInk2),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => FoodSearchScreen(state: s)),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: context.cSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.cBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, size: 17, color: context.cEmerald),
                        const SizedBox(width: 5),
                        Text(tr ? 'Besin Ara' : 'Search', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.cInk)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Viewfinder + Animated Laser Beam + Food Pins
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 230,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _capturedImage != null
                        ? Image.file(_capturedImage!, fit: BoxFit.cover)
                        : Image.asset('assets/images/sample_meal.jpg', fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black.withValues(alpha: 0.25), Colors.transparent, Colors.black.withValues(alpha: 0.45)],
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _scanCtrl,
                      builder: (_, __) => Positioned(
                        top: 16 + _scanCtrl.value * 195,
                        left: 14,
                        right: 14,
                        child: Container(
                          height: 2.5,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Colors.transparent, CaloraColors.emeraldGlow, Colors.transparent]),
                            boxShadow: [BoxShadow(color: CaloraColors.emeraldGlow.withValues(alpha: 0.8), blurRadius: 10)],
                          ),
                        ),
                      ),
                    ),
                    const Positioned(top: 16, left: 14, child: _FoodPin(text: '🍅 Domates • 40')),
                    const Positioned(top: 44, right: 14, child: _FoodPin(text: '🥑 Avokado • 140', emerald: true)),
                    const Positioned(bottom: 46, left: 14, child: _FoodPin(text: '🐟 Somon • 280', emerald: true)),
                    const Positioned(bottom: 14, right: 14, child: _FoodPin(text: '🌾 Kinoa • 125')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Real Android Camera / Gallery Capture Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: Text(tr ? 'Kamera ile Çek' : 'Take Photo', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.cInk,
                      side: BorderSide(color: context.cBorder),
                      backgroundColor: context.cSurface,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: Text(tr ? 'Galeriden Seç' : 'From Gallery', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.cInk,
                      side: BorderSide(color: context.cBorder),
                      backgroundColor: context.cSurface,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Detected Macros Card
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr ? 'Akdeniz Somon & Kinoa Kasesi' : 'Mediterranean Salmon Bowl',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: context.cInk),
                            ),
                            Text('1 Porsiyon • ~380g • %97 AI', style: TextStyle(fontSize: 12, color: context.cInk2)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('585', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: context.cEmerald)),
                          Text('kcal', style: TextStyle(fontSize: 11.5, color: context.cInk3)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _MacroBox(val: '42g', label: 'Protein', color: CaloraColors.emerald),
                      const SizedBox(width: 8),
                      _MacroBox(val: '36g', label: tr ? 'Karb' : 'Carbs', color: CaloraColors.amber),
                      const SizedBox(width: 8),
                      _MacroBox(val: '28g', label: tr ? 'Yağ' : 'Fat', color: CaloraColors.coral),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _logMeal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CaloraColors.emerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        tr ? 'Öğünü Günlüğe Ekle (+585 kcal)' : 'Log Meal (+585 kcal)',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Rewarded Ad Extra Scan Card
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
                      Text(tr ? 'Kalan Ücretsiz AI Tarama' : 'Free AI Scans Left', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.cInk2)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(color: context.cAmberSoft, borderRadius: BorderRadius.circular(8)),
                        child: Text('${s.freeScansLeft} / 2', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: context.cAmber)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _watchRewardedVideo,
                      icon: const Icon(Icons.play_circle_fill_rounded, size: 19),
                      label: Text(
                        tr ? 'Kısa Video İzle → +1 AI Tarama Kazan' : 'Watch Short Video → +1 AI Scan',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CaloraColors.amber,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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

class _FoodPin extends StatelessWidget {
  final String text;
  final bool emerald;

  const _FoodPin({required this.text, this.emerald = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: emerald ? const Color(0xE60E9F6E) : const Color(0xCC0F1714),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
    );
  }
}

class _MacroBox extends StatelessWidget {
  final String val;
  final String label;
  final Color color;

  const _MacroBox({required this.val, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
            Text(label, style: TextStyle(fontSize: 11.5, color: context.cInk2)),
          ],
        ),
      ),
    );
  }
}
