part of 'sprint_bloc.dart';

final class SprintBlocState extends Equatable implements HasMutationResult {
  const SprintBlocState({this.projectId, this.sprints = const [], this.result});

  final int? projectId;

  /// Sprints of the open project, oldest first.
  final List<Sprint> sprints;
  @override
  final MutationResult? result;

  Sprint? get active =>
      sprints.where((s) => s.state == SprintState.active).firstOrNull;

  List<Sprint> get planned =>
      sprints.where((s) => s.state == SprintState.planned).toList();

  /// Sprints that can still receive tasks.
  List<Sprint> get open => [?active, ...planned];

  Sprint? byId(int? id) => sprints.where((s) => s.id == id).firstOrNull;

  @override
  List<Object?> get props => [projectId, sprints, result];
}
