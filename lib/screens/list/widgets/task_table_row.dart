import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Columns of the task table with their share of the width.
enum TaskColumn {
  key('Key', 11),
  title('Title', 28),
  status('Status', 15),
  priority('Priority', 13),
  assignee('Assignee', 13),
  points('Points', 8),
  due('Due', 16),
  updated('Updated', 10);

  const TaskColumn(this.label, this.flex);
  final String label;
  final int flex;
}

/// Sorted copy of [tasks]. Empty values always come last; ties keep the
/// task number order.
List<Task> sortTasks(
  List<Task> tasks,
  TaskColumn by, {
  required bool ascending,
  required Map<int, int> columnOrder,
}) {
  Comparable<Object>? value(Task t) => switch (by) {
    TaskColumn.key => t.number as Comparable<Object>,
    TaskColumn.title => t.title.toLowerCase(),
    TaskColumn.status => (columnOrder[t.columnId] ?? 0) as Comparable<Object>,
    TaskColumn.priority => t.priority.index as Comparable<Object>,
    TaskColumn.assignee => t.assignee?.name.toLowerCase(),
    TaskColumn.points => t.storyPoints as Comparable<Object>?,
    TaskColumn.due => t.dueDate as Comparable<Object>?,
    TaskColumn.updated => t.updatedAt as Comparable<Object>,
  };
  return [...tasks]..sort((a, b) {
    final Comparable<Object>? x = value(a);
    final Comparable<Object>? y = value(b);
    if (x == null && y == null) return a.number.compareTo(b.number);
    if (x == null) return 1;
    if (y == null) return -1;
    final int order = ascending ? x.compareTo(y) : y.compareTo(x);
    return order != 0 ? order : a.number.compareTo(b.number);
  });
}

class TaskTableHeader extends StatelessWidget {
  const TaskTableHeader({
    super.key,
    required this.sort,
    required this.ascending,
    required this.onSort,
  });
  final TaskColumn sort;
  final bool ascending;
  final ValueChanged<TaskColumn> onSort;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.sunken,
      border: Border(bottom: BorderSide(color: context.colors.border)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: [
        for (final c in TaskColumn.values)
          Expanded(
            flex: c.flex,
            child: Semantics(
              button: true,
              label: c == sort
                  ? '${c.label}, sorted ${ascending ? 'ascending' : 'descending'}'
                  : 'Sort by ${c.label}',
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onSort(c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          c.label,
                          style: context.text.labelMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (c == sort)
                        Icon(
                          ascending ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 14,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class TaskTableRow extends StatelessWidget {
  const TaskTableRow(this.task, {super.key});
  final Task task;

  @override
  Widget build(BuildContext context) {
    final Task t = task;
    Widget text(String value) =>
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis);
    Widget cell(TaskColumn c) => switch (c) {
      TaskColumn.key => Row(
        children: [
          TypeIcon(t.type, size: 16),
          const SizedBox(width: 6),
          Flexible(child: text(t.key)),
        ],
      ),
      TaskColumn.title => text(t.title),
      TaskColumn.status => StatusPill(t.column),
      TaskColumn.priority => Row(
        children: [
          PriorityIcon(t.priority, size: 16),
          const SizedBox(width: 4),
          Flexible(child: text(t.priority.displayName)),
        ],
      ),
      TaskColumn.assignee => text(t.assignee?.name ?? '–'),
      TaskColumn.points => text(t.storyPoints?.toString() ?? '–'),
      TaskColumn.due => t.dueDate == null ? text('–') : DueLabel(t),
      TaskColumn.updated => text(formatDay(t.updatedAt)),
    };
    return InkWell(
      onTap: () => context.openTask(t.projectId, t.id),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.colors.border)),
        ),
        child: Row(
          children: [
            for (final c in TaskColumn.values)
              Expanded(
                flex: c.flex,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Align(alignment: Alignment.centerLeft, child: cell(c)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
