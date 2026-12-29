import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/backup/backup_bloc.dart';
import 'package:task_manager/screens/settings/widgets/agent_access.dart';
import 'package:task_manager/screens/settings/widgets/people_directory.dart';
import 'package:task_manager/screens/settings/widgets/profile_settings.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/import_backup.dart';
import 'package:task_manager/widgets/member_dialog.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/theme_picker.dart';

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
        const ThemePicker(),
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
    final GoRouter router = GoRouter.of(context);
    if (await importBackup(context)) router.go(RoutePath.projects);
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
