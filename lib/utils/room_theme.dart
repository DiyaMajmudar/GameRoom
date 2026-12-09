import 'package:flutter/material.dart';

/// Colours for the Game Room look: flat indigo, gold buttons,
/// one accent colour per game.
class RoomColors {
  static const background = Color(0xFF1C1740);
  static const backgroundDeep = Color(0xFF100D26);

  static const gold = Color(0xFFFFD166);
  static const onGold = Color(0xFF2A2357);
  static const teal = Color(0xFF4EE6B0);
  static const pink = Color(0xFFFF6B9D);
  static const blue = Color(0xFF6CB6FF);
  static const purple = Color(0xFF5236C4);

  static const muted = Color(0xFFB9B3E6);
  static const surface = Color(0x12FFFFFF); // white ~7%
  static const border = Color(0x26FFFFFF); // white 15%

  static const List<Color> avatarColors = [gold, teal, pink, blue];

  /// A steady avatar colour picked from a name, so every player always has
  /// the same colour on every screen without storing anything.
  static Color forName(String name) {
    var sum = 0;
    for (final c in name.trim().toLowerCase().codeUnits) {
      sum += c;
    }
    return avatarColors[sum % avatarColors.length];
  }
}

class RoomText {
  static TextStyle title({double size = 28}) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.2,
  );

  static TextStyle heading({double size = 18}) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle body({double size = 14, Color color = RoomColors.muted}) =>
      TextStyle(fontSize: size, fontWeight: FontWeight.w500, color: color);
}

class RoomTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: RoomColors.purple,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: RoomColors.background,
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: RoomColors.purple,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}