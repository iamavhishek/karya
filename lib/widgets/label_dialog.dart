import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/color_picker.dart';

/// Adds a label to the open project, or edits [label]; returns its id.
Future<int?> showLabelDialog(BuildContext context, {Label? label}) =>
    showDialog<int>(context: context, builder: (_) => _LabelDialog(label));

class _LabelDialog extends StatefulWidget {
  const _LabelDialog(this.label);
  final Label? label;

  @override
  State<_LabelDialog> createState() => _LabelDialogState();
}

class _LabelDialogState extends State<_LabelDialog> {
  late final _name = TextEditingController(text: widget.label?.name);
  late final _description = TextEditingController(
    text: widget.label?.description,
  );
  late int _color =
      widget.label?.color ??
      context.read<ProjectBloc>().state.labels.length %
          AppColors.palette.length;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final MutationResult result =
        await sendMutation<ProjectEvent, ProjectState>(
          context.read<ProjectBloc>(),
          (r) => ProjectLabelSaved(
            r,
            id: widget.label?.id,
            name: _name.text,
            color: _color,
            description: _description.text,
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
      title: widget.label == null ? 'New label' : 'Edit label',
      width: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(widget.label == null ? 'Add label' : 'Save'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Label name'),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _description,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'When to use it (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          ColorPicker(
            value: _color,
            onChanged: (c) => setState(() => _color = c),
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
