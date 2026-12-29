import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';

/// Material 3 theme configuration for GREENORA.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.terracotta,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.dustyPeachLight,
      onPrimaryContainer: AppColors.darkCocoa,
      secondary: AppColors.dustyPeach,
      onSecondary: AppColors.darkCocoa,
      secondaryContainer: AppColors.warmCreamDeep,
      onSecondaryContainer: AppColors.darkCocoa,
      tertiary: AppColors.mutedPlum,
      onTertiary: AppColors.white,
      tertiaryContainer: AppColors.mutedPlumLight,
      onTertiaryContainer: AppColors.darkCocoa,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.warmCream,
      onSurface: AppColors.darkCocoa,
      onSurfaceVariant: AppColors.darkCocoaSoft,
      outline: AppColors.border,
      outlineVariant: AppColors.warmCreamDeep,
      surfaceContainerHighest: AppColors.warmCreamDeep,
      surfaceContainerLow: AppColors.white,
    );

    final baseTextTheme = GoogleFonts.dmSansTextTheme().apply(
      bodyColor: AppColors.darkCocoa,
      displayColor: AppColors.darkCocoa,
    );

    final textTheme = baseTextTheme.copyWith(
      displaySmall: GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: AppColors.darkCocoa,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: AppColors.darkCocoa,
        letterSpacing: -0.25,
      ),
      headlineSmall: GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.darkCocoa,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.darkCocoa,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.darkCocoa,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        color: AppColors.darkCocoa,
        height: 1.5,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: AppColors.darkCocoaSoft,
        height: 1.45,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmCream,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmCream,
        foregroundColor: AppColors.darkCocoa,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.terracotta,
          foregroundColor: AppColors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkCocoa,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.mutedPlum),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.dustyPeachLight,
        selectedColor: AppColors.terracotta,
        labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.darkCocoa),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkCocoaSoft),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spaceMd,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppColors.terracotta, width: 1.5),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.dustyPeachLight,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.terracottaDark);
          }
          return const IconThemeData(color: AppColors.darkCocoaSoft);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelSmall?.copyWith(
              color: AppColors.darkCocoa,
              fontWeight: FontWeight.w700,
            );
          }
          return textTheme.labelSmall?.copyWith(color: AppColors.darkCocoaSoft);
        }),
      ),
    );
  }
}
