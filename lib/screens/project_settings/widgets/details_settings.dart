import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/screens/home/widgets/project_card.dart';
import 'package:task_manager/screens/home/widgets/project_dialog.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/save_form.dart';
import 'package:task_manager/widgets/section_page.dart';

/// Edits a project; archiving and deleting are below, out of the way.
class DetailsSettings extends StatefulWidget {
  const DetailsSettings(this.project, {super.key});
  final Project project;

  @override
  State<DetailsSettings> createState() => _DetailsSettingsState();
}

class _DetailsSettingsState extends State<DetailsSettings> {
  late final _name = TextEditingController(text: _p.name);
  late final _key = TextEditingController(text: _p.key);
  late final _description = TextEditingController(text: _p.description);
  late int _color = _p.color;

  Project get _p => widget.project;

  bool get _changed =>
      _name.text.trim() != _p.name ||
      _key.text.trim().toUpperCase() != _p.key ||
      _description.text.trim() != _p.description ||
      _color != _p.color;

  @override
  void dispose() {
    _name.dispose();
    _key.dispose();
    _description.dispose();
    super.dispose();
  }

  void _update([Object? _]) => setState(() {});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SaveForm(
        changed: _changed,
        onSave: () => sendMutation<ProjectEvent, ProjectState>(
          context.read<ProjectBloc>(),
          (r) => ProjectSaved(
            r,
            id: _p.id,
            name: _name.text,
            key: _key.text,
            description: _description.text,
            color: _color,
          ),
        ),
        onReset: () => setState(() {
          _name.text = _p.name;
          _key.text = _p.key;
          _description.text = _p.description;
          _color = _p.color;
        }),
        child: ProjectFields(
          name: _name,
          projectKey: _key,
          description: _description,
          color: _color,
          onColor: (c) => setState(() => _color = c),
          onName: _update,
          onKey: _update,
          onDescription: _update,
        ),
      ),
      const SizedBox(height: 40),
      RowCard(
        children: [
          ActionRow(
            title: _p.archived ? 'Restore project' : 'Archive project',
            note: _p.archived
                ? 'It shows up in lists, search and reminders again.'
                : 'Hides it from lists, search and reminders. Nothing is lost.',
            button: OutlinedButton(
              onPressed: () => context.send(
                context.read<ProjectBloc>(),
                (r) => ProjectArchived(r, _p.id, archived: !_p.archived),
                success: _p.archived ? 'Project restored' : 'Project archived',
              ),
              child: Text(_p.archived ? 'Restore' : 'Archive'),
            ),
          ),
          ActionRow(
            title: 'Delete project',
            note: 'Deletes all its tasks, sprints and comments for good.',
            button: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              onPressed: () => showDeleteProjectDialog(context, _p),
              child: const Text('Delete'),
            ),
          ),
        ],
      ),
    ],
  );
}
