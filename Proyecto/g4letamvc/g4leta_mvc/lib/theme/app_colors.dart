/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// Design System - TaskFlow
/// Paleta de colores dark mode premium, tipografía y espaciado.
library;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0D0F14);
  static const Color backgroundCard = Color(0xFF161A22);
  static const Color backgroundElevated = Color(0xFF1E2330);

  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9C8FFF);
  static const Color primaryDark = Color(0xFF4A41CC);
  static const Color primaryGlow = Color(0x336C63FF);

  static const Color accent = Color(0xFF00D4AA);
  static const Color accentLight = Color(0xFF4DE8CC);
  static const Color accentGlow = Color(0x3300D4AA);

  static const Color success = Color(0xFF22C55E);
  static const Color successBg = Color(0x2622C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0x26F59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerBg = Color(0x26EF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0x263B82F6);

  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityLow = Color(0xFF22C55E);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF475569);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  static const Color border = Color(0xFF1E2A3A);
  static const Color borderLight = Color(0x14FFFFFF);
  static const Color overlay = Color(0x99000000);
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;
}

class AppFontSize {
  AppFontSize._();

  static const double xs = 11;
  static const double sm = 13;
  static const double md = 15;
  static const double lg = 18;
  static const double xl = 22;
  static const double xxl = 28;
  static const double display = 36;
}

class AppFontWeight {
  AppFontWeight._();

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extrabold = FontWeight.w800;
}

class AppShadow {
  AppShadow._();

  static List<BoxShadow> get small => const <BoxShadow>[
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 2), blurRadius: 4),
  ];

  static List<BoxShadow> get medium => const <BoxShadow>[
    BoxShadow(color: Color(0x336C63FF), offset: Offset(0, 4), blurRadius: 12),
  ];

  static List<BoxShadow> get large => const <BoxShadow>[
    BoxShadow(color: Color(0x4D6C63FF), offset: Offset(0, 8), blurRadius: 20),
  ];
}
