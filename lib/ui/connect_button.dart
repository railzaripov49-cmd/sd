import 'package:flutter/material.dart';

import '../state/connection_controller.dart';
import '../theme/app_theme.dart';

/// Большая кнопка: тёмный квадрат со скруглением и лаймовый круг с градиентом.
/// В покое иконка play, при подключении и в работе stop.
class ConnectButton extends StatefulWidget {
  const ConnectButton({
    super.key,
    required this.status,
    required this.onTap,
    required this.s,
  });

  final VpnStatus status;
  final VoidCallback onTap;
  final double s;

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final running = widget.status != VpnStatus.disconnected;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 435 * s,
          height: 435 * s,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1C),
            borderRadius: BorderRadius.circular(140 * s),
            border: Border.all(color: const Color(0xFF262626), width: 2 * s),
          ),
          child: Container(
            width: 280 * s,
            height: 280 * s,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [BC.limeLight, BC.lime],
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: running
                  ? Container(
                      key: const ValueKey('stop'),
                      width: 104 * s,
                      height: 104 * s,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(24 * s),
                      ),
                    )
                  : Icon(
                      Icons.play_arrow_rounded,
                      key: const ValueKey('play'),
                      size: 190 * s,
                      color: Colors.black,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
