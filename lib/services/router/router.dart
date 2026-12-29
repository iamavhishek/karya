import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/screens/backlog/backlog_screen.dart';
import 'package:task_manager/screens/board/board_screen.dart';
import 'package:task_manager/screens/home/home_screen.dart';
import 'package:task_manager/screens/list/list_screen.dart';
import 'package:task_manager/screens/onboarding/onboarding_screen.dart';
import 'package:task_manager/screens/project_settings/project_settings_screen.dart';
import 'package:task_manager/screens/proposals/proposals_screen.dart';
import 'package:task_manager/screens/search/search_screen.dart';
import 'package:task_manager/screens/settings/settings_screen.dart';
import 'package:task_manager/screens/shell/shell_screen.dart';
import 'package:task_manager/screens/summary/summary_screen.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/edit_guard.dart';
import 'package:task_manager/widgets/empty_state.dart';

/// Builds the app router. Create once, not in `build`. Leads to the first
/// steps until [settings] say that they are done.
GoRouter createRouter(SettingsBloc settings) {
  GoRoute page(String path, Widget child) => GoRoute(
    path: path,
    pageBuilder: (_, state) =>
        NoTransitionPage<void>(key: state.pageKey, child: child),
  );

  /// One page for each value of [sections]; the first one is the default.
  List<GoRoute> pages<T extends Enum>(
    String path,
    List<T> sections,
    Widget Function(T section) build,
  ) => [
    GoRoute(
      path: path,
      redirect: (_, s) => '${s.uri.path}/${sections.first.name}',
    ),
    for (final s in sections) page('$path/${s.name}', build(s)),
  ];
  return GoRouter(
    initialLocation: RoutePath.start,
    redirect: (_, state) {
      final bool isNew = settings.state.isNew;
      if (isNew == (state.uri.path == RoutePath.welcome)) return null;
      return isNew ? RoutePath.welcome : RoutePath.start;
    },
    errorBuilder: (context, state) => Scaffold(
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        action: FilledButton(
          onPressed: () => context.go(RoutePath.projects),
          child: const Text('Go home'),
        ),
      ),
    ),
    routes: [
      page(RoutePath.welcome, const OnboardingScreen()),
      GoRoute(
        path: '/projects/:projectId/tasks/:taskId',
        redirect: (_, state) =>
            '/projects/${state.pathParameters['projectId']}/board'
            '?task=${state.pathParameters['taskId']}',
      ),
      ShellRoute(
        pageBuilder: (_, state, child) => NoTransitionPage<void>(
          key: state.pageKey,
          child: ShellScreen(location: RouteLocation(state.uri), child: child),
        ),
        routes: [
          GoRoute(
            path: RoutePath.start,
            redirect: (_, _) => RoutePath.projects,
          ),
          page(RoutePath.projects, const HomeScreen()),
          page('/projects/:projectId/summary', const SummaryScreen()),
          page('/projects/:projectId/board', const BoardScreen()),
          page('/projects/:projectId/backlog', const BacklogScreen()),
          page('/projects/:projectId/list', const ListScreen()),
          page(RoutePath.search, const SearchScreen()),
          page(RoutePath.proposals, const ProposalsScreen()),
          ...pages(
            '/projects/:projectId/settings',
            ProjectSection.values,
            (s) => ProjectSettingsScreen(section: s),
          ),
          ...pages(
            RoutePath.settings,
            AppSection.values
                .where((s) => s != AppSection.agents || AgentServer.supported)
                .toList(),
            (s) => SettingsScreen(section: s),
          ),
        ],
      ),
    ],
  );
}

extension GuardedNavigation on BuildContext {
  /// Navigates unless the user wants to keep editing unsaved text.
  Future<void> goGuarded(String path) async {
    final GoRouter router = GoRouter.of(this);
    // Fields save when they lose focus; let that happen before leaving.
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.microtask(() {});
    if (!mounted) return;
    if (await read<EditGuard>().canLeave()) router.go(path);
  }

  /// Opens a task over the current view of its project.
  Future<void> openTask(int projectId, int taskId) {
    final here = RouteLocation(GoRouter.of(this).state.uri);
    final ProjectView? view = here.projectId == projectId ? here.view : null;
    return goGuarded(
      RoutePath.view(projectId, view ?? ProjectView.board, taskId: taskId),
    );
  }

  Future<void> closeTask() {
    final here = RouteLocation(GoRouter.of(this).state.uri);
    return goGuarded(
      RoutePath.view(here.projectId!, here.view ?? ProjectView.board),
    );
  }
}
