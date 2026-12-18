import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../state/calora_state.dart';

/// Sleek bottom dark-glass Undo pill (Zero noisy top toast banners!)
void showCaloraUndoPill(
  BuildContext context, {
  required String message,
  String? undoLabel,
  VoidCallback? onUndo,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 8,
      backgroundColor: const Color(0xEB121815),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: Color(0x22FFFFFF)),
      ),
      duration: const Duration(seconds: 3),
      content: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onUndo != null && undoLabel != null)
            GestureDetector(
              onTap: () {
                messenger.hideCurrentSnackBar();
                onUndo();
              },
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text(
                  undoLabel,
                  style: const TextStyle(
                    color: CaloraColors.emeraldGlow,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// 1. Circular Progress Ring (Calories & Fasting)
class RingGaugePainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  RingGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    this.strokeWidth = 12,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progPaint,
    );
  }

  @override
  bool shouldRepaint(covariant RingGaugePainter old) =>
      old.progress != progress || old.progressColor != progressColor || old.trackColor != trackColor;
}

/// 2. Animated Dual-Layer Water Wave Sphere
class WaterWavePainter extends CustomPainter {
  final double fillFraction;
  final double phase;

  WaterWavePainter({required this.fillFraction, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final clipPath = Path()..addOval(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.clipPath(clipPath);

    final baseHeight = size.height * (1.0 - fillFraction.clamp(0.05, 0.96));

    // Back lighter wave
    final pathBack = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = baseHeight + math.sin((x / size.width * 2 * math.pi) + phase + 1.4) * 6.5;
      pathBack.lineTo(x, y);
    }
    pathBack
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(pathBack, Paint()..color = CaloraColors.waterLight.withValues(alpha: 0.55));

    // Front rich water wave
    final pathFront = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = baseHeight + math.sin((x / size.width * 2 * math.pi) + phase) * 5.5;
      pathFront.lineTo(x, y);
    }
    pathFront
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(pathFront, Paint()..color = CaloraColors.water.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(covariant WaterWavePainter old) =>
      old.fillFraction != fillFraction || old.phase != phase;
}

/// 3. Tactical Vector GPS Route Map
class GpsMapPainter extends CustomPainter {
  final List<GpsTrackPoint> points;
  final bool isDark;
  final bool isActive;
  final double pulsePhase;

  GpsMapPainter({
    required this.points,
    required this.isDark,
    required this.isActive,
    required this.pulsePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final land = isDark ? const Color(0xFF141B18) : const Color(0xFFE7EDE8);
    final park = isDark ? const Color(0xFF1A2A22) : const Color(0xFFD5E6D9);
    final water = isDark ? const Color(0xFF132632) : const Color(0xFFCDE2F0);
    final road = isDark ? const Color(0xFF242E2A) : Colors.white;

    canvas.drawRect(Offset.zero & size, Paint()..color = land);

    // Bay / Water contour
    final bay = Path()
      ..moveTo(size.width * 0.72, 0)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.35, size.width * 0.73, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.70, size.height * 0.85, size.width * 0.82, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(bay, Paint()..color = water);

    // Park patches
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.05, size.height * 0.08, size.width * 0.36, size.height * 0.45),
      Paint()..color = park,
    );
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.38, size.height * 0.54, size.width * 0.28, size.height * 0.38),
      Paint()..color = park,
    );

    // Subtle roads
    final roadPaint = Paint()
      ..color = road.withValues(alpha: 0.85)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, size.height * 0.28), Offset(size.width * 0.72, size.height * 0.22), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.68), Offset(size.width * 0.74, size.height * 0.64), roadPaint);
    canvas.drawLine(Offset(size.width * 0.26, 0), Offset(size.width * 0.29, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.52, 0), Offset(size.width * 0.49, size.height), roadPaint);

    // Route path (real GPS points when >= 2, else sleek preview track)
    final route = Path();
    Offset startPt;
    Offset endPt;

    if (points.length >= 2) {
      double minLat = points.first.lat, maxLat = points.first.lat;
      double minLon = points.first.lon, maxLon = points.first.lon;
      for (final p in points) {
        if (p.lat < minLat) minLat = p.lat;
        if (p.lat > maxLat) maxLat = p.lat;
        if (p.lon < minLon) minLon = p.lon;
        if (p.lon > maxLon) maxLon = p.lon;
      }
      final spanLat = math.max(0.0004, maxLat - minLat);
      final spanLon = math.max(0.0004, maxLon - minLon);
      final mapped = points.map((p) {
        final x = size.width * 0.14 + ((p.lon - minLon) / spanLon) * size.width * 0.62;
        final y = size.height * 0.82 - ((p.lat - minLat) / spanLat) * size.height * 0.64;
        return Offset(x, y);
      }).toList();
      route.moveTo(mapped.first.dx, mapped.first.dy);
      for (int i = 1; i < mapped.length; i++) {
        route.lineTo(mapped[i].dx, mapped[i].dy);
      }
      startPt = mapped.first;
      endPt = mapped.last;
    } else {
      startPt = Offset(size.width * 0.14, size.height * 0.80);
      endPt = Offset(size.width * 0.56, size.height * 0.72);
      route
        ..moveTo(startPt.dx, startPt.dy)
        ..cubicTo(
          size.width * 0.22, size.height * 0.56,
          size.width * 0.30, size.height * 0.28,
          size.width * 0.48, size.height * 0.30,
        )
        ..cubicTo(
          size.width * 0.64, size.height * 0.32,
          size.width * 0.68, size.height * 0.64,
          endPt.dx, endPt.dy,
        );
    }

    canvas.drawPath(
      route,
      Paint()
        ..color = CaloraColors.emerald.withValues(alpha: 0.24)
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      route,
      Paint()
        ..color = CaloraColors.emerald
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Start marker
    canvas.drawCircle(startPt, 6, Paint()..color = Colors.white);
    canvas.drawCircle(startPt, 4, Paint()..color = const Color(0xFF121815));

    // Pulsing live runner beacon
    if (isActive) {
      final pulseR = 8 + pulsePhase * 14;
      canvas.drawCircle(
        endPt,
        pulseR,
        Paint()..color = CaloraColors.emeraldGlow.withValues(alpha: (1 - pulsePhase) * 0.6),
      );
    }
    canvas.drawCircle(endPt, 7.5, Paint()..color = Colors.white);
    canvas.drawCircle(endPt, 5, Paint()..color = CaloraColors.emerald);
  }

  @override
  bool shouldRepaint(covariant GpsMapPainter old) =>
      old.points.length != points.length ||
      old.isDark != isDark ||
      old.isActive != isActive ||
      old.pulsePhase != pulsePhase;
}

/// 4. Dual-Layer Pace + Elevation Telemetry Graph
class PaceElevationPainter extends CustomPainter {
  final List<double> paceSec;
  final List<double> elevM;
  final Color labelColor;

  PaceElevationPainter({
    required this.paceSec,
    required this.elevM,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartH = size.height - 20;
    final stepX = (size.width - 28) / math.max(1, paceSec.length - 1);

    final elevPath = Path();
    final pacePath = Path();
    final paceOffsets = <Offset>[];

    for (int i = 0; i < paceSec.length; i++) {
      final x = 14 + i * stepX;
      final py = (chartH - ((400 - paceSec[i]) / 90) * (chartH - 12)).clamp(8.0, chartH - 6);
      final ey = (chartH - (elevM[i % elevM.length] / 60) * (chartH - 18)).clamp(14.0, chartH);
      paceOffsets.add(Offset(x, py));
      if (i == 0) {
        pacePath.moveTo(x, py);
        elevPath.moveTo(x, ey);
      } else {
        pacePath.lineTo(x, py);
        elevPath.lineTo(x, ey);
      }
    }

    elevPath
      ..lineTo(14 + (paceSec.length - 1) * stepX, chartH)
      ..lineTo(14, chartH)
      ..close();

    canvas.drawPath(elevPath, Paint()..color = CaloraColors.water.withValues(alpha: 0.16));
    canvas.drawPath(
      pacePath,
      Paint()
        ..color = CaloraColors.emerald
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (int i = 0; i < paceOffsets.length; i++) {
      final pt = paceOffsets[i];
      canvas.drawCircle(pt, 4, Paint()..color = CaloraColors.emerald);
      canvas.drawCircle(pt, 2, Paint()..color = Colors.white);
      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}K',
          style: TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pt.dx - tp.width / 2, chartH + 4));
    }
  }

  @override
  bool shouldRepaint(covariant PaceElevationPainter old) => false;
}

/// 5. Weekly Calorie Area Chart
class WeeklyCalorieChartPainter extends CustomPainter {
  final List<int> values;
  final List<String> labels;
  final int selectedIndex;
  final Color textColor;

  WeeklyCalorieChartPainter({
    required this.values,
    required this.labels,
    required this.selectedIndex,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartH = size.height - 22;
    final stepX = (size.width - 32) / math.max(1, values.length - 1);
    final pts = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = 16 + i * stepX;
      final norm = ((values[i] - 1500) / 800.0).clamp(0.05, 0.95);
      final y = chartH - norm * (chartH - 12);
      pts.add(Offset(x, y));
    }

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      line.lineTo(pts[i].dx, pts[i].dy);
    }

    final area = Path.from(line)
      ..lineTo(pts.last.dx, chartH)
      ..lineTo(pts.first.dx, chartH)
      ..close();

    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [CaloraColors.emerald.withValues(alpha: 0.34), CaloraColors.emerald.withValues(alpha: 0.0)],
    ).createShader(Rect.fromLTWH(0, 0, size.width, chartH));

    canvas.drawPath(area, Paint()..shader = shader);
    canvas.drawPath(
      line,
      Paint()
        ..color = CaloraColors.emerald
        ..strokeWidth = 2.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (int i = 0; i < pts.length; i++) {
      final isSel = i == selectedIndex;
      canvas.drawCircle(pts[i], isSel ? 5.5 : 3.5, Paint()..color = CaloraColors.emerald);
      if (!isSel) {
        canvas.drawCircle(pts[i], 2.0, Paint()..color = Colors.white);
      }
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: isSel ? CaloraColors.emerald : textColor,
            fontSize: 11.5,
            fontWeight: isSel ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pts[i].dx - tp.width / 2, chartH + 4));
    }
  }

  @override
  bool shouldRepaint(covariant WeeklyCalorieChartPainter old) => old.selectedIndex != selectedIndex;
}

/// 6. Macro Donut Chart
class MacroDonutPainter extends CustomPainter {
  final double proteinRatio;
  final double carbsRatio;
  final double fatRatio;

  MacroDonutPainter({
    required this.proteinRatio,
    required this.carbsRatio,
    required this.fatRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(6, 6, size.width - 12, size.height - 12);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.butt;

    double start = -math.pi / 2;
    void drawSeg(double frac, Color c) {
      paint.color = c;
      final sweep = 2 * math.pi * frac;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }

    drawSeg(proteinRatio, CaloraColors.emerald);
    drawSeg(carbsRatio, CaloraColors.amber);
    drawSeg(fatRatio, CaloraColors.coral);
  }

  @override
  bool shouldRepaint(covariant MacroDonutPainter old) =>
      old.proteinRatio != proteinRatio || old.carbsRatio != carbsRatio;
}
