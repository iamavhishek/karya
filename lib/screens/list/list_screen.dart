import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/list/widgets/task_table_row.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/filter_bar.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Every task of the project in a sortable table, or cards on phones.
class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final _horizontal = ScrollController();
  TaskColumn _sort = TaskColumn.key;
  bool _ascending = false;

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  void _sortBy(TaskColumn column) => setState(() {
    _ascending = column != _sort || !_ascending;
    _sort = column;
  });

  @override
  Widget build(BuildContext context) {
    // Not `watch`: finished writes alone do not change the table.
    final (bool loaded, List<Task> visible, bool noTasks) = context.select(
      (TaskBloc b) => (b.state.loaded, b.state.visible, b.state.tasks.isEmpty),
    );
    final List<BoardColumn> columns = context.select(
      (ProjectBloc b) => b.state.columns,
    );
    if (!loaded) return const ProjectLoadingView();
    final Map<int, int> order = {for (final (i, c) in columns.indexed) c.id: i};
    final List<Task> tasks = sortTasks(
      visible,
      _sort,
      ascending: _ascending,
      columnOrder: order,
    );
    return Column(
      children: [
        const FilterBar(),
        const Divider(),
        Expanded(
          child: tasks.isEmpty
              ? EmptyState(
                  icon: Icons.table_rows_outlined,
                  title: noTasks ? 'No tasks yet' : 'No tasks match the filter',
                )
              : LayoutBuilder(
                  builder: (context, box) => box.maxWidth < 600
                      ? _cards(tasks)
                      : _table(context, tasks, box.maxWidth),
                ),
        ),
      ],
    );
  }

  Widget _cards(List<Task> tasks) => ListView.separated(
    itemCount: tasks.length,
    separatorBuilder: (_, _) => const Divider(),
    itemBuilder: (context, i) {
      final Task t = tasks[i];
      return ListTile(
        leading: TypeIcon(t.type),
        title: Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(t.key, style: context.text.labelSmall),
              StatusPill(t.column),
              PriorityIcon(t.priority, size: 16),
              if (t.dueDate != null) DueLabel(t),
            ],
          ),
        ),
        trailing: MemberAvatar(t.assignee),
        onTap: () => context.openTask(t.projectId, t.id),
      );
    },
  );

  Widget _table(BuildContext context, List<Task> tasks, double available) {
    final width = available < 1048 ? 1048.0 : available;
    return Scrollbar(
      controller: _horizontal,
      child: SingleChildScrollView(
        controller: _horizontal,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: Column(
            children: [
              TaskTableHeader(
                sort: _sort,
                ascending: _ascending,
                onSort: _sortBy,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (_, i) => TaskTableRow(tasks[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
