import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/connection_controller.dart';
import '../theme/app_theme.dart';

/// Иконка статуса из точек 5x5 без углов (21 точка).
/// Отключено: серое кольцо. Подключение: синий «хвост» бежит по кольцу.
/// Подключено: все точки лаймовые, по ним идёт волна.
class PixelStatusIcon extends StatefulWidget {
  const PixelStatusIcon({super.key, required this.status, required this.size});

  final VpnStatus status;
  final double size;

  @override
  State<PixelStatusIcon> createState() => _PixelStatusIconState();
}

class _PixelStatusIconState extends State<PixelStatusIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(PixelStatusIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) _sync();
  }

  void _sync() {
    if (widget.status == VpnStatus.disconnected) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _PixelPainter(widget.status, _c.value),
      ),
    );
  }
}

class _PixelPainter extends CustomPainter {
  _PixelPainter(this.status, this.t);

  final VpnStatus status;
  final double t;

  static const List<List<int>> _ring = [
    [0, 1], [0, 2], [0, 3], [1, 4], [2, 4], [3, 4],
    [4, 3], [4, 2], [4, 1], [3, 0], [2, 0], [1, 0],
  ];

  static int _ringIndex(int r, int c) {
    for (var i = 0; i < _ring.length; i++) {
      if (_ring[i][0] == r && _ring[i][1] == c) return i;
    }
    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pitch = size.width / 5;
    final side = pitch * 0.74;
    final inset = (pitch - side) / 2;
    final radius = Radius.circular(side * 0.3);
    final paint = Paint()..isAntiAlias = true;
    final head = (t * _ring.length).floor() % _ring.length;

    for (var r = 0; r < 5; r++) {
      for (var c = 0; c < 5; c++) {
        final corner = (r == 0 || r == 4) && (c == 0 || c == 4);
        if (corner) continue;
        final isRing = r == 0 || r == 4 || c == 0 || c == 4;

        Color color = BC.ringOff;
        switch (status) {
          case VpnStatus.disconnected:
            color = isRing ? BC.ringOff : const Color(0xFF242426);
            break;
          case VpnStatus.connecting:
            color = isRing ? BC.ringOff : const Color(0xFF2A2A2C);
            if (isRing) {
              final idx = _ringIndex(r, c);
              final back = (head - idx + _ring.length) % _ring.length;
              if (back < 4) {
                color = Color.lerp(color, BC.connecting, 1 - back * 0.25)!;
              }
            }
            break;
          case VpnStatus.connected:
            final wave = 0.5 + 0.5 * math.sin(2 * math.pi * t - (r + c) * 0.8);
            color = Color.lerp(
              const Color(0xFF4A5A16),
              BC.lime,
              0.35 + 0.65 * wave,
            )!;
            break;
        }

        final x = c * pitch + inset;
        final y = r * pitch + inset;
        paint.color = color;
        canvas.drawRRect(
          RRect.fromLTRBR(x, y, x + side, y + side, radius),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PixelPainter old) => old.status != status || old.t != t;
}
