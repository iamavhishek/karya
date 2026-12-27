import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/backup/backup_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/screens/settings/widgets/agent_access.dart';
import 'package:task_manager/screens/settings/widgets/people_directory.dart';
import 'package:task_manager/screens/settings/widgets/profile_settings.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/member_dialog.dart';
import 'package:task_manager/widgets/section_page.dart';

/// Settings of the app, the same in every project. What belongs to one
/// project is in the settings of that project.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.section});
  final AppSection section;

  static IconData _icon(AppSection s) => switch (s) {
    AppSection.profile => Icons.account_circle_outlined,
    AppSection.people => Icons.group_outlined,
    AppSection.appearance => Icons.palette_outlined,
    AppSection.agents => Icons.auto_awesome_outlined,
    AppSection.backup => Icons.save_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final (String note, Widget? action, Widget child) = switch (section) {
      AppSection.profile => (
        'Shown on your tasks, comments and changes, in every project.',
        null,
        const ProfileSettings(),
      ),
      AppSection.people => (
        'Everyone you work with, and the projects they can reach.',
        FilledButton.icon(
          icon: const Icon(Icons.person_add_alt, size: 18),
          label: const Text('Add person'),
          onPressed: () => showMemberDialog(context),
        ),
        const PeopleDirectory(),
      ),
      AppSection.appearance => (
        'How the app looks on this device.',
        null,
        const _Appearance(),
      ),
      AppSection.agents => (
        'Agents on this computer can do what you can do here: read, create, '
            'edit and delete. The history of a task shows what they changed. '
            'An agent may send what it reads to its AI provider.',
        null,
        const AgentAccess(),
      ),
      AppSection.backup => (
        'Your data is only stored on this device. Export it to keep a copy '
            'or move it to another device.',
        null,
        const _Backup(),
      ),
    };
    return SectionPage(
      title: section.label,
      note: note,
      action: action,
      links: [
        for (final s in AppSection.values)
          if (s != AppSection.agents || AgentServer.supported)
            (
              label: s.label,
              icon: _icon(s),
              path: RoutePath.appSettings(s),
              selected: s == section,
            ),
      ],
      child: child,
    );
  }
}

class _Appearance extends StatelessWidget {
  const _Appearance();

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

class _Backup extends StatelessWidget {
  const _Backup();

  Future<void> _export(BuildContext context) async {
    final MutationResult result = await context.send(
      context.read<BackupBloc>(),
      BackupExported.new,
    );
    if (result.ok && result.id != null && context.mounted) {
      showMessage(context, 'Backup saved');
    }
  }

  Future<void> _import(BuildContext context) async {
    final BackupBloc bloc = context.read<BackupBloc>();
    final GoRouter router = GoRouter.of(context);
    final String? json;
    try {
      json = await context.read<FileService>().pickText();
    } catch (_) {
      if (context.mounted) showMessage(context, 'The file could not be read');
      return;
    }
    if (json == null || !context.mounted) return;
    final bool sure = await confirm(
      context,
      title: 'Replace all data?',
      message:
          'Everything in the app is replaced by the backup. '
          'Export your current data first if you may need it.',
      action: 'Replace all data',
      danger: true,
    );
    if (!sure || !context.mounted) return;
    final String data = json;
    final MutationResult result = await context.send(
      bloc,
      (r) => BackupImported(r, data),
      success: 'Backup restored',
    );
    if (result.ok) router.go(RoutePath.projects);
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = context.select((BackupBloc b) => b.state.busy);
    return RowCard(
      children: [
        ActionRow(
          title: 'Export',
          note: 'Saves all projects, tasks and people in one file.',
          button: OutlinedButton.icon(
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Export'),
            onPressed: busy ? null : () => _export(context),
          ),
        ),
        ActionRow(
          title: 'Import',
          note: 'Replaces everything in the app with such a file.',
          button: OutlinedButton.icon(
            icon: const Icon(Icons.upload, size: 18),
            label: const Text('Import'),
            onPressed: busy ? null : () => _import(context),
          ),
        ),
      ],
    );
  }
}
