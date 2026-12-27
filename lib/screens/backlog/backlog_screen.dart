import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/backlog/widgets/backlog_row.dart';
import 'package:task_manager/screens/backlog/widgets/sprint_header.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/drag_scroller.dart';
import 'package:task_manager/widgets/filter_bar.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/quick_add.dart';

/// Plans sprints: open sprints on top, the backlog below. Tasks can be
/// dragged or moved with their menu.
class BacklogScreen extends StatefulWidget {
  const BacklogScreen({super.key});

  @override
  State<BacklogScreen> createState() => _BacklogScreenState();
}

class _BacklogScreenState extends State<BacklogScreen> {
  final _scroller = DragScroller();
  final _scroll = ScrollController();
  final GlobalKey<State<StatefulWidget>> _area = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scroller.add(_scroll, _area);
  }

  @override
  void dispose() {
    _scroller.stop();
    _scroll.dispose();
    super.dispose();
  }

  void _move(Task task, int? sprintId, int? beforeId) {
    if (beforeId == task.id) return;
    unawaited(
      context.send(
        context.read<TaskBloc>(),
        (r) => TaskSprintChanged(
          r,
          task.id,
          sprintId: sprintId,
          beforeTaskId: beforeId,
        ),
      ),
    );
  }

  static int? _nextId(List<Task> tasks, int i, Task moving) =>
      tasks.skip(i + 1).where((t) => t.id != moving.id).firstOrNull?.id;

  /// Subtasks follow their parent, so they are not listed or draggable.
  static bool _canPlan(Task t) =>
      t.type != TaskType.epic && t.type != TaskType.subtask;

  List<PopupMenuEntry<VoidCallback>> _menu(
    List<Task> tasks,
    int i,
    Sprint? section,
    List<Sprint> sprints,
  ) {
    final Task task = tasks[i];
    return [
      if (i > 0)
        PopupMenuItem(
          value: () => _move(task, section?.id, tasks[i - 1].id),
          child: const Text('Move up'),
        ),
      if (i < tasks.length - 1)
        PopupMenuItem(
          value: () => _move(task, section?.id, _nextId(tasks, i + 1, task)),
          child: const Text('Move down'),
        ),
      for (final s in sprints)
        if (s.id != section?.id)
          PopupMenuItem(
            value: () => _move(task, s.id, null),
            child: Text('Move to ${s.name}'),
          ),
      if (section != null)
        PopupMenuItem(
          value: () => _move(task, null, null),
          child: const Text('Move to backlog'),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Not `watch`: finished writes alone change nothing here.
    final (
      bool loaded,
      int? projectId,
      List<Task> visible,
      List<Task> all,
    ) = context.select((TaskBloc b) {
      final TaskState s = b.state;
      return (s.loaded, s.projectId, s.visible, s.tasks);
    });
    final bool filtered = context.select(
      (TaskBloc b) => !b.state.filter.isEmpty,
    );
    final SprintBlocState sprints = context.watch<SprintBloc>().state;
    if (!loaded || projectId == null) {
      return const ProjectLoadingView();
    }
    final List<Sprint> open = sprints.open;
    final bySection = <int?, List<Task>>{
      for (final s in open) s.id: [],
      null: [],
    };
    for (final Task t in visible.where(_canPlan)) {
      // Finished work outside a sprint is not backlog any more.
      if (t.sprintId == null && t.resolvedAt != null) continue;
      bySection[t.sprintId]?.add(t);
    }

    final items = <(Key, Widget Function(Key))>[];
    for (final section in <Sprint?>[...open, null]) {
      final List<Task> list = bySection[section?.id]!;
      items.add((
        ValueKey('header ${section?.id}'),
        (key) => TaskDropSlot(
          key: key,
          accepts: _canPlan,
          onDrop: (t, {required after}) => _move(
            t,
            section?.id,
            list.where((x) => x.id != t.id).firstOrNull?.id,
          ),
          child: SprintHeader(
            sprint: section,
            tasks: list,
            startBlocked: sprints.active != null
                ? 'Complete the active sprint first'
                // Not `list`: a filter may hide the sprint's tasks.
                : !all.any((t) => t.sprintId == section?.id)
                ? 'Add tasks to this sprint first'
                : null,
          ),
        ),
      ));
      for (final (i, task) in list.indexed) {
        items.add((
          ValueKey(task.id),
          (key) => TaskDropSlot(
            key: key,
            accepts: _canPlan,
            onDrop: (t, {required after}) =>
                _move(t, section?.id, after ? _nextId(list, i, t) : task.id),
            child: TaskDraggable(
              task: task,
              scroller: _scroller,
              feedback: SizedBox(width: 340, child: BacklogRow(task)),
              child: BacklogRow(
                task,
                menu: () => _menu(list, i, section, open),
              ),
            ),
          ),
        ));
      }
      items.add((
        ValueKey('footer ${section?.id}'),
        (key) => TaskDropSlot(
          key: key,
          accepts: _canPlan,
          onDrop: (t, {required after}) => _move(t, section?.id, null),
          // Closes the box that the header and the rows began.
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
            decoration: BoxDecoration(
              color: context.colors.surface,
              border: Border(
                left: BorderSide(color: context.colors.border),
                right: BorderSide(color: context.colors.border),
                bottom: BorderSide(color: context.colors.border),
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppTheme.radius),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      filtered
                          ? 'No tasks match the filter.'
                          : section == null
                          ? 'The backlog is empty.'
                          : 'Drag tasks here to plan this sprint.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                QuickAdd(projectId: projectId, sprintId: section?.id),
              ],
            ),
          ),
        ),
      ));
    }
    return Column(
      children: [
        const FilterBar(),
        Expanded(
          child: ListView.builder(
            key: _area,
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: items.length,
            // Keeps the open "Add task" field when tasks are added.
            findChildIndexCallback: (key) {
              final int i = items.indexWhere((item) => item.$1 == key);
              return i < 0 ? null : i;
            },
            itemBuilder: (_, i) => items[i].$2(items[i].$1),
          ),
        ),
      ],
    );
  }
}
