import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/select_field.dart';

/// Adds a column to the open project, or edits [column].
Future<void> showColumnDialog(BuildContext context, {BoardColumn? column}) =>
    showDialog<void>(context: context, builder: (_) => _ColumnDialog(column));

/// Deletes [column]; when it has tasks the user picks where they go.
Future<void> deleteColumn(
  BuildContext context,
  BoardColumn column,
  int taskCount,
) async {
  final ProjectBloc bloc = context.read<ProjectBloc>();
  int? target;
  if (taskCount == 0) {
    final bool sure = await confirm(
      context,
      title: 'Delete "${column.name}"?',
      message: 'The column is empty.',
      action: 'Delete',
      danger: true,
    );
    if (!sure) return;
  } else {
    target = await showDialog<int>(
      context: context,
      builder: (_) => _MoveTasksDialog(
        column,
        taskCount,
        bloc.state.columns.where((c) => c.id != column.id).toList(),
      ),
    );
    if (target == null) return;
  }
  if (!context.mounted) return;
  await context.send(
    bloc,
    (r) => ProjectColumnDeleted(r, column.id, moveTasksTo: target),
  );
}

class _ColumnDialog extends StatefulWidget {
  const _ColumnDialog(this.column);
  final BoardColumn? column;

  @override
  State<_ColumnDialog> createState() => _ColumnDialogState();
}

class _ColumnDialogState extends State<_ColumnDialog> {
  late final _name = TextEditingController(text: widget.column?.name);
  late ColumnCategory _category =
      widget.column?.category ?? ColumnCategory.inProgress;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final MutationResult result =
        await sendMutation<ProjectEvent, ProjectState>(
          context.read<ProjectBloc>(),
          (r) => ProjectColumnSaved(
            r,
            id: widget.column?.id,
            name: _name.text,
            category: _category,
          ),
        );
    if (!mounted) return;
    if (result.ok) return Navigator.pop(context);
    setState(() {
      _saving = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) => AppDialog(
    title: widget.column == null ? 'New column' : 'Edit column',
    width: 400,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: const Text('Save'),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        TextField(
          controller: _name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 16),
        SelectField<ColumnCategory>(
          label: 'Tasks here are',
          value: _category,
          options: [
            for (final c in ColumnCategory.values)
              (value: c, label: c.displayName, icon: null),
          ],
          onChanged: (c) => setState(() => _category = c),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Text(error, style: TextStyle(color: context.colors.danger)),
        ],
      ],
    ),
  );
}

class _MoveTasksDialog extends StatefulWidget {
  const _MoveTasksDialog(this.column, this.count, this.others);
  final BoardColumn column;
  final int count;
  final List<BoardColumn> others;

  @override
  State<_MoveTasksDialog> createState() => _MoveTasksDialogState();
}

class _MoveTasksDialogState extends State<_MoveTasksDialog> {
  late int _target = widget.others.first.id;

  @override
  Widget build(BuildContext context) => AppDialog(
    title: 'Delete "${widget.column.name}"?',
    width: 420,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: dangerButtonStyle(context),
        onPressed: () => Navigator.pop(context, _target),
        child: const Text('Move and delete'),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Choose where its ${plural(widget.count, 'task')} should go.'),
        const SizedBox(height: 16),
        SelectField<int>(
          label: 'Move to',
          value: _target,
          options: [
            for (final c in widget.others)
              (value: c.id, label: c.name, icon: null),
          ],
          onChanged: (v) => setState(() => _target = v),
        ),
      ],
    ),
  );
}
