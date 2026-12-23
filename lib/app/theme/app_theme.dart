import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  AppColors._();

  static const Color navyDark = Color(0xFF1D3364);
  static const Color navyDeep = Color(0xFF1A2E5C);
  static const Color navyMid = Color(0xFF24417D);
  static const Color navyLight = Color(0xFF2F549E);
  static const Color navySoft = Color(0xFFEEF1F6);
  static const Color navyTint = Color(0xFFE8EEFA);

  static const Color crimson = Color(0xFFED2937);
  static const Color crimsonDark = Color(0xFFB4232E);
  static const Color crimsonSoft = Color(0xFFFDEBED);
  static const Color crimsonBorder = Color(0xFFF4C2C7);

  static const Color background = Color(0xFFF4F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8F9FC);
  static const Color border = Color(0xFFE2E7F0);
  static const Color borderStrong = Color(0xFFCBD5E6);

  static const Color textPrimary = Color(0xFF132245);
  static const Color textSecondary = Color(0xFF5A667E);
  static const Color textMuted = Color(0xFF8A94A6);

  static const Color success = Color(0xFF168F6B);
  static const Color successSoft = Color(0xFFE7F7F1);
  static const Color successBorder = Color(0xFFBCE8D9);
  static const Color successBg = Color(0xFFF4FBF8);

  static const Color warning = Color(0xFFC87A19);
  static const Color warningSoft = Color(0xFFFFF4E2);

  static const Color purple = Color(0xFF6B2389);
  static const Color purpleSoft = Color(0xFFF3E8FA);

  static const Color shimmerBase = Color(0xFFE5EAF3);
  static const Color shimmerHighlight = Color(0xFFF3F6FB);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyDeep, navyMid, navyLight],
    stops: [0.0, 0.55, 1.0],
  );
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle displayBalance = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    letterSpacing: -0.8,
    height: 1.08,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle pageTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.2,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static const TextStyle kpiValue = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.45,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.35,
  );

  static const TextStyle eyebrow = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.0,
    color: Color(0xFFC7D6F5),
  );

  static const TextStyle badge = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    height: 1.1,
  );

  static const TextStyle button = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
  );
}

class AppTheme {
  AppTheme._();

  static const SystemUiOverlayStyle systemOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.surface,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: AppColors.surface,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.navyDark,
      primary: AppColors.navyDark,
      secondary: AppColors.crimson,
      surface: AppColors.surface,
      error: AppColors.crimson,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: systemOverlayStyle,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.navyDark, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.crimson, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.crimson, width: 1.5),
        ),
      ),
    );
  }
}
