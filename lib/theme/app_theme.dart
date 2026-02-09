import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1A1C3E);
  static const Color secondary = Color(0xFFE91E63);
  static const Color accent = Colors.indigoAccent;
  static const Color background = Color(0xFFF8F9FD);
  static const Color cardBg = Colors.white;
  static const Color textMain = Color(0xFF1A1C3E);
  static const Color textLight = Colors.grey;
  static const Color divider = Color(0xFFF0F2F5);
  static const Color surface = Color(0xFFF5F7FA);
}

class AppStyles {
  static final BorderRadius cardRadius = BorderRadius.circular(24);
  static final BorderRadius inputRadius = BorderRadius.circular(16);
  static final BorderRadius buttonRadius = BorderRadius.circular(20);

  static final List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static const TextStyle h1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textMain,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.textMain,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 14,
    color: AppColors.textLight,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w900,
    color: Colors.indigoAccent,
    letterSpacing: 2,
  );
}
