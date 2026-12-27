import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/blocs/task_detail/task_detail_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/screens/task_detail/widgets/task_link_row.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/motion.dart';

/// Subtasks of a task, or the tasks of an epic, with progress.
class ChildrenSection extends StatefulWidget {
  const ChildrenSection(this.task, {super.key});
  final Task task;

  @override
  State<ChildrenSection> createState() => _ChildrenSectionState();
}

class _ChildrenSectionState extends State<ChildrenSection> {
  final _title = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final String title = _title.text.trim();
    if (title.isEmpty) return;
    final epic = widget.task.type == TaskType.epic;
    final MutationResult result = await context.send(
      context.read<TaskBloc>(),
      (r) => TaskCreated(
        r,
        widget.task.projectId,
        TaskDraft(
          type: epic ? TaskType.task : TaskType.subtask,
          title: title,
          parentId: widget.task.id,
        ),
      ),
    );
    if (!mounted || !result.ok) return;
    _title.clear();
    _focus.requestFocus();
  }

  void _toggle(Task child, bool done) {
    final List<BoardColumn> columns = context.read<ProjectBloc>().state.columns;
    final ColumnCategory category = done
        ? ColumnCategory.done
        : ColumnCategory.todo;
    final BoardColumn? target = columns
        .where((c) => c.category == category)
        .firstOrNull;
    if (target == null) return;
    unawaited(
      context.send(
        context.read<TaskBloc>(),
        (r) => TaskEdited(r, child.id, (d) => d.copyWith(columnId: target.id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Task> children = context.select(
      (TaskDetailBloc b) => b.state.children,
    );
    final int done = children.where((t) => t.resolvedAt != null).length;
    final epic = widget.task.type == TaskType.epic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                epic ? 'Tasks in this epic' : 'Subtasks',
                style: context.text.titleSmall,
              ),
            ),
            if (children.isNotEmpty)
              Text(
                '$done of ${children.length} done',
                style: context.text.bodySmall,
              ),
          ],
        ),
        if (children.isNotEmpty) ...[
          const SizedBox(height: 8),
          ProgressBar(done / children.length, label: 'Progress'),
          const SizedBox(height: 4),
        ],
        for (final child in children)
          TaskLinkRow(
            child,
            leading: Checkbox(
              value: child.resolvedAt != null,
              semanticLabel: 'Done: ${child.title}',
              onChanged: (v) => _toggle(child, v ?? false),
            ),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _title,
          focusNode: _focus,
          decoration: InputDecoration(
            hintText: epic ? 'Add a task to this epic' : 'Add a subtask',
            suffixIcon: IconButton(
              tooltip: 'Add',
              icon: const Icon(Icons.add, size: 20),
              onPressed: _add,
            ),
          ),
          onSubmitted: (_) => _add(),
        ),
      ],
    );
  }
}
