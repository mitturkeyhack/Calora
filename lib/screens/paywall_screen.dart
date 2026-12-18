import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';

class PaywallScreen extends StatefulWidget {
  final CaloraState state;

  const PaywallScreen({super.key, required this.state});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _yearly = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tr = CaloraI18n.isTR(s.region);

    final perks = tr
        ? [
            'Sınırsız AI Yemek Fotoğrafı & Barkod Tarama',
            'Gelişmiş 2024 MET GPS Koşu & Eğim Analizi',
            '%100 Reklamsız, Ultra Hızlı Deneyim',
            '30 Günlük Makro, Su & Aralıklı Oruç Raporları',
          ]
        : [
            'Unlimited AI Meal Photo & Barcode Scans',
            'Pro 2024 MET GPS Run & Grade Analytics',
            '100% Ad-Free, Distraction-Free Experience',
            'Deep 30-Day Macro, Water & Fasting Reports',
          ];

    return Scaffold(
      backgroundColor: context.cBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset('assets/images/calora_icon.png', width: 34, height: 34, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text('CALORA PRO', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: context.cInk),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                tr ? 'Hedefine 2x Daha Hızlı Ulaş' : 'Reach Your Goal 2x Faster',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.15, color: context.cInk),
              ),
              const SizedBox(height: 6),
              Text(
                tr
                    ? 'Sınırsız AI fotoğraf analizi, detaylı GPS verileri ve %100 reklamsız premium deneyim.'
                    : 'Unlimited AI photo analysis, pro GPS telemetry, and 100% ad-free experience.',
                style: TextStyle(fontSize: 13, color: context.cInk2, height: 1.4),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.cBorder),
                ),
                child: Column(
                  children: perks
                      .map((p) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(color: CaloraColors.emerald, shape: BoxShape.circle),
                                  alignment: Alignment.center,
                                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(p, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.cInk))),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Yearly Plan Card
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _yearly = true);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _yearly ? context.cEmeraldSoft : context.cSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _yearly ? CaloraColors.emerald : context.cBorder, width: _yearly ? 2 : 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(tr ? 'Yıllık Plan' : 'Yearly Plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: context.cInk)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: CaloraColors.emerald, borderRadius: BorderRadius.circular(6)),
                                child: Text(tr ? '%58 İNDİRİM' : 'SAVE 58%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(CaloraI18n.yearlyMonthlyEq(s.region), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.cEmerald)),
                        ],
                      ),
                      Text(CaloraI18n.yearlyPrice(s.region), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.cInk)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Monthly Plan Card
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _yearly = false);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: !_yearly ? context.cEmeraldSoft : context.cSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: !_yearly ? CaloraColors.emerald : context.cBorder, width: !_yearly ? 2 : 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr ? 'Aylık Plan' : 'Monthly Plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.cInk)),
                      Text(CaloraI18n.monthlyPrice(s.region), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: context.cInk)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.of(context).pop();
                    showCaloraUndoPill(
                      context,
                      message: tr ? '✓ Calora Pro önizleme aktif edildi' : '✓ Calora Pro preview activated',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CaloraColors.emerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: Text(
                    tr ? '3 Gün Ücretsiz Başlat' : 'Start 3-Day Free Trial',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  tr ? 'Şeffaf fiyatlandırma • İstediğin an tek tıkla iptal.' : 'Transparent pricing • Cancel anytime in 1 tap.',
                  style: TextStyle(fontSize: 12, color: context.cInk2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
