import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/widgets/app_dialog.dart';

/// "Add task" button that turns into a title field. Enter adds the task
/// and keeps the field open for the next one.
class QuickAdd extends StatefulWidget {
  const QuickAdd({
    super.key,
    required this.projectId,
    this.columnId,
    this.sprintId,
  });
  final int projectId;
  final int? columnId;
  final int? sprintId;

  @override
  State<QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends State<QuickAdd> {
  final _title = TextEditingController();
  late final _focus = FocusNode()..addListener(_onFocus);
  bool _open = false;

  void _onFocus() {
    if (!_focus.hasFocus && _title.text.trim().isEmpty && mounted) {
      setState(() => _open = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final String title = _title.text.trim();
    if (title.isEmpty) return setState(() => _open = false);
    _title.clear();
    _focus.requestFocus();
    final MutationResult result = await context.send(
      context.read<TaskBloc>(),
      (r) => TaskCreated(
        r,
        widget.projectId,
        TaskDraft(
          type: TaskType.task,
          title: title,
          columnId: widget.columnId,
          sprintId: widget.sprintId,
        ),
      ),
    );
    if (!result.ok && mounted && _title.text.isEmpty) _title.text = title;
  }

  @override
  Widget build(BuildContext context) => _open
      ? Padding(
          padding: const EdgeInsets.all(4),
          child: TextField(
            controller: _title,
            focusNode: _focus,
            decoration: InputDecoration(
              hintText: 'What needs to be done?',
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
            ),
            onEditingComplete: () {},
            onSubmitted: (_) => _add(),
          ),
        )
      : Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add task'),
            onPressed: () {
              setState(() => _open = true);
              // Not autofocus: that is ignored when the button had focus.
              _focus.requestFocus();
            },
          ),
        );
}
