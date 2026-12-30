import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/pane/pane_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/board/widgets/board_column_view.dart';
import 'package:task_manager/screens/board/widgets/column_dialog.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/breakpoints.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/pane_size.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/drag_scroller.dart';
import 'package:task_manager/widgets/filter_bar.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/resize_handle.dart';

/// Kanban board. With an active sprint it shows that sprint's tasks.
class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final _scroller = DragScroller();
  final _horizontal = ScrollController();
  final _pages = PageController(viewportFraction: 0.92);
  final GlobalKey<State<StatefulWidget>> _area = GlobalKey();
  bool _allTasks = false;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _scroller
      ..add(_horizontal, _area)
      ..add(_pages, _area);
  }

  @override
  void dispose() {
    _scroller.stop();
    _horizontal.dispose();
    _pages.dispose();
    super.dispose();
  }

  /// Epics group work and are not cards. Work of completed sprints is
  /// history, not board content.
  Iterable<Task> _cards(List<Task> tasks, SprintBlocState sprints) {
    final Sprint? active = sprints.active;
    return tasks.where((t) {
      if (t.type == TaskType.epic) return false;
      if (active != null && !_allTasks) return t.sprintId == active.id;
      return sprints.byId(t.sprintId)?.state != SprintState.completed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<BoardColumn> columns = context.select(
      (ProjectBloc b) => b.state.columns,
    );
    // Not `watch`: finished writes alone change nothing here.
    final (bool loaded, int? projectId, List<Task> visible) = context.select(
      (TaskBloc b) => (b.state.loaded, b.state.projectId, b.state.visible),
    );
    final SprintBlocState sprints = context.watch<SprintBloc>().state;
    if (!loaded || projectId == null || columns.isEmpty) {
      return const ProjectLoadingView();
    }
    final Sprint? active = sprints.active;
    final byColumn = <int, List<Task>>{for (final c in columns) c.id: []};
    for (final Task t in _cards(visible, sprints)) {
      byColumn[t.columnId]?.add(t);
    }
    final List<Proposal> proposals = context
        .select((ProposalBloc b) => b.state.pending)
        .where((p) => p.projectId == projectId)
        .toList();
    final ghosts = <int, List<(String, ProposedChange)>>{};
    for (final p in proposals) {
      for (final ProposedChange c in p.changes) {
        final int? target = c.columnId;
        // Only where the task itself would be on this board.
        if (target == null ||
            c.type == TaskType.epic ||
            (active != null && !_allTasks && c.sprintId != active.id)) {
          continue;
        }
        ghosts.putIfAbsent(target, () => []).add((p.agent, c));
      }
    }
    final Set<int> suggested = {
      for (final p in proposals)
        for (final c in p.changes) ?c.taskId,
    };
    final Map<String, double> shares = context.select(
      (PaneBloc b) => b.state.shares,
    );
    Widget column(BoardColumn c) => BoardColumnView(
      key: ValueKey(c.id),
      projectId: projectId,
      column: c,
      columns: columns,
      tasks: byColumn[c.id]!,
      scroller: _scroller,
      sprintId: _allTasks ? null : active?.id,
      ghosts: ghosts[c.id] ?? const [],
      suggested: suggested,
    );

    return Column(
      children: [
        FilterBar(
          leading: [
            if (active != null)
              _SprintInfo(
                sprint: active,
                allTasks: _allTasks,
                onChanged: (v) => setState(() => _allTasks = v),
              ),
          ],
        ),
        if (proposals.isNotEmpty) _ProposalBanner(proposals),
        Expanded(
          child: LayoutBuilder(
            key: _area,
            builder: (context, box) {
              final compact =
                  WindowSize.of(MediaQuery.sizeOf(context).width) ==
                  WindowSize.compact;
              if (compact) {
                return Column(
                  children: [
                    _ColumnTabs(
                      columns: columns,
                      counts: [for (final c in columns) byColumn[c.id]!.length],
                      selected: _page.clamp(0, columns.length - 1),
                      onSelected: (i) => _pages.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                    ),
                    Expanded(
                      child: PageView(
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _page = i),
                        children: [
                          for (final c in columns)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                              child: column(c),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              const gap = 12.0;
              const addWidth = 48.0;
              final double free =
                  box.maxWidth - 32 - addWidth - gap * columns.length;
              // Columns share the whole window; the limit only matters when
              // there are very few of them.
              final double normal = (free / columns.length).clamp(264.0, 640.0);
              const PaneSize pane = PaneSize.boardColumn;
              final double room = box.maxWidth;
              final widths = <int, double>{
                for (final c in columns)
                  c.id: pane.width(
                    shares[pane.key(c.id)],
                    room: room,
                    normal: normal,
                  ),
              };
              // The other columns keep the width they have now, so the edge
              // stays under the pointer.
              void resize(BoardColumn column, double asked) =>
                  context.read<PaneBloc>().add(
                    PanesResized({
                      for (final MapEntry(key: id, value: width)
                          in widths.entries)
                        pane.key(id):
                            (id == column.id
                                ? pane.limit(asked, room: room, normal: normal)
                                : width) /
                            room,
                    }),
                  );
              // Back to columns that share the window evenly.
              void reset() => context.read<PaneBloc>().add(
                PanesReset({for (final c in columns) pane.key(c.id)}),
              );
              return Scrollbar(
                controller: _horizontal,
                child: ListView(
                  controller: _horizontal,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    for (final c in columns)
                      Row(
                        children: [
                          SizedBox(width: widths[c.id], child: column(c)),
                          SizedBox(
                            width: gap,
                            child: ResizeHandle(
                              width: widths[c.id]!,
                              onResize: (asked) => resize(c, asked),
                              onReset: reset,
                            ),
                          ),
                        ],
                      ),
                    SizedBox(
                      width: addWidth,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: IconButton(
                          tooltip: 'Add column',
                          icon: const Icon(Icons.add),
                          onPressed: () => showColumnDialog(context),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Says that suggestions wait. Also needed when none shows as a card here.
class _ProposalBanner extends StatelessWidget {
  const _ProposalBanner(this.proposals);
  final List<Proposal> proposals;

  @override
  Widget build(BuildContext context) {
    final int changes = proposals.fold(0, (n, p) => n + p.changes.length);
    final String who = {for (final p in proposals) p.agent}.join(' and ');
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.fromLTRB(12, 2, 4, 2),
      decoration: BoxDecoration(
        color: context.colors.purple.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, size: 16, color: context.colors.purple),
          const SizedBox(width: 8),
          Expanded(child: Text('$who suggested ${plural(changes, 'change')}')),
          TextButton(
            onPressed: () => context.goGuarded(RoutePath.proposals),
            child: const Text('Review'),
          ),
        ],
      ),
    );
  }
}

class _SprintInfo extends StatelessWidget {
  const _SprintInfo({
    required this.sprint,
    required this.allTasks,
    required this.onChanged,
  });
  final Sprint sprint;
  final bool allTasks;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              sprint.name,
              style: context.text.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (sprint.endDate case final end?)
            Text(sprintTimeLeft(end), style: context.text.bodySmall),
        ],
      ),
      const SizedBox(width: 12),
      Tooltip(
        message: 'Also show tasks outside this sprint',
        child: FilterToggle(
          label: 'All tasks',
          selected: allTasks,
          onChanged: onChanged,
        ),
      ),
      const SizedBox(width: 4),
    ],
  );
}

String sprintTimeLeft(DateTime end) => switch (daysUntil(end)) {
  < 0 => 'Ended ${formatDay(end)}',
  0 => 'Ends today',
  final int days => '${plural(days, 'day')} left',
};

class _ColumnTabs extends StatelessWidget {
  const _ColumnTabs({
    required this.columns,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });
  final List<BoardColumn> columns;
  final List<int> counts;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
    child: Row(
      children: [
        for (final (i, c) in columns.indexed)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text('${c.name} ${counts[i]}'),
              selected: i == selected,
              onSelected: (_) => onSelected(i),
            ),
          ),
        IconButton(
          tooltip: 'Add column',
          icon: const Icon(Icons.add),
          onPressed: () => showColumnDialog(context),
        ),
      ],
    ),
  );
}
