import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/color_picker.dart';
import 'package:task_manager/widgets/section_page.dart';

/// Creates a project and opens it.
Future<void> showProjectDialog(BuildContext context) async {
  final GoRouter router = GoRouter.of(context);
  final int? id = await showDialog<int>(
    context: context,
    builder: (_) => const _ProjectDialog(),
  );
  if (id != null) {
    router.go(RoutePath.view(id, ProjectView.board));
  }
}

/// "Mobile App" becomes "MA", "Website" becomes "WEB".
String suggestProjectKey(String name) {
  final List<String> words = name
      .toUpperCase()
      .split(RegExp('[^A-Z0-9]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '';
  final String key = words.length == 1
      ? words.first
      : words.map((w) => w[0]).join();
  return key.substring(0, key.length.clamp(0, words.length == 1 ? 3 : 5));
}

/// Name, key, description and colour of a project.
class ProjectFields extends StatelessWidget {
  const ProjectFields({
    super.key,
    required this.name,
    required this.projectKey,
    required this.description,
    required this.color,
    required this.onColor,
    this.onName,
    this.onKey,
    this.onDescription,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController name;
  final TextEditingController projectKey;
  final TextEditingController description;
  final int color;
  final ValueChanged<int> onColor;
  final ValueChanged<String>? onName;
  final ValueChanged<String>? onKey;
  final ValueChanged<String>? onDescription;
  final VoidCallback? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 4),
      FieldRow(
        children: [
          TextField(
            controller: name,
            autofocus: autofocus,
            decoration: const InputDecoration(labelText: 'Name'),
            onChanged: onName,
            onSubmitted: (_) => onSubmitted?.call(),
          ),
          TextField(
            controller: projectKey,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Key',
              helperText: 'Starts every task number, like APP-12',
              helperMaxLines: 2,
            ),
            onChanged: onKey,
            onSubmitted: (_) => onSubmitted?.call(),
          ),
        ],
      ),
      const SizedBox(height: 16),
      TextField(
        controller: description,
        minLines: 4,
        maxLines: 10,
        decoration: const InputDecoration(
          labelText: 'Description',
          hintText: 'What is this project about?',
          alignLabelWithHint: true,
        ),
        onChanged: onDescription,
      ),
      const SizedBox(height: 12),
      ColorPicker(value: color, onChanged: onColor),
    ],
  );
}

class _ProjectDialog extends StatefulWidget {
  const _ProjectDialog();

  @override
  State<_ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends State<_ProjectDialog> {
  final _name = TextEditingController();
  final _key = TextEditingController();
  final _description = TextEditingController();
  late int _color =
      context.read<ProjectBloc>().state.projects.length %
      AppColors.palette.length;
  bool _keyEdited = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _key.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final MutationResult result =
        await sendMutation<ProjectEvent, ProjectState>(
          context.read<ProjectBloc>(),
          (r) => ProjectSaved(
            r,
            name: _name.text,
            key: _key.text,
            description: _description.text,
            color: _color,
          ),
        );
    if (!mounted) return;
    if (result.ok) return Navigator.pop(context, result.id);
    setState(() {
      _saving = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) => SubmitShortcut(
    onSubmit: _save,
    child: AppDialog(
      title: 'New project',
      width: 580,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Create project'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProjectFields(
            name: _name,
            projectKey: _key,
            description: _description,
            color: _color,
            autofocus: true,
            onColor: (c) => setState(() => _color = c),
            onName: (v) {
              if (!_keyEdited) _key.text = suggestProjectKey(v);
            },
            onKey: (_) => _keyEdited = true,
            onSubmitted: _save,
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            Text(error, style: TextStyle(color: context.colors.danger)),
          ],
        ],
      ),
    ),
  );
}
