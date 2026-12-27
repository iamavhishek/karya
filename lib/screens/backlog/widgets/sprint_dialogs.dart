import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/select_field.dart';

Future<void> showEditSprintDialog(BuildContext context, Sprint sprint) =>
    showDialog<void>(
      context: context,
      builder: (_) => _SprintDialog(sprint, starting: false),
    );

Future<void> showStartSprintDialog(BuildContext context, Sprint sprint) =>
    showDialog<void>(
      context: context,
      builder: (_) => _SprintDialog(sprint, starting: true),
    );

Future<void> showCompleteSprintDialog(BuildContext context, Sprint sprint) =>
    showDialog<void>(context: context, builder: (_) => _CompleteDialog(sprint));

/// Edits name and goal; when [starting] also asks for the dates.
class _SprintDialog extends StatefulWidget {
  const _SprintDialog(this.sprint, {required this.starting});
  final Sprint sprint;
  final bool starting;

  @override
  State<_SprintDialog> createState() => _SprintDialogState();
}

class _SprintDialogState extends State<_SprintDialog> {
  late final _name = TextEditingController(text: widget.sprint.name);
  late final _goal = TextEditingController(text: widget.sprint.goal);
  DateTime _start = dayOf(DateTime.now());
  late DateTime _end = DateTime(_start.year, _start.month, _start.day + 14);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final SprintBloc bloc = context.read<SprintBloc>();
    MutationResult result = await sendMutation<SprintEvent, SprintBlocState>(
      bloc,
      (r) => SprintSaved(
        r,
        id: widget.sprint.id,
        name: _name.text,
        goal: _goal.text,
      ),
    );
    if (result.ok && widget.starting) {
      result = await sendMutation<SprintEvent, SprintBlocState>(
        bloc,
        (r) => SprintBegun(r, widget.sprint.id, _start, _end),
      );
    }
    if (!mounted) return;
    if (result.ok) return Navigator.pop(context);
    setState(() {
      _saving = false;
      _error = result.error;
    });
  }

  Widget _date(String label, DateTime value, ValueChanged<DateTime> onPicked) =>
      FieldFrame(
        label: label,
        onTap: () async {
          final DateTime? day = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2000),
            lastDate: DateTime(DateTime.now().year + 5),
          );
          if (day != null && mounted) setState(() => onPicked(day));
        },
        child: Text(formatDay(value)),
      );

  @override
  Widget build(BuildContext context) => AppDialog(
    title: widget.starting ? 'Start sprint' : 'Edit sprint',
    width: 440,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(widget.starting ? 'Start sprint' : 'Save'),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        TextField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: 16),
        if (widget.starting) ...[
          _date('Start date', _start, (d) => _start = d),
          const SizedBox(height: 16),
          _date('End date', _end, (d) => _end = d),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _goal,
          minLines: 3,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Goal',
            alignLabelWithHint: true,
          ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Text(error, style: TextStyle(color: context.colors.danger)),
        ],
      ],
    ),
  );
}

class _CompleteDialog extends StatefulWidget {
  const _CompleteDialog(this.sprint);
  final Sprint sprint;

  @override
  State<_CompleteDialog> createState() => _CompleteDialogState();
}

class _CompleteDialogState extends State<_CompleteDialog> {
  int? _target;

  @override
  Widget build(BuildContext context) {
    final Sprint sprint = widget.sprint;
    final List<Sprint> planned = context.select(
      (SprintBloc b) => b.state.planned,
    );
    final Iterable<Task> inside = context.watch<TaskBloc>().state.tasks.where(
      (t) => t.sprintId == sprint.id && t.type != TaskType.subtask,
    );
    final int open = inside.where((t) => t.resolvedAt == null).length;
    return AppDialog(
      title: 'Complete ${sprint.name}',
      width: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            unawaited(
              context.send(
                context.read<SprintBloc>(),
                (r) => SprintFinished(r, sprint.id, moveOpenTasksTo: _target),
                success: '${sprint.name} completed',
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('Complete sprint'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${plural(inside.length - open, 'task')} done, '
            '${plural(open, 'task')} still open.',
          ),
          if (open > 0) ...[
            const SizedBox(height: 16),
            SelectField<int?>(
              label: 'Move open tasks to',
              value: _target,
              options: [
                (value: null, label: 'Backlog', icon: null),
                for (final s in planned)
                  (value: s.id, label: s.name, icon: null),
              ],
              onChanged: (v) => setState(() => _target = v),
            ),
          ],
        ],
      ),
    );
  }
}
