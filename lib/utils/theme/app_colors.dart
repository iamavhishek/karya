import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/enums/enums.dart';

/// Colours beyond the Material scheme. Read with `context.colors`.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.sunken,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.danger,
    required this.success,
    required this.warning,
    required this.purple,
  });

  static const AppColors light = AppColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFF3F4F6),
    border: Color(0xFFDCDFE4),
    text: Color(0xFF1B2230),
    muted: Color(0xFF5A6474),
    accent: Color(0xFF1D5FD1),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFE6EEFC),
    danger: Color(0xFFB42318),
    success: Color(0xFF1B7A43),
    warning: Color(0xFF935200),
    purple: Color(0xFF6B4FC9),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF14171C),
    surface: Color(0xFF20242B),
    sunken: Color(0xFF1A1D23),
    border: Color(0xFF363C46),
    text: Color(0xFFE7EAEF),
    muted: Color(0xFFA3ACBA),
    accent: Color(0xFF7FB0FF),
    onAccent: Color(0xFF0C1B33),
    accentSoft: Color(0xFF22324D),
    danger: Color(0xFFFF9A8F),
    success: Color(0xFF6FD197),
    warning: Color(0xFFF0B45C),
    purple: Color(0xFFB9A5FF),
  );

  /// Project, label and member colours, chosen by index. White text is
  /// readable on all of them.
  static const List<Color> palette = [
    Color(0xFF1D5FD1),
    Color(0xFF6B4FC9),
    Color(0xFF0B7A75),
    Color(0xFFB3421E),
    Color(0xFFA8326F),
    Color(0xFF4D6B1E),
    Color(0xFF8A5A00),
    Color(0xFF51606F),
  ];

  static Color paletteAt(int index) => palette[index.abs() % palette.length];

  final Color background;

  /// Cards, dialogs and panels.
  final Color surface;

  /// Board columns and the sidebar.
  final Color sunken;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color danger;
  final Color success;
  final Color warning;
  final Color purple;

  Color taskType(TaskType t) => switch (t) {
    TaskType.epic => purple,
    TaskType.story => success,
    TaskType.task || TaskType.subtask => accent,
    TaskType.bug => danger,
  };

  Color priority(TaskPriority p) => switch (p) {
    TaskPriority.highest || TaskPriority.high => danger,
    TaskPriority.medium => warning,
    TaskPriority.low || TaskPriority.lowest => accent,
  };

  Color category(ColumnCategory c) => switch (c) {
    ColumnCategory.todo => muted,
    ColumnCategory.inProgress => accent,
    ColumnCategory.done => success,
  };

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
