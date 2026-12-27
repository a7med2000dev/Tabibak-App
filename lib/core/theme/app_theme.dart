import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppText {
  static const _title = TextStyle(
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const _body = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static final TextStyle brand = _title.copyWith(fontSize: 28);
  static final TextStyle number = _title.copyWith(fontSize: 24);
  static final TextStyle title = _title.copyWith(fontSize: 18);
  static final TextStyle section = _title.copyWith(fontSize: 16);

  static final TextStyle bodyLarge = _body.copyWith(fontSize: 17);
  static final TextStyle body = _body.copyWith(fontSize: 16);
  static final TextStyle bodyStrong = _body.copyWith(fontSize: 16, fontWeight: FontWeight.w700);
  static final TextStyle button = _body.copyWith(fontSize: 16, fontWeight: FontWeight.w700);
  static final TextStyle label = _body.copyWith(fontSize: 15, fontWeight: FontWeight.w700);
  static final TextStyle caption = _body.copyWith(fontSize: 14, color: AppColors.textSecondary);
  static final TextStyle captionStrong = _body.copyWith(fontSize: 14, fontWeight: FontWeight.w700);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        primary: AppColors.teal,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'IBMPlexSansArabic',
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.title,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: AppText.body.copyWith(color: AppColors.textTertiary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.teal, 1.5),
        errorBorder: _border(AppColors.error, 1.5),
        focusedErrorBorder: _border(AppColors.error, 1.5),
        disabledBorder: _border(AppColors.border),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

