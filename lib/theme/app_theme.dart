import 'package:flutter/material.dart';

/// Цвета сняты со скриншотов Blook VPN.
class BC {
  BC._();

  static const Color bg = Color(0xFF000000);
  static const Color card = Color(0xFF1C1C1E);
  static const Color chip = Color(0xFF2C2C2E);
  static const Color lime = Color(0xFFDEFE5B); // низ градиента кнопки
  static const Color limeLight = Color(0xFFF1FFA5); // верх градиента кнопки
  static const Color muted = Color(0xFF9E9EA3);
  static const Color ringOff = Color(0xFF555558);
  static const Color connecting = Color(0xFF4F7CFF);

  /// Точка карты мира: квадрат ~72% шага сетки, цвет #2B2B2B.
  static const Color mapDot = Color(0xFF2B2B2B);

  /// Подсвеченная точка сервера. Хочешь лаймовую, поменяй тут.
  static const Color mapDotHot = Color(0xFF909094);
}

ThemeData buildBlookTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: BC.bg,
    colorScheme: const ColorScheme.dark(
      primary: BC.lime,
      onPrimary: Colors.black,
      surface: BC.card,
    ),
    splashFactory: NoSplash.splashFactory,
    textTheme: base.textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
  );
}
