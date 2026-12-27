import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/board/widgets/column_dialog.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Board columns of the open project; dragged into order.
class ColumnSettings extends StatelessWidget {
  const ColumnSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final List<BoardColumn> columns = context.select(
      (ProjectBloc b) => b.state.columns,
    );
    final List<Task> tasks = context.select((TaskBloc b) => b.state.tasks);
    int count(BoardColumn c) => tasks.where((t) => t.columnId == c.id).length;
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorderItem: (from, to) {
        final List<int> ids = [for (final c in columns) c.id];
        ids.insert(to, ids.removeAt(from));
        unawaited(
          context.send(
            context.read<ProjectBloc>(),
            (r) => ProjectColumnsReordered(r, ids),
          ),
        );
      },
      children: [
        for (final (i, c) in columns.indexed)
          Padding(
            key: ValueKey(c.id),
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: context.colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                side: BorderSide(color: context.colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 8, 6),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(
                            Icons.drag_indicator,
                            size: 20,
                            color: context.colors.muted,
                            semanticLabel: 'Move ${c.name}',
                          ),
                        ),
                      ),
                    ),
                    ColorDot(context.colors.category(c.category), size: 10),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: context.text.labelLarge),
                          Text(
                            '${c.category.displayName} · '
                            '${plural(count(c), 'task')}',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit ${c.name}',
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => showColumnDialog(context, column: c),
                    ),
                    IconButton(
                      tooltip: 'Delete ${c.name}',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () => deleteColumn(context, c, count(c)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
