import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/screens/shell/widgets/shell_nav.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/breakpoints.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/create_task_dialog.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Name of the page and who uses the app. The project is only named here
/// while the sidebar does not show it, and Create is only on pages with tasks.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.location,
    required this.size,
    required this.sidebarOpen,
    required this.onToggleSidebar,
  });

  final RouteLocation location;
  final WindowSize size;

  /// Whether the sidebar lists the projects.
  final bool sidebarOpen;
  final VoidCallback onToggleSidebar;

  @override
  Widget build(BuildContext context) {
    final Project? project = context.select(
      (ProjectBloc b) => b.state.byId(location.projectId),
    );
    final compact = size == WindowSize.compact;
    final String title = project != null
        ? location.view?.label ?? ''
        : location.isSearch
        ? 'Search'
        : location.isSettings
        ? 'App settings'
        : location.isProposals
        ? 'Suggestions'
        : 'Home';
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      child: Row(
        children: [
          if (size == WindowSize.expanded)
            IconButton(
              tooltip: 'Toggle sidebar',
              icon: const Icon(Icons.menu),
              onPressed: onToggleSidebar,
            ),
          Expanded(
            child: Row(
              children: [
                if (project != null && !sidebarOpen)
                  if (location.isWork)
                    Flexible(
                      child: ProjectSwitcher(
                        project: project,
                        location: location,
                      ),
                    )
                  else ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: project.name,
                      child: ProjectBadge(project),
                    ),
                  ],
                // On phones the bar at the bottom names the page.
                if (!compact || !location.isWork)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        title,
                        style: context.text.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (project != null && !project.archived && location.isWork)
            compact
                ? IconButton.filled(
                    tooltip: 'Create task',
                    icon: const Icon(Icons.add),
                    onPressed: () => showCreateTaskDialog(context),
                  )
                : Tooltip(
                    message: withShortcut('Create task', 'C'),
                    child: FilledButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Create'),
                      onPressed: () => showCreateTaskDialog(context),
                    ),
                  ),
          const SizedBox(width: 4),
          const _Me(),
        ],
      ),
    );
  }
}

/// Opens the profile of the person who uses the app.
class _Me extends StatelessWidget {
  const _Me();

  @override
  Widget build(BuildContext context) {
    final Member? me = context.select((MemberBloc b) => b.state.me);
    return IconButton(
      tooltip: me == null ? 'Set up your profile' : 'Your profile',
      icon: me == null
          ? const Icon(Icons.account_circle_outlined, size: 28)
          // The button already says whose it is.
          : ExcludeSemantics(child: MemberAvatar(me, size: 28, tip: false)),
      onPressed: () =>
          context.goGuarded(RoutePath.appSettings(AppSection.profile)),
    );
  }
}
