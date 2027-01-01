/*
Copyright 2022-2025 Victor Carreras

This file is part of Drag-PDF.

Drag-PDF is free software: you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation,
either version 3 of the License, or (at your option) any
later version.

Drag-PDF is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied
warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR
PURPOSE. See the GNU Lesser General Public License for more
details.

You should have received a copy of the GNU Lesser General
Public License along with Drag-PDF. If not, see
<https://www.gnu.org/licenses/>.
*/
import 'package:material_ui/material_ui.dart';

/// Colors of the app: a cobalt desk with paper on it.
class AppColors {
  static const cobalt = Color(0xFF2D3A8C);
  static const night = Color(0xFF131838);
  static const yellow = Color(0xFFFFD23F);
  static const ink = Color(0xFF141B45);
  static const inkMuted = Color(0xFF4A5173);
  static const mist = Color(0xFFD5DAF7);
  static const paper = Colors.white;
  static const wash = Color(0xFFEEF0FB);
}

class AppTheme {
  static const headingFont = 'SpaceGrotesk';

  static final ThemeData lightTheme = _theme(AppColors.cobalt);
  static final ThemeData darkTheme = _theme(AppColors.night);

  static ThemeData _theme(Color background) {
    const pill = StadiumBorder();
    const buttonText = TextStyle(
      fontFamily: 'Inter',
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    const heading = TextStyle(
      fontFamily: headingFont,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      letterSpacing: -0.6,
    );

    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.yellow,
        onPrimary: AppColors.ink,
        surface: AppColors.paper,
        onSurface: AppColors.ink,
      ),
      textTheme: TextTheme(
        headlineLarge: heading.copyWith(fontSize: 36, height: 1.1),
        headlineMedium: heading.copyWith(fontSize: 30, height: 1.15),
        titleLarge: heading.copyWith(fontSize: 22),
        titleMedium: heading.copyWith(fontSize: 18, letterSpacing: 0),
        bodyLarge: const TextStyle(fontSize: 16, color: AppColors.mist),
        bodyMedium: const TextStyle(fontSize: 14, color: AppColors.mist),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: AppColors.ink,
          disabledBackgroundColor: const Color(0x66FFD23F),
          minimumSize: const Size(56, 56),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      // Dialogs are white, unlike the screens.
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.paper,
        contentTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          height: 1.4,
          color: AppColors.ink,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// White button, for the secondary actions on the colored background.
  static final paperButton = FilledButton.styleFrom(
    backgroundColor: AppColors.paper,
    foregroundColor: AppColors.ink,
  );

  /// Buttons placed on a white panel.
  static final inkButton = FilledButton.styleFrom(
    backgroundColor: AppColors.ink,
    foregroundColor: Colors.white,
  );

  static final washButton = FilledButton.styleFrom(
    backgroundColor: AppColors.wash,
    foregroundColor: AppColors.ink,
  );
}
