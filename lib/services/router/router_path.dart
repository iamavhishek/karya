/// The views of a project.
enum ProjectView {
  summary('Summary'),
  board('Board'),
  backlog('Backlog'),
  list('List'),
  settings('Project settings');

  const ProjectView(this.label);
  final String label;
}

/// Pages of the settings of one project.
enum ProjectSection {
  details('Details'),
  people('People'),
  labels('Labels'),
  columns('Board columns');

  const ProjectSection(this.label);
  final String label;
}

/// Pages of the settings of the app, the same in every project.
enum AppSection {
  profile('Your profile'),
  people('People'),
  appearance('Appearance'),
  agents('AI agents'),
  backup('Backup');

  const AppSection(this.label);
  final String label;
}

/// Route paths. An open task is the query parameter `task` on a project
/// view, so the view behind it stays in place at every window size.
abstract final class RoutePath {
  static const String start = '/';
  static const String welcome = '/welcome';
  static const String projects = '/projects';
  static const String search = '/search';
  static const String settings = '/settings';
  static const String proposals = '/proposals';

  static String view(int projectId, ProjectView view, {int? taskId}) => Uri(
    path: '/projects/$projectId/${view.name}',
    queryParameters: taskId == null ? null : {'task': '$taskId'},
  ).toString();

  static String task(int projectId, int taskId) =>
      view(projectId, ProjectView.board, taskId: taskId);

  static String projectSettings(int projectId, ProjectSection section) =>
      '/projects/$projectId/settings/${section.name}';

  static String appSettings(AppSection section) => '$settings/${section.name}';
}

/// Where the app is, read from the current URL.
class RouteLocation {
  RouteLocation(this.uri);
  final Uri uri;

  String? _segment(int i) =>
      uri.pathSegments.length > i ? uri.pathSegments[i] : null;

  int? get projectId => isProjects ? int.tryParse(_segment(1) ?? '') : null;

  ProjectView? get view => ProjectView.values.asNameMap()[_segment(2)];

  /// Whether the page is about the tasks of a project, not its settings.
  bool get isWork =>
      projectId != null && view != null && view != ProjectView.settings;

  int? get taskId => projectId == null
      ? null
      : int.tryParse(uri.queryParameters['task'] ?? '');

  /// The same page of another project.
  String inProject(int id) => [
    '/projects/$id',
    if (projectId == null)
      ProjectView.board.name
    else
      ...uri.pathSegments.skip(2),
  ].join('/');

  bool get isProjects => _segment(0) == 'projects';
  bool get isSearch => uri.path == RoutePath.search;
  bool get isProposals => uri.path == RoutePath.proposals;
  bool get isSettings => _segment(0) == 'settings';
}
