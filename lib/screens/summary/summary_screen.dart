import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/blocs/activity/activity_bloc.dart';
import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_filter.dart';
import 'package:task_manager/screens/board/board_screen.dart'
    show sprintTimeLeft;
import 'package:task_manager/screens/task_detail/widgets/activity_section.dart'
    show describeActivity;
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/motion.dart';
import 'package:task_manager/widgets/panel.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Project overview: counts, due dates, sprint progress, recent changes.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Not `watch`: finished writes alone change nothing here.
    final (bool loaded, int? projectId, List<Task> tasks) = context.select(
      (TaskBloc b) => (b.state.loaded, b.state.projectId, b.state.tasks),
    );
    final List<BoardColumn> columns = context.select(
      (ProjectBloc b) => b.state.columns,
    );
    final Sprint? sprint = context.select((SprintBloc b) => b.state.active);
    if (!loaded || projectId == null) {
      return const ProjectLoadingView();
    }
    if (tasks.isEmpty) {
      return const EmptyState(
        icon: Icons.insights_outlined,
        title: 'Nothing to summarise yet',
        message: 'Add some tasks and come back.',
      );
    }
    final Iterable<Task> open = tasks.where((t) => t.resolvedAt == null);
    final List<Task> due =
        open
            .where((t) => t.dueDate != null && daysUntil(t.dueDate!) <= 7)
            .toList()
          ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    final gaps = <(TaskGap, int)>[
      for (final g in TaskGap.values)
        if (tasks.where((t) => TaskFilter.lacks(t, g)).length case final n
            when n > 0)
          (g, n),
    ];
    final priorities = <(String, int, Color)>[
      for (final p in TaskPriority.values.reversed)
        if (open.where((t) => t.priority == p).length case final n when n > 0)
          (p.displayName, n, context.colors.priority(p)),
    ];
    final types = <(String, int, Color)>[
      for (final type in TaskType.values)
        if (tasks.where((t) => t.type == type).length case final n when n > 0)
          (type.displayName, n, context.colors.taskType(type)),
    ];
    // Only what says something: one single bar compares nothing.
    final panels = <Widget>[
      Panel(
        title: 'By status',
        child: _Bars([
          for (final c in columns)
            (
              c.name,
              tasks.where((t) => t.columnId == c.id).length,
              context.colors.category(c.category),
            ),
        ]),
      ),
      if (gaps.isNotEmpty) _ToPlan(projectId: projectId, gaps: gaps),
      if (sprint != null)
        Panel(title: sprint.name, child: _SprintProgress(sprint, tasks)),
      if (priorities.length > 1)
        Panel(title: 'Open tasks by priority', child: _Bars(priorities)),
      if (types.length > 1) Panel(title: 'By type', child: _Bars(types)),
      if (open.any((t) => t.dueDate != null)) _Due(due),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final double room = box.maxWidth - 32;
        final int count = (box.maxWidth / 380).floor().clamp(1, 3);
        final int before = panels.length % count;
        // The activity comes last and takes what is left of its row.
        final double width =
            (room - _gap * (count - 1)) / count * (count - before) +
            _gap * (count - before - 1);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _Rows(
            count: count,
            children: [
              ...panels,
              Panel(
                title: 'Recent activity',
                lines: true,
                child: _Recent(projectId, wide: width >= 640),
              ),
            ],
          ),
        );
      },
    );
  }
}

const double _gap = 16;

/// Rows of [count] equal columns. Panels in a row are equally high, and the
/// last panel fills its row, so all edges line up.
class _Rows extends StatelessWidget {
  const _Rows({required this.count, required this.children});
  final int count;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final double column = (box.maxWidth - _gap * (count - 1)) / count;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i += count) ...[
            if (i > 0) const SizedBox(height: _gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < min(i + count, children.length); j++) ...[
                    if (j > i) const SizedBox(width: _gap),
                    if (j == children.length - 1)
                      Expanded(child: children[j])
                    else
                      SizedBox(width: column, child: children[j]),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// Height of a line in every panel, so lines match across panels.
const double _lineHeight = 36;

class _Due extends StatelessWidget {
  const _Due(this.due);
  final List<Task> due;

  static const int _max = 6;

  @override
  Widget build(BuildContext context) => Panel(
    title: 'Overdue and due in 7 days',
    lines: due.isNotEmpty,
    child: due.isEmpty
        ? Text('Nothing due soon', style: context.text.bodySmall)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final t in due.take(_max))
                TaskLine(
                  projectId: t.projectId,
                  taskId: t.id,
                  leading: TypeIcon(t.type, size: 16),
                  title: t.title,
                  footer: DueLabel(t),
                ),
              if (due.length > _max)
                Padding(
                  padding: Panel.lineInset,
                  child: Text(
                    'and ${due.length - _max} more',
                    style: context.text.bodySmall,
                  ),
                ),
            ],
          ),
  );
}

/// What open tasks still lack. Each line opens the list of those tasks.
class _ToPlan extends StatelessWidget {
  const _ToPlan({required this.projectId, required this.gaps});
  final int projectId;
  final List<(TaskGap, int)> gaps;

  @override
  Widget build(BuildContext context) => Panel(
    title: 'Open tasks without',
    lines: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (gap, count) in gaps)
          PressLine(
            minHeight: _lineHeight,
            onTap: () {
              context.read<TaskBloc>().add(
                TaskFilterChanged(TaskFilter(missing: {gap})),
              );
              unawaited(
                context.goGuarded(RoutePath.view(projectId, ProjectView.list)),
              );
            },
            child: Row(
              children: [
                Icon(
                  switch (gap) {
                    TaskGap.assignee => Icons.person_outline,
                    TaskGap.dueDate => Icons.event_outlined,
                    TaskGap.estimate => Icons.speed_outlined,
                  },
                  size: 18,
                  color: context.colors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(gap.displayName)),
                Text('$count', semanticsLabel: plural(count, 'task')),
                const SizedBox(width: 4),
                _AtEdge(
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: context.colors.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Labelled horizontal bars; every bar shows its number.
class _Bars extends StatelessWidget {
  const _Bars(this.rows);
  final List<(String, int, Color)> rows;

  @override
  Widget build(BuildContext context) {
    final int max = rows.fold(1, (m, r) => r.$2 > m ? r.$2 : m);
    return Column(
      children: [
        for (final (label, count, color) in rows)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _lineHeight),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(label, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: ExcludeSemantics(
                    // The track also shows where there is nothing.
                    child: Container(
                      height: 8,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: context.colors.sunken,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: count / max,
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 28),
                  child: Text('$count', textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Arrow icons have empty space around them; this puts the arrow itself at
/// the edge, below the ends of the other lines.
class _AtEdge extends StatelessWidget {
  const _AtEdge(this.icon);
  final Widget icon;

  @override
  Widget build(BuildContext context) =>
      Transform.translate(offset: const Offset(5, 0), child: icon);
}

class _SprintProgress extends StatelessWidget {
  const _SprintProgress(this.sprint, this.tasks);
  final Sprint sprint;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final List<Task> inside = tasks
        .where((t) => t.sprintId == sprint.id && t.type != TaskType.subtask)
        .toList();
    final Iterable<Task> done = inside.where((t) => t.resolvedAt != null);
    int points(Iterable<Task> list) =>
        list.fold(0, (sum, t) => sum + (t.storyPoints ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${done.length} of ${plural(inside.length, 'task')} done'),
        const SizedBox(height: 8),
        ProgressBar(
          inside.isEmpty ? 0 : done.length / inside.length,
          height: 8,
          label: 'Sprint progress',
        ),
        const SizedBox(height: 8),
        Text(
          [
            '${points(done)} of ${plural(points(inside), 'point')}',
            if (sprint.endDate case final end?) sprintTimeLeft(end),
          ].join(' · '),
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent(this.projectId, {required this.wide});
  final int projectId;
  final bool wide;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(projectId),
    create: (c) =>
        ActivityBloc(repo: c.read(), projectId: projectId)
          ..add(const ActivityRefreshed()),
    child: BlocBuilder<ActivityBloc, ActivityState>(
      builder: (context, state) => MultiBlocListener(
        listeners: [
          BlocListener<TaskBloc, TaskState>(
            listenWhen: (a, b) => a.tasks != b.tasks || wroteData(a, b),
            listener: (context, _) =>
                context.read<ActivityBloc>().add(const ActivityRefreshed()),
          ),
          BlocListener<AgentBloc, AgentState>(
            listenWhen: agentsWrote,
            listener: (context, _) =>
                context.read<ActivityBloc>().add(const ActivityRefreshed()),
          ),
        ],
        child: _Entries(projectId, state.entries, wide: wide),
      ),
    ),
  );
}

typedef _Entry = (ActivityEntry, int, String, String);

String _by(ActivityEntry e) =>
    [?(e.member?.name ?? e.actor), formatDateTime(e.createdAt)].join(' · ');

class _Entries extends StatefulWidget {
  const _Entries(this.projectId, this.entries, {required this.wide});
  final int projectId;

  /// Whether there is room for who and when at the end of a line.
  final bool wide;

  /// Newest first.
  final List<_Entry> entries;

  @override
  State<_Entries> createState() => _EntriesState();
}

class _EntriesState extends State<_Entries> {
  static const int _max = 6;
  bool _all = false;

  Widget _line(_Entry entry) {
    final (ActivityEntry e, int taskId, String key, String title) = entry;
    return TaskLine(
      projectId: widget.projectId,
      taskId: taskId,
      title: '$key $title',
      subtitle: widget.wide
          ? describeActivity(e)
          : '${describeActivity(e)} · ${_by(e)}',
      trailing: widget.wide
          ? Text(_by(e), style: context.text.bodySmall)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<List<_Entry>> groups = _grouped(widget.entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in _all ? groups : groups.take(_max))
          if (group.length < 3)
            ...group.map(_line)
          else
            _CreatedTogether(
              key: ValueKey(group.last.$1.id),
              group: group,
              wide: widget.wide,
              lines: () => group.map(_line).toList(),
            ),
        if (groups.length > _max)
          TextButton.icon(
            // In line with the text above it.
            style: TextButton.styleFrom(padding: Panel.lineInset),
            iconAlignment: IconAlignment.end,
            icon: TurningArrow(open: _all),
            label: Text(_all ? 'Show less' : 'Show more'),
            onPressed: () => setState(() => _all = !_all),
          ),
      ],
    );
  }
}

/// Tasks made one after another on one day by the same person are one group.
List<List<_Entry>> _grouped(List<_Entry> entries) {
  final groups = <List<_Entry>>[];
  for (final entry in entries) {
    final ActivityEntry e = entry.$1;
    final ActivityEntry? before = groups.lastOrNull?.last.$1;
    final bool together =
        before != null &&
        e.field == ActivityField.created &&
        before.field == ActivityField.created &&
        e.member?.id == before.member?.id &&
        e.actor == before.actor &&
        dayOf(e.createdAt) == dayOf(before.createdAt);
    if (together) {
      groups.last.add(entry);
    } else {
      groups.add([entry]);
    }
  }
  return groups;
}

/// Several new tasks in one line, which opens to show each of them.
class _CreatedTogether extends StatefulWidget {
  const _CreatedTogether({
    super.key,
    required this.group,
    required this.wide,
    required this.lines,
  });
  final List<_Entry> group;
  final bool wide;
  final List<Widget> Function() lines;

  @override
  State<_CreatedTogether> createState() => _CreatedTogetherState();
}

class _CreatedTogetherState extends State<_CreatedTogether> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PressLine(
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${widget.group.last.$3} to ${widget.group.first.$3}'),
                    Text(
                      widget.wide
                          ? 'Tasks created'
                          : 'Tasks created · ${_by(widget.group.first.$1)}',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              if (widget.wide) ...[
                Text(_by(widget.group.first.$1), style: context.text.bodySmall),
                const SizedBox(width: 8),
              ],
              _AtEdge(TurningArrow(open: _open)),
            ],
          ),
        ),
      ),
      Reveal(
        open: _open,
        child: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Column(children: _open ? widget.lines() : const []),
        ),
      ),
    ],
  );
}
