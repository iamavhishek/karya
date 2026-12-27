import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/board/widgets/column_dialog.dart';
import 'package:task_manager/screens/board/widgets/ghost_card.dart';
import 'package:task_manager/screens/board/widgets/task_card.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/drag_scroller.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/quick_add.dart';
import 'package:task_manager/widgets/undo_message.dart';

/// One board column with its cards, menu and quick add.
class BoardColumnView extends StatefulWidget {
  const BoardColumnView({
    super.key,
    required this.projectId,
    required this.column,
    required this.columns,
    required this.tasks,
    required this.scroller,
    required this.sprintId,
    this.ghosts = const [],
    this.suggested = const {},
  });

  final int projectId;
  final BoardColumn column;
  final List<BoardColumn> columns;
  final List<Task> tasks;
  final DragScroller scroller;

  /// Suggestions that would put a task here, each with the agent's name.
  final List<(String, ProposedChange)> ghosts;

  /// Tasks an agent suggests to change.
  final Set<int> suggested;

  /// Sprint for tasks added here.
  final int? sprintId;

  @override
  State<BoardColumnView> createState() => _BoardColumnViewState();
}

// Kept alive so a drag started on one phone page survives turning pages.
class _BoardColumnViewState extends State<BoardColumnView>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController();
  final GlobalKey<State<StatefulWidget>> _area = GlobalKey();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    widget.scroller.add(_scroll, _area);
  }

  @override
  void dispose() {
    widget.scroller.remove(_scroll);
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _move(Task task, int columnId, int? beforeId) async {
    if (beforeId == task.id) return;
    final String column = widget.columns
        .firstWhere((c) => c.id == columnId)
        .name;
    final MutationResult result = await context.send(
      context.read<TaskBloc>(),
      (r) => TaskMoved(r, task.id, columnId: columnId, beforeTaskId: beforeId),
    );
    // With a keyboard there is a shortcut; a message each time would nag.
    if (hasKeyboard || !result.ok || !mounted) return;
    if (task.columnId != columnId) {
      context.showUndo('${task.key} moved to $column');
    }
  }

  /// Id of the task after index [i], skipping [moving]; null at the end.
  int? _nextId(int i, Task moving) =>
      widget.tasks.skip(i + 1).where((t) => t.id != moving.id).firstOrNull?.id;

  void _shiftColumn(int by) {
    final List<int> ids = widget.columns.map((c) => c.id).toList();
    final int from = ids.indexOf(widget.column.id);
    ids.insert(from + by, ids.removeAt(from));
    unawaited(
      context.send(
        context.read<ProjectBloc>(),
        (r) => ProjectColumnsReordered(r, ids),
      ),
    );
  }

  List<PopupMenuEntry<VoidCallback>> _cardMenu(int i) {
    final Task task = widget.tasks[i];
    return [
      if (i > 0)
        PopupMenuItem(
          value: () => _move(task, widget.column.id, widget.tasks[i - 1].id),
          child: const Text('Move up'),
        ),
      if (i < widget.tasks.length - 1)
        PopupMenuItem(
          value: () => _move(task, widget.column.id, _nextId(i + 1, task)),
          child: const Text('Move down'),
        ),
      for (final c in widget.columns)
        if (c.id != widget.column.id)
          PopupMenuItem(
            value: () => _move(task, c.id, null),
            child: Text('Move to ${c.name}'),
          ),
    ];
  }

  static const ValueKey<String> _quickAddKey = ValueKey('quick add');

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final AppColors c = context.colors;
    final BoardColumn column = widget.column;
    final List<Task> tasks = widget.tasks;
    final int index = widget.columns.indexWhere((x) => x.id == column.id);
    return DragTarget<Task>(
      key: _area,
      onAcceptWithDetails: (d) => _move(d.data, column.id, null),
      builder: (context, incoming, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: incoming.isEmpty ? c.sunken : c.accentSoft,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 9,
                    color: c.category(column.category),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            column.name,
                            style: context.text.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${tasks.length}', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  MoreMenu(
                    tooltip: 'Options for ${column.name}',
                    items: () => [
                      PopupMenuItem(
                        value: () => showColumnDialog(context, column: column),
                        child: const Text('Edit column'),
                      ),
                      if (index > 0)
                        PopupMenuItem(
                          value: () => _shiftColumn(-1),
                          child: const Text('Move left'),
                        ),
                      if (index < widget.columns.length - 1)
                        PopupMenuItem(
                          value: () => _shiftColumn(1),
                          child: const Text('Move right'),
                        ),
                      PopupMenuItem(
                        value: () => deleteColumn(
                          context,
                          column,
                          // Also counts tasks hidden by filters.
                          context
                              .read<TaskBloc>()
                              .state
                              .tasks
                              .where((t) => t.columnId == column.id)
                              .length,
                        ),
                        child: Text(
                          'Delete column',
                          style: TextStyle(color: context.colors.danger),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: tasks.length + widget.ghosts.length + 1,
                // Keeps the open "Add task" field when tasks are added.
                findChildIndexCallback: (key) {
                  if (key == _quickAddKey) {
                    return tasks.length + widget.ghosts.length;
                  }
                  final int i = tasks.indexWhere((t) => ValueKey(t.id) == key);
                  return i < 0 ? null : i;
                },
                itemBuilder: (context, i) {
                  if (i >= tasks.length &&
                      i < tasks.length + widget.ghosts.length) {
                    final (String agent, ProposedChange change) =
                        widget.ghosts[i - tasks.length];
                    return Padding(
                      key: ValueKey('ghost ${change.id}'),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: GhostCard(agent: agent, change: change),
                    );
                  }
                  if (i >= tasks.length) {
                    return QuickAdd(
                      key: _quickAddKey,
                      projectId: widget.projectId,
                      columnId: column.id,
                      sprintId: widget.sprintId,
                    );
                  }
                  final Task task = tasks[i];
                  final card = TaskCard(
                    task,
                    menu: () => _cardMenu(i),
                    suggested: widget.suggested.contains(task.id),
                  );
                  return TaskDropSlot(
                    key: ValueKey(task.id),
                    onDrop: (dropped, {required after}) => _move(
                      dropped,
                      column.id,
                      after ? _nextId(i, dropped) : task.id,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: TaskDraggable(
                        task: task,
                        scroller: widget.scroller,
                        feedback: SizedBox(width: 260, child: TaskCard(task)),
                        child: card,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
