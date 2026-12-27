part of 'project_bloc.dart';

final class ProjectState extends Equatable implements HasMutationResult {
  const ProjectState({
    this.loaded = false,
    this.failed = false,
    this.projects = const [],
    this.recentIds = const [],
    this.selectedId,
    this.columns = const [],
    this.labels = const [],
    this.result,
  });

  final bool loaded;

  /// Whether the last load failed; older data is kept.
  final bool failed;

  /// All projects by name, archived ones included.
  final List<Project> projects;

  /// Active projects worked on last. Stays as it is while the user goes from
  /// one project to another, so the navigation does not jump.
  final List<int> recentIds;
  final int? selectedId;

  /// Columns and labels of the selected project.
  final List<BoardColumn> columns;
  final List<Label> labels;
  @override
  final MutationResult? result;

  Project? get selected => byId(selectedId);

  Project? byId(int? id) => projects.where((p) => p.id == id).firstOrNull;

  List<Project> get active => projects.where((p) => !p.archived).toList();

  List<Project> get archived => projects.where((p) => p.archived).toList();

  ProjectState copyWith({
    bool? loaded,
    bool? failed,
    List<Project>? projects,
    List<int>? recentIds,
    int? selectedId,
    List<BoardColumn>? columns,
    List<Label>? labels,
    MutationResult? result,
  }) => ProjectState(
    loaded: loaded ?? this.loaded,
    failed: failed ?? this.failed,
    projects: projects ?? this.projects,
    recentIds: recentIds ?? this.recentIds,
    selectedId: selectedId ?? this.selectedId,
    columns: columns ?? this.columns,
    labels: labels ?? this.labels,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [
    loaded,
    failed,
    projects,
    recentIds,
    selectedId,
    columns,
    labels,
    result,
  ];
}
