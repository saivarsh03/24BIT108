import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'greenora_palette.dart';

/// Material 3 light and dark theme configuration for GREENORA.
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.terracotta,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.terracottaLight,
    onPrimaryContainer: AppColors.darkCocoa,
    secondary: AppColors.dustyPeach,
    onSecondary: AppColors.darkCocoa,
    secondaryContainer: AppColors.dustyPeachLight,
    onSecondaryContainer: AppColors.darkCocoa,
    tertiary: AppColors.mutedPlum,
    onTertiary: AppColors.white,
    tertiaryContainer: AppColors.mutedPlumLight,
    onTertiaryContainer: AppColors.darkCocoa,
    error: AppColors.errorLight,
    onError: AppColors.white,
    surface: AppColors.warmCream,
    onSurface: AppColors.darkCocoa,
    onSurfaceVariant: AppColors.darkCocoaSoft,
    outline: AppColors.borderLight,
    outlineVariant: AppColors.warmCreamDeep,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.white,
    surfaceContainer: AppColors.warmCream,
    surfaceContainerHigh: AppColors.warmCreamDeep,
    surfaceContainerHighest: AppColors.dustyPeachLight,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.terracotta,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.darkTerracottaContainer,
    onPrimaryContainer: AppColors.dustyPeach,
    secondary: AppColors.dustyPeach,
    onSecondary: AppColors.darkBackground,
    secondaryContainer: AppColors.darkSurfaceElevated,
    onSecondaryContainer: AppColors.warmCream,
    tertiary: AppColors.darkPlum,
    onTertiary: AppColors.darkBackground,
    tertiaryContainer: AppColors.darkPlumContainer,
    onTertiaryContainer: AppColors.warmCream,
    error: AppColors.errorDark,
    onError: AppColors.darkBackground,
    surface: AppColors.darkBackground,
    onSurface: AppColors.warmCream,
    onSurfaceVariant: AppColors.darkTextSecondary,
    outline: AppColors.borderDark,
    outlineVariant: AppColors.darkSurfaceElevated,
    surfaceContainerLowest: AppColors.darkBackground,
    surfaceContainerLow: AppColors.darkSurface,
    surfaceContainer: AppColors.darkSurface,
    surfaceContainerHigh: AppColors.darkSurfaceElevated,
    surfaceContainerHighest: AppColors.darkSurfaceHighest,
  );

  static ThemeData get light => _buildTheme(
        colorScheme: _lightColorScheme,
        palette: GreenoraPalette.light,
        scaffoldBackground: AppColors.warmCream,
        cardColor: AppColors.white,
        inputFillColor: AppColors.white,
        navBarColor: AppColors.white,
        secondaryText: AppColors.darkCocoaSoft,
      );

  static ThemeData get dark => _buildTheme(
        colorScheme: _darkColorScheme,
        palette: GreenoraPalette.dark,
        scaffoldBackground: AppColors.darkBackground,
        cardColor: AppColors.darkSurface,
        inputFillColor: AppColors.darkSurfaceElevated,
        navBarColor: AppColors.darkSurface,
        secondaryText: AppColors.darkTextSecondary,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required GreenoraPalette palette,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color inputFillColor,
    required Color navBarColor,
    required Color secondaryText,
  }) {
    final textTheme = AppTypography.build(
      primaryColor: colorScheme.onSurface,
      secondaryColor: secondaryText,
    );

    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
    );
    final cardShape = RoundedRectangleBorder(
      borderRadius: AppSpacing.cardRadius,
      side: BorderSide(color: palette.border),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: AppSpacing.inputRadius,
      borderSide: BorderSide(color: palette.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      extensions: [palette],
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
        size: AppSpacing.iconMd,
      ),
      primaryIconTheme: IconThemeData(
        color: colorScheme.onPrimary,
        size: AppSpacing.iconMd,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(
          color: colorScheme.onSurface,
          size: AppSpacing.iconMd,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: cardShape,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.surfaceContainerHigh,
          disabledForegroundColor: secondaryText,
          elevation: 0,
          minimumSize: const Size(0, AppSpacing.buttonHeight),
          padding: AppSpacing.buttonPadding,
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, AppSpacing.buttonHeight),
          padding: AppSpacing.buttonPadding,
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          minimumSize: const Size(0, AppSpacing.buttonHeight),
          padding: AppSpacing.buttonPadding,
          side: BorderSide(color: colorScheme.tertiary, width: 1.2),
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.terracottaAccent,
          minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: pillShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          iconSize: AppSpacing.iconMd,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.peachContainer,
        selectedColor: colorScheme.primary,
        disabledColor: colorScheme.surfaceContainerHigh,
        labelStyle: textTheme.labelMedium?.copyWith(color: colorScheme.onSurface),
        secondaryLabelStyle:
            textTheme.labelMedium?.copyWith(color: colorScheme.onPrimary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.chipRadius),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        hintStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
        labelStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
        prefixIconColor: secondaryText,
        suffixIconColor: secondaryText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.error, width: 1.2),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.error, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBarColor,
        indicatorColor: palette.peachContainer,
        elevation: 0,
        height: 68,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: AppSpacing.iconMd,
            color: isSelected ? palette.terracottaAccent : secondaryText,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: isSelected ? colorScheme.onSurface : secondaryText,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: palette.border,
        shape: const RoundedRectangleBorder(
          borderRadius: AppSpacing.sheetRadius,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.cardRadius),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.brightness == Brightness.light
            ? AppColors.darkCocoa
            : AppColors.warmCream,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.brightness == Brightness.light
              ? AppColors.white
              : AppColors.darkCocoa,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return palette.creamSurface;
        }),
        trackOutlineColor: WidgetStateProperty.all(palette.border),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.onSurface,
        unselectedLabelColor: secondaryText,
        indicatorColor: colorScheme.primary,
        dividerColor: palette.border,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        iconColor: palette.terracottaAccent,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: palette.peachContainer,
        circularTrackColor: palette.peachContainer,
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
