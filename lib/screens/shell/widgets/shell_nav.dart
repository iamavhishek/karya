import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/screens/home/widgets/project_dialog.dart';
import 'package:task_manager/screens/shell/widgets/shortcuts_dialog.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/motion.dart';
import 'package:task_manager/widgets/shortcut_keys.dart';
import 'package:task_manager/widgets/task_badges.dart';

typedef _Destination = ({
  String label,
  IconData icon,
  String path,
  bool selected,
});

IconData _viewIcon(ProjectView v) => switch (v) {
  ProjectView.summary => Icons.insights_outlined,
  ProjectView.board => Icons.view_kanban_outlined,
  ProjectView.backlog => Icons.format_list_bulleted,
  ProjectView.list => Icons.table_rows_outlined,
  ProjectView.settings => Icons.tune,
};

List<_Destination> _views(RouteLocation here, int projectId) => [
  for (final v in ProjectView.values)
    (
      label: v.label,
      icon: _viewIcon(v),
      path: RoutePath.view(projectId, v),
      selected: here.view == v,
    ),
];

List<_Destination> _general(RouteLocation here) => [
  (
    label: 'Home',
    icon: Icons.home_outlined,
    path: RoutePath.projects,
    selected:
        here.projectId == null &&
        !here.isSearch &&
        !here.isSettings &&
        !here.isProposals,
  ),
  (
    label: 'Search',
    icon: Icons.search,
    path: RoutePath.search,
    selected: here.isSearch,
  ),
  (
    label: 'Suggestions',
    icon: Icons.auto_awesome_outlined,
    path: RoutePath.proposals,
    selected: here.isProposals,
  ),
];

_Destination _settings(RouteLocation here) => (
  // The settings of a project are with that project.
  label: 'App settings',
  icon: Icons.settings_outlined,
  path: RoutePath.settings,
  selected: here.isSettings,
);

/// How many suggestions wait for the user.
int _waiting(BuildContext context) =>
    context.select((ProposalBloc b) => b.state.pending.length);

/// The project the navigation is about: the open one, or the last opened.
Project? _navProject(BuildContext context, RouteLocation here) =>
    context.select(
      (ProjectBloc b) => b.state.byId(here.projectId ?? b.state.selectedId),
    );

/// Side navigation: all projects with labels when [wide], otherwise an icon
/// rail for the current project.
class ShellSidebar extends StatelessWidget {
  const ShellSidebar({
    super.key,
    required this.location,
    required this.wide,
    required this.width,
  });
  final RouteLocation location;
  final bool wide;
  final double width;

  static const double railWidth = 64;
  static const double normalWidth = 232;

  /// More projects than this are not all listed.
  static const int _few = 8;

  /// Every project, or the recent ones when there are many; the views of the
  /// [current] one are listed below it.
  List<Widget> _projects(BuildContext context, Project? current) {
    final List<Project> active = context.select(
      (ProjectBloc b) => b.state.active,
    );
    final List<int> recent = context.select(
      (ProjectBloc b) => b.state.recentIds,
    );
    final bool many = active.length > _few;
    final List<Project> listed = many
        ? [for (final id in recent) ...active.where((p) => p.id == id)]
        : active;
    final List<Project> shown = [
      if (many && current != null && !listed.contains(current)) current,
      ...listed,
      if (!many && current != null && current.archived) current,
    ];
    if (shown.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 20, 0, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                many ? 'Recent projects' : 'Projects',
                style: context.text.labelSmall,
              ),
            ),
            IconButton(
              tooltip: 'Add a project',
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add),
              onPressed: () => showProjectDialog(context),
            ),
          ],
        ),
      ),
      for (final p in shown) ...[
        _SidebarItem(
          destination: (
            label: p.name,
            icon: Icons.folder_outlined,
            path: RoutePath.view(p.id, ProjectView.board),
            selected: false,
          ),
          leading: ProjectBadge(p, size: 22),
          wide: true,
        ),
        if (p.id == current?.id)
          for (final d in _views(location, p.id))
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: _SidebarItem(destination: d, wide: true),
            ),
      ],
      if (many)
        _SidebarItem(
          destination: (
            label: 'All projects (${active.length})',
            icon: Icons.grid_view_outlined,
            path: RoutePath.projects,
            selected: false,
          ),
          wide: true,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final Project? project = _navProject(context, location);
    final int waiting = _waiting(context);
    Widget item(_Destination d) => _SidebarItem(destination: d, wide: wide);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: context.colors.sunken,
        border: Border(right: BorderSide(color: context.colors.border)),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              children: [
                for (final d in _general(location))
                  _SidebarItem(
                    destination: d,
                    wide: wide,
                    count: d.path == RoutePath.proposals ? waiting : 0,
                    hint: d.path == RoutePath.search && hasKeyboard
                        ? const [ShortcutKey.command, ShortcutKey('K')]
                        : null,
                  ),
                if (wide)
                  ..._projects(context, project)
                else if (project != null) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  for (final d in _views(location, project.id)) item(d),
                ],
              ],
            ),
          ),
          // Rarely needed, so out of the way but always in the same place.
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Column(
              children: [
                if (hasKeyboard)
                  _SidebarItem(
                    destination: const (
                      label: 'Keyboard shortcuts',
                      icon: Icons.keyboard_outlined,
                      path: '',
                      selected: false,
                    ),
                    wide: wide,
                    onTap: () => showShortcutsDialog(context),
                  ),
                item(_settings(location)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.wide,
    this.leading,
    this.hint,
    this.count = 0,
    this.onTap,
  });

  /// Things waiting there; not shown when 0.
  final int count;

  /// Shortcut shown at the end.
  final List<ShortcutKey>? hint;

  /// Replaces going to the destination.
  final VoidCallback? onTap;

  /// Replaces the destination's icon.
  final Widget? leading;
  final _Destination destination;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final _Destination d = destination;
    final Color color = d.selected ? c.accent : c.text;
    final Widget icon = leading ?? Icon(d.icon, size: 20, color: color);
    final content = Material(
      color: d.selected ? c.accentSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap ?? () => context.goGuarded(d.path),
        child: Container(
          constraints: BoxConstraints(minHeight: wide ? 38 : 48),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: wide
              ? Row(
                  children: [
                    icon,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        d.label,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelLarge?.copyWith(color: color),
                      ),
                    ),
                    if (hint case final hint?) ShortcutKeys(hint, boxed: false),
                    if (count > 0) Badge(label: Text('$count')),
                  ],
                )
              : Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: icon,
                ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        selected: d.selected,
        button: true,
        label: wide ? null : d.label,
        child: wide
            ? content
            : Tooltip(
                message: hint == null ? d.label : null,
                richMessage: hint == null
                    ? null
                    : TextSpan(
                        text: '${d.label}   ',
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: ShortcutKeys(
                              hint!,
                              boxed: false,
                              color: context.colors.background,
                            ),
                          ),
                        ],
                      ),
                // The item already says what it is.
                excludeFromSemantics: hint != null,
                child: content,
              ),
      ),
    );
  }
}

/// Phone navigation: project views plus a More menu, or the general pages
/// before a project was opened.
class ShellBottomBar extends StatelessWidget {
  const ShellBottomBar({super.key, required this.location});
  final RouteLocation location;

  @override
  Widget build(BuildContext context) {
    final Project? project = _navProject(context, location);
    final List<_Destination> views = project == null
        ? const []
        : _views(location, project.id);
    // Five places fit; the project's settings are used least.
    bool rare(_Destination d) => d.label == ProjectView.settings.label;
    final List<_Destination> general = [
      ...views.where(rare),
      ..._general(location),
      _settings(location),
    ];
    final List<_Destination> items = project == null
        ? general
        : views.where((d) => !rare(d)).toList();
    final int selected = items.indexWhere((d) => d.selected);
    final int waiting = _waiting(context);
    Widget withCount(Widget icon) => Badge(
      isLabelVisible: waiting > 0,
      label: Text('$waiting'),
      child: icon,
    );
    return NavigationBar(
      selectedIndex: selected < 0 ? items.length : selected,
      onDestinationSelected: (i) {
        if (i < items.length) {
          unawaited(context.goGuarded(items[i].path));
        } else {
          _showMore(context, general, waiting);
        }
      },
      destinations: [
        for (final d in items)
          NavigationDestination(
            icon: d.path == RoutePath.proposals
                ? withCount(Icon(d.icon))
                : Icon(d.icon),
            label: d.label,
          ),
        if (project != null)
          NavigationDestination(
            icon: withCount(const Icon(Icons.more_horiz)),
            label: 'More',
          ),
      ],
    );
  }

  void _showMore(BuildContext context, List<_Destination> items, int waiting) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final d in items)
              ListTile(
                leading: Icon(d.icon),
                title: Text(d.label),
                trailing: d.path == RoutePath.proposals && waiting > 0
                    ? Badge(label: Text('$waiting'))
                    : null,
                selected: d.selected,
                onTap: () {
                  Navigator.pop(sheet);
                  unawaited(context.goGuarded(d.path));
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Project name that opens a menu of the other projects.
class ProjectSwitcher extends StatelessWidget {
  const ProjectSwitcher({
    super.key,
    required this.project,
    required this.location,
  });
  final RouteLocation location;
  final Project project;

  @override
  Widget build(BuildContext context) {
    final List<Project> projects = context.select(
      (ProjectBloc b) => b.state.active,
    );
    return MenuField<String>(
      tooltip: 'Switch project',
      onSelected: context.goGuarded,
      items: () => [
        for (final p in projects)
          PopupMenuItem(
            // Stays on the same page, so projects are easy to compare.
            value: location.inProject(p.id),
            child: Row(
              children: [
                ProjectBadge(p),
                const SizedBox(width: 10),
                Expanded(child: Text(p.name, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: RoutePath.projects,
          child: Text('All projects'),
        ),
      ],
      builder: (context, open) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 4),
            ProjectBadge(project),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                project.name,
                style: context.text.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TurningArrow(open: open, size: 20),
          ],
        ),
      ),
    );
  }
}

class ProjectBadge extends StatelessWidget {
  const ProjectBadge(this.project, {super.key, this.size = 28});
  final Project project;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColorBadge(
      color: project.color,
      text: project.key.substring(0, 2),
      size: size,
    ),
  );
}
