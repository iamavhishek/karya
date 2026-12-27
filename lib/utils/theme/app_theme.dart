import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/utils/theme/app_colors.dart';

/// Light and dark themes in Poppins.
abstract final class AppTheme {
  static const String fontFamily = 'Poppins';
  static const double radius = 8;
  static const double cardRadius = 12;

  static final ThemeData light = _build(AppColors.light, Brightness.light);
  static final ThemeData dark = _build(AppColors.dark, Brightness.dark);

  static ThemeMode modeOf(ThemePreference p) => switch (p) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  static ThemeData _build(AppColors c, Brightness brightness) {
    TextStyle style(double size, FontWeight weight, [Color? color]) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          height: 1.45,
          fontWeight: weight,
          color: color ?? c.text,
        );
    const FontWeight regular = FontWeight.w400;
    const FontWeight medium = FontWeight.w500;
    const FontWeight bold = FontWeight.w600;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.surface,
      dividerColor: c.border,
      visualDensity: VisualDensity.standard,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.light.accent,
            brightness: brightness,
          ).copyWith(
            primary: c.accent,
            onPrimary: c.onAccent,
            secondaryContainer: c.accentSoft,
            onSecondaryContainer: c.text,
            surface: c.surface,
            surfaceContainer: c.surface,
            surfaceContainerHigh: c.surface,
            surfaceContainerHighest: c.sunken,
            onSurface: c.text,
            onSurfaceVariant: c.muted,
            outline: c.border,
            outlineVariant: c.border,
            error: c.danger,
          ),
      extensions: [c],
      textTheme: TextTheme(
        headlineSmall: style(22, bold),
        titleLarge: style(18, bold),
        titleMedium: style(15, bold),
        titleSmall: style(13, bold),
        bodyLarge: style(15, regular),
        bodyMedium: style(14, regular),
        bodySmall: style(12, regular, c.muted),
        labelLarge: style(14, medium),
        labelMedium: style(12, medium),
        labelSmall: style(11, medium, c.muted),
      ),
      dividerTheme: DividerThemeData(color: c.border, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        // Keeps fields with an icon as high as the buttons.
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        hintStyle: style(14, regular, c.muted),
        labelStyle: style(14, regular, c.muted),
        border: border(c.border),
        enabledBorder: border(c.border),
        focusedBorder: border(c.accent, 2),
        errorBorder: border(c.danger),
        focusedErrorBorder: border(c.danger, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: style(14, medium),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          foregroundColor: c.text,
          side: BorderSide(color: c.border),
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: style(14, medium),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: style(14, medium),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        elevation: 6,
        shape: shape.copyWith(side: BorderSide(color: c.border)),
        textStyle: style(14, regular),
        labelTextStyle: WidgetStatePropertyAll(style(14, regular)),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          shape: WidgetStatePropertyAll(
            shape.copyWith(side: BorderSide(color: c.border)),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: c.border),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        textStyle: style(12, regular, c.background),
        decoration: BoxDecoration(
          color: c.text,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentSoft,
        height: 64,
        labelTextStyle: WidgetStatePropertyAll(style(11, medium)),
      ),
    );
  }
}
