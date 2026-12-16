import 'package:flutter/material.dart';

/// Color tokens matched directly to the Apnaa Restro web application
/// (frontend_code/src/index.css & tailwind.config.js).
class AppColors {
  AppColors._();

  // Brand Primary Greens (Light Mode)
  static const Color restroGreen = Color(0xFF70B56A); // --restro-green
  static const Color restroGreenHover = Color(0xFF629C5D); // --restro-green-button-hover
  static const Color restroGreenLight = Color(0xFFECF1EB); // --restro-green-light
  static const Color restroGreen10 = Color(0x1870B56A); // --restro-green-10
  static const Color restroGreenDark = Color(0xFF243922); // --restro-green-dark
  static const Color restroBorderGreen = Color(0xFFDCE7DB); // --restro-border-green

  // Brand Primary Greens (Dark Mode)
  static const Color restroGreenDarkMode = Color(0xFF2E7746); // .dark --restro-green
  static const Color restroGreenDarkModeDeep = Color(0xFF255F38); // restro-green-dark-mode
  static const Color restroGreenDarkHover = Color(0xFF205331);
  static const Color restroGreen10Dark = Color(0x252E7746);

  // Light Mode Surfaces & Text
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color foregroundLight = Color(0xFF111827);
  static const Color restroTextLight = Color(0xFF6B7280);
  static const Color restroGrayLight = Color(0xFFF3F4F6);
  static const Color restroCardBgLight = Color(0xFFF3F4F6);
  static const Color restroButtonHoverLight = Color(0xFFE5E6E8);

  // Dark Mode Surfaces & Text
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF121212);
  static const Color surfaceSecondaryDark = Color(0xFF232323);
  static const Color surfaceElevatedDark = Color(0xFF242526);
  static const Color foregroundDark = Color(0xFFF0F0F0);
  static const Color restroTextDark = Color(0xFFA1A1AA);
  static const Color restroBorderDark = Color(0xFF333333);
  static const Color restroCardBorderDark = Color(0xFF222222);

  // Semantic & Accent Colors (from DashboardWidgets & index.css)
  static const Color restroRed = Color(0xFFF87171);
  static const Color restroRedDark = Color(0xFFDC2626);
  static const Color restroRedBg = Color(0xFFFEE2E2);
  static const Color restroYellow = Color(0xFFF4D6A1);
  static const Color restroAmber = Color(0xFFE1920A);
  static const Color restroYellowDark = Color(0xFFF0A523);
  static const Color accentTeal = Color(0xFF4ECDC4);
  static const Color accentPurple = Color(0xFFA78BFA);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color superAdminWidgetBg = Color(0xFFBEDC74);
  static const Color superAdminTextGreen = Color(0xFF387F39);
}
