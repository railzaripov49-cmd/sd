import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/server.dart';
import '../theme/app_theme.dart';
import 'world_land_mask.dart';

// Геометрия сверена со скриншотами Blook:
//  - шаг сетки 2 градуса, проекция равнопромежуточная;
//  - по ширине экрана умещается ~103.85 точки;
//  - у левого края экрана колонка №24 (долгота ~ -131);
//  - карта обрезана сверху на строке 19 (широта ~51 с.ш.) и гаснет к низу.
const int kMapFirstRow = 19;
const int kMapLastRow = 69;
const int kMapLeftCol = 24;
const double kMapColsPerWidth = 103.85;
const double kDotFill = 0.72;
const int kFadeRows = 11;

double mapPitchFor(double width) => width / kMapColsPerWidth;
double mapHeightFor(double width) =>
    (kMapLastRow - kMapFirstRow + 1) * mapPitchFor(width);

/// Точечная карта мира. Подсвечивает точку выбранного сервера, когда [active].
class WorldDotMap extends StatefulWidget {
  const WorldDotMap({super.key, this.target, this.active = false});

  final VpnServer? target;
  final bool active;

  @override
  State<WorldDotMap> createState() => _WorldDotMapState();
}

class _WorldDotMapState extends State<WorldDotMap>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(WorldDotMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  void _sync() {
    if (widget.active) {
      _fade.forward();
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _fade.reverse().whenComplete(() {
        if (mounted && !widget.active) _pulse.stop();
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = mapHeightFor(w);
      final pitch = mapPitchFor(w);
      return SizedBox(
        width: w,
        height: h,
        child: Stack(
          children: [
            RepaintBoundary(
              child: CustomPaint(
                size: Size(w, h),
                painter: _LandPainter(pitch),
              ),
            ),
            AnimatedBuilder(
              animation: Listenable.merge([_pulse, _fade]),
              builder: (context, _) => CustomPaint(
                size: Size(w, h),
                painter: _HotPainter(
                  pitch: pitch,
                  target: widget.target,
                  fade: _fade.value,
                  pulse: _pulse.value,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

double _cellLeft(int col, double pitch) =>
    (col - kMapLeftCol + 0.45) * pitch;
double _cellTop(int row, double pitch) => (row - kMapFirstRow) * pitch;

class _LandPainter extends CustomPainter {
  _LandPainter(this.pitch);
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    final side = pitch * kDotFill;
    final inset = (pitch - side) / 2;
    final radius = Radius.circular(side * 0.2);
    final firstCol = math.max(0, kMapLeftCol - 1);
    final lastCol =
        math.min(kMaskCols - 1, kMapLeftCol + (size.width / pitch).ceil() + 1);
    final paint = Paint()..isAntiAlias = true;

    for (var j = kMapFirstRow; j <= kMapLastRow; j++) {
      final k = math.min(1.0, (kMapLastRow - j) / kFadeRows);
      if (k <= 0) continue;
      paint.color = Color.lerp(Colors.black, BC.mapDot, k)!;
      final row = kLandRows[j];
      final y = _cellTop(j, pitch) + inset;
      for (var i = firstCol; i <= lastCol; i++) {
        if (row.codeUnitAt(i) != 0x31) continue; // '1' = суша
        final x = _cellLeft(i, pitch) + inset;
        canvas.drawRRect(
          RRect.fromLTRBR(x, y, x + side, y + side, radius),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_LandPainter old) => old.pitch != pitch;
}

class _HotPainter extends CustomPainter {
  _HotPainter({
    required this.pitch,
    required this.target,
    required this.fade,
    required this.pulse,
  });

  final double pitch;
  final VpnServer? target;
  final double fade;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final t = target;
    if (t == null || fade <= 0) return;

    final col = math.max(
      0,
      math.min(kMaskCols - 1, ((t.lon + 180) / kMaskStepDeg).floor()),
    );
    var row = math.max(
      0,
      math.min(kMaskRows - 1, ((90 - t.lat) / kMaskStepDeg).floor()),
    );
    // Север за пределами видимого окна карты прижимаем к верхней строке.
    if (row < kMapFirstRow) row = kMapFirstRow;
    if (row > kMapLastRow) return;

    final cx = _cellLeft(col, pitch) + pitch / 2;
    final cy = _cellTop(row, pitch) + pitch / 2;
    if (cx < 0 || cx > size.width) return;

    // Расходящееся кольцо.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pitch * 0.14
      ..color = Color.lerp(Colors.black, BC.mapDotHot, (1 - pulse) * fade)!;
    canvas.drawCircle(Offset(cx, cy), pitch * (0.7 + 2.8 * pulse), ring);

    // Сама точка чуть мигает.
    final glow = 0.75 + 0.25 * math.cos(2 * math.pi * pulse);
    final side = pitch * kDotFill * 1.1;
    final paint = Paint()
      ..color = Color.lerp(BC.mapDot, BC.mapDotHot, fade * glow)!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: side, height: side),
        Radius.circular(side * 0.2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_HotPainter old) =>
      old.pitch != pitch ||
      old.target != target ||
      old.fade != fade ||
      old.pulse != pulse;
}
