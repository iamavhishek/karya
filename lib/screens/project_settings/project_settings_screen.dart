import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/screens/board/widgets/column_dialog.dart';
import 'package:task_manager/screens/project_settings/widgets/column_settings.dart';
import 'package:task_manager/screens/project_settings/widgets/details_settings.dart';
import 'package:task_manager/screens/project_settings/widgets/label_settings.dart';
import 'package:task_manager/screens/project_settings/widgets/people_settings.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/widgets/label_dialog.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/section_page.dart';

/// Everything that belongs to one project. What is the same in every
/// project is in the settings of the app.
class ProjectSettingsScreen extends StatelessWidget {
  const ProjectSettingsScreen({super.key, required this.section});
  final ProjectSection section;

  static IconData _icon(ProjectSection s) => switch (s) {
    ProjectSection.details => Icons.folder_outlined,
    ProjectSection.people => Icons.group_outlined,
    ProjectSection.labels => Icons.sell_outlined,
    ProjectSection.columns => Icons.view_column_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final Project? project = context.select(
      (ProjectBloc b) => b.state.selected,
    );
    if (project == null) return const ProjectLoadingView();
    Widget add(String label, VoidCallback onPressed) => FilledButton.icon(
      icon: const Icon(Icons.add, size: 18),
      label: Text(label),
      onPressed: onPressed,
    );
    final (String note, Widget? action, Widget child) = switch (section) {
      ProjectSection.details => (
        'Name, key and description of ${project.name}.',
        null,
        DetailsSettings(project, key: ValueKey(project)),
      ),
      ProjectSection.people => (
        'Who works in ${project.name}. Only admins and members can get '
            'tasks. Roles start to limit what others can change once the app '
            'has sign-in.',
        add('Add people', () => showAddPeopleDialog(context, project)),
        PeopleSettings(project),
      ),
      ProjectSection.labels => (
        'Tags for the tasks of ${project.name}. Other projects have their '
            'own.',
        add('New label', () => showLabelDialog(context)),
        LabelSettings(project),
      ),
      ProjectSection.columns => (
        'The steps a task goes through in ${project.name}, in order.',
        add('Add column', () => showColumnDialog(context)),
        const ColumnSettings(),
      ),
    };
    return SectionPage(
      title: section.label,
      note: note,
      action: action,
      links: [
        for (final s in ProjectSection.values)
          (
            label: s.label,
            icon: _icon(s),
            path: RoutePath.projectSettings(project.id, s),
            selected: s == section,
          ),
      ],
      child: child,
    );
  }
}
