import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/section_page.dart';

/// Light, dark or like the system. A choice is used at once.
class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemePreference theme = context.select(
      (SettingsBloc b) => b.state.theme,
    );
    return FieldRow(
      minWidth: 180,
      children: [
        for (final (value, label, note) in const [
          (ThemePreference.system, 'System', 'Follows this device'),
          (ThemePreference.light, 'Light', 'Always light'),
          (ThemePreference.dark, 'Dark', 'Always dark'),
        ])
          _ThemeChoice(
            preference: value,
            label: label,
            note: note,
            selected: theme == value,
          ),
      ],
    );
  }
}

/// A small picture of the app in a theme, to choose it.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.preference,
    required this.label,
    required this.note,
    required this.selected,
  });
  final ThemePreference preference;
  final String label;
  final String note;
  final bool selected;

  Widget _picture(AppColors c) {
    Widget bar(double width, Color color, [double height = 8]) => Container(
      width: width,
      height: height,
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    return ColoredBox(
      color: c.background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 44,
            color: c.sunken,
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(28, c.accent),
                bar(22, c.border),
                bar(26, c.border),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(48, c.text),
                  bar(double.infinity, c.sunken, 22),
                  bar(double.infinity, c.sunken, 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          side: BorderSide(
            color: selected ? c.accent : c.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.read<SettingsBloc>().add(
            SettingsThemeChanged(preference),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  height: 108,
                  child: switch (preference) {
                    ThemePreference.light => _picture(AppColors.light),
                    ThemePreference.dark => _picture(AppColors.dark),
                    ThemePreference.system => Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _picture(AppColors.light)),
                        Expanded(child: _picture(AppColors.dark)),
                      ],
                    ),
                  },
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: context.text.labelLarge),
                          Text(note, style: context.text.bodySmall),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle, size: 20, color: c.accent),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
