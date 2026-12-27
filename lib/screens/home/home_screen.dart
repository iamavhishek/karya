import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/home/home_bloc.dart';
import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/home_overview/home_overview.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/home/widgets/project_card.dart';
import 'package:task_manager/screens/home/widgets/project_dialog.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/motion.dart';
import 'package:task_manager/widgets/panel.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Start page: what needs attention, recent work and all projects.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (c) => HomeBloc(repo: c.read())..add(const HomeRefreshed()),
    child: Builder(
      builder: (context) {
        void refresh() => context.read<HomeBloc>().add(const HomeRefreshed());
        return MultiBlocListener(
          listeners: [
            BlocListener<ProjectBloc, ProjectState>(
              listenWhen: wroteData,
              listener: (_, _) => refresh(),
            ),
            BlocListener<ProposalBloc, ProposalState>(
              listenWhen: wroteData,
              listener: (_, _) => refresh(),
            ),
            BlocListener<TaskBloc, TaskState>(
              listenWhen: wroteData,
              listener: (_, _) => refresh(),
            ),
            BlocListener<AgentBloc, AgentState>(
              listenWhen: agentsWrote,
              listener: (_, _) => refresh(),
            ),
          ],
          child: const _Home(),
        );
      },
    ),
  );
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  /// More projects than this are shown as small tiles, with a search.
  static const int _few = 8;

  bool _showArchived = false;
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final ProjectState state = context.watch<ProjectBloc>().state;
    final HomeState home = context.watch<HomeBloc>().state;
    final int? lastId = context.select(
      (SettingsBloc b) => b.state.settings?.lastProjectId,
    );
    if (!state.loaded || !home.loaded) {
      return LoadingView(
        failed: state.failed && !state.loaded,
        onRetry: () {
          context.read<ProjectBloc>().add(const ProjectRefreshed());
          context.read<HomeBloc>().add(const HomeRefreshed());
        },
      );
    }
    if (state.projects.isEmpty) {
      return EmptyState(
        icon: Icons.waving_hand_outlined,
        title: 'Create your first project',
        message:
            'Give your work a home. Each project gets its own board, '
            'backlog and sprints.',
        action: FilledButton.icon(
          icon: const Icon(Icons.add, size: 18),
          label: const Text('New project'),
          onPressed: () => showProjectDialog(context),
        ),
      );
    }
    final HomeOverview overview = home.overview;
    ProjectProgress progress(Project p) =>
        overview.progress[p.id] ?? const ProjectProgress();
    final List<Project> active = _byLastWork(state.active, progress, lastId);
    final bool many = active.length > _few;
    final String query = many ? _find.trim().toLowerCase() : '';
    final List<Project> found = [
      for (final p in active)
        if ('${p.name} ${p.key} ${p.description}'.toLowerCase().contains(query))
          p,
    ];
    Widget grid(List<Project> projects) => many
        ? _Grid(
            minWidth: 240,
            gap: 12,
            children: [
              for (final p in projects) ProjectTile(p, progress: progress(p)),
            ],
          )
        : _Grid(
            minWidth: 280,
            children: [
              for (final p in projects) ProjectCard(p, progress: progress(p)),
            ],
          );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Greeting(overview.due),
          if (overview.recent.isNotEmpty || overview.due.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Work(overview),
          ] else if (active.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Start(active.first, allDone: overview.progress.isNotEmpty),
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  many ? 'Projects (${active.length})' : 'Projects',
                  style: context.text.titleLarge,
                ),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New project'),
                onPressed: () => showProjectDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (many) ...[
            TextField(
              decoration: const InputDecoration(
                hintText: 'Find a project by name or key',
                prefixIcon: Icon(Icons.search, size: 18),
              ),
              onChanged: (v) => setState(() => _find = v),
            ),
            const SizedBox(height: 12),
          ],
          if (active.isEmpty)
            Text(
              'All your projects are archived.',
              style: context.text.bodySmall,
            )
          else if (found.isEmpty)
            Text('No project matches.', style: context.text.bodySmall)
          else
            grid(found),
          if (state.archived.isNotEmpty) ...[
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: TurningArrow(open: _showArchived),
                label: Text('Archived (${state.archived.length})'),
                onPressed: () => setState(() => _showArchived = !_showArchived),
              ),
            ),
            Reveal(
              open: _showArchived,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Archived projects are hidden from search and reminders.',
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  grid(state.archived),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The project used last, then the ones worked on last. Those without tasks
/// follow in the order of their names.
List<Project> _byLastWork(
  List<Project> projects,
  ProjectProgress Function(Project) progress,
  int? lastId,
) {
  final worked = <(Project, DateTime)>[
    for (final p in projects)
      if (p.id != lastId)
        if (progress(p).lastChange case final at?) (p, at),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  return [
    ...projects.where((p) => p.id == lastId),
    for (final (p, _) in worked) p,
    ...projects.where((p) => p.id != lastId && progress(p).lastChange == null),
  ];
}

/// Due and recent tasks. Without due tasks the recent ones get all the room.
class _Work extends StatelessWidget {
  const _Work(this.overview);
  final HomeOverview overview;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final bool wide = box.maxWidth >= 736;
      final panels = [
        if (overview.due.isNotEmpty)
          _TaskPanel(
            title: 'Needs attention',
            tasks: overview.due,
            footer: DueLabel.new,
          ),
        if (overview.recent.isNotEmpty)
          _TaskPanel(
            title: 'Pick up where you left off',
            tasks: overview.recent,
            footer: (t) => StatusText(t.column),
            columns: overview.due.isNotEmpty
                ? 1
                : (box.maxWidth / 340).floor().clamp(1, 3),
          ),
      ];
      if (!wide || panels.length == 1) {
        return Column(
          children: [
            for (final (i, panel) in panels.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              panel,
            ],
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: panels.first),
            const SizedBox(width: 16),
            Expanded(child: panels.last),
          ],
        ),
      );
    },
  );
}

/// Says what to do while there is no open task anywhere.
class _Start extends StatelessWidget {
  const _Start(this.project, {required this.allDone});
  final Project project;
  final bool allDone;

  @override
  Widget build(BuildContext context) => Panel(
    title: allDone ? 'Everything is done' : 'Add your first task',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tasks you work on and tasks that are due will show up here.',
          style: context.text.bodySmall,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.view_kanban_outlined, size: 18),
          label: Text(
            'Open the board of ${project.name}',
            overflow: TextOverflow.ellipsis,
          ),
          onPressed: () =>
              context.go(RoutePath.view(project.id, ProjectView.board)),
        ),
      ],
    ),
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting(this.due);
  final List<Task> due;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final String greeting = switch (now.hour) {
      >= 5 && < 12 => 'Good morning',
      >= 12 && < 18 => 'Good afternoon',
      _ => 'Good evening',
    };
    final Member? me = context.select((MemberBloc b) => b.state.me);
    final int overdue = due.where(isOverdue).length;
    final int today = due.where((t) => daysUntil(t.dueDate!) == 0).length;
    final news = [
      if (overdue > 0) '${plural(overdue, 'task')} overdue',
      if (today > 0) '${plural(today, 'task')} due today',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          me == null ? greeting : '$greeting, ${me.name.split(' ').first}',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 2),
        Text(
          [DateFormat.MMMMEEEEd().format(now), ...news].join(' · '),
          style: context.text.bodyMedium?.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }
}

class _TaskPanel extends StatelessWidget {
  const _TaskPanel({
    required this.title,
    required this.tasks,
    required this.footer,
    this.columns = 1,
  });
  final String title;
  final List<Task> tasks;
  final Widget Function(Task) footer;
  final int columns;

  static const int _max = 6;

  Widget _line(BuildContext context, Task t) => TaskLine(
    projectId: t.projectId,
    taskId: t.id,
    leading: TypeIcon(t.type),
    title: t.title,
    footer: Row(
      children: [
        Text('${t.key}  ', style: context.text.bodySmall),
        Flexible(child: footer(t)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Panel(
    title: title,
    lines: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < tasks.length && i < _max; i += columns)
          Row(
            children: [
              for (var j = i; j < i + columns; j++) ...[
                if (j > i) const SizedBox(width: 8),
                Expanded(
                  child: j < tasks.length && j < _max
                      ? _line(context, tasks[j])
                      : const SizedBox(),
                ),
              ],
            ],
          ),
        if (tasks.length > _max)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Text(
              'and ${tasks.length - _max} more',
              style: context.text.bodySmall,
            ),
          ),
      ],
    ),
  );
}

/// Equal columns, as many as fit at [minWidth].
class _Grid extends StatelessWidget {
  const _Grid({required this.minWidth, this.gap = 16, required this.children});
  final double minWidth;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final int columns = ((box.maxWidth + gap) / (minWidth + gap))
          .floor()
          // No empty places at the end, but a single card is not stretched
          // over the whole window.
          .clamp(1, max(2, children.length));
      final double width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
