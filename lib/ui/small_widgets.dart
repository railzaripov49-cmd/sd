import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Флаг в скруглённой плашке. Размеры заданы в «пикселях скриншота» (1080 px
/// по ширине), `s` переводит их в логические пиксели.
class FlagBadge extends StatelessWidget {
  const FlagBadge({
    super.key,
    required this.flag,
    required this.s,
    this.width = 92,
    this.height = 62,
  });

  final String flag;
  final double s;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16 * s),
      child: Container(
        width: width * s,
        height: height * s,
        color: const Color(0xFF2A2A2C),
        child: FittedBox(
          fit: BoxFit.cover,
          child: Text(flag, style: const TextStyle(fontSize: 100)),
        ),
      ),
    );
  }
}

/// Серый бейдж «#17».
class NumberBadge extends StatelessWidget {
  const NumberBadge({super.key, required this.number, required this.s});

  final int number;
  final double s;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16 * s, vertical: 4 * s),
      decoration: BoxDecoration(
        color: BC.chip,
        borderRadius: BorderRadius.circular(18 * s),
      ),
      child: Text(
        '#$number',
        style: TextStyle(
          color: BC.muted,
          fontSize: 38 * s,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Три столбика сигнала. [level] от 1 до 3.
class SignalBars extends StatelessWidget {
  const SignalBars({super.key, required this.level, required this.s});

  final int level;
  final double s;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 8 * s),
            child: Container(
              width: 18 * s,
              height: (30 + 14 * i) * s,
              decoration: BoxDecoration(
                color: i < level ? BC.lime : const Color(0xFF58585A),
                borderRadius: BorderRadius.circular(9 * s),
              ),
            ),
          ),
      ],
    );
  }
}

/// Лаймовая галочка выбранного сервера.
class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key, required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54 * s,
      height: 54 * s,
      decoration: const BoxDecoration(color: BC.lime, shape: BoxShape.circle),
      child: Icon(Icons.check_rounded, color: Colors.black, size: 38 * s),
    );
  }
}
