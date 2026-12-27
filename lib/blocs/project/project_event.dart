part of 'project_bloc.dart';

sealed class ProjectEvent extends Equatable {
  const ProjectEvent([this.requestId = 0]);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

/// Loads the projects, at the start and after a change made elsewhere.
final class ProjectRefreshed extends ProjectEvent {
  const ProjectRefreshed();
}

/// Opens a project and loads its columns and labels.
final class ProjectSelected extends ProjectEvent {
  const ProjectSelected(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}

/// Creates a project, or edits [id] when given.
final class ProjectSaved extends ProjectEvent {
  const ProjectSaved(
    super.requestId, {
    this.id,
    required this.name,
    required this.key,
    required this.description,
    required this.color,
  });
  final int? id;
  final String name;
  final String key;
  final String description;
  final int color;

  @override
  List<Object?> get props => [requestId, id, name, key, description, color];
}

final class ProjectArchived extends ProjectEvent {
  const ProjectArchived(super.requestId, this.id, {required this.archived});
  final int id;
  final bool archived;

  @override
  List<Object?> get props => [requestId, id, archived];
}

final class ProjectDeleted extends ProjectEvent {
  const ProjectDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

/// Adds a column to the open project, or edits [id] when given.
final class ProjectColumnSaved extends ProjectEvent {
  const ProjectColumnSaved(
    super.requestId, {
    this.id,
    required this.name,
    required this.category,
  });
  final int? id;
  final String name;
  final ColumnCategory category;

  @override
  List<Object?> get props => [requestId, id, name, category];
}

final class ProjectColumnsReordered extends ProjectEvent {
  const ProjectColumnsReordered(super.requestId, this.orderedIds);
  final List<int> orderedIds;

  @override
  List<Object?> get props => [requestId, orderedIds];
}

final class ProjectColumnDeleted extends ProjectEvent {
  const ProjectColumnDeleted(super.requestId, this.id, {this.moveTasksTo});
  final int id;
  final int? moveTasksTo;

  @override
  List<Object?> get props => [requestId, id, moveTasksTo];
}

/// Adds a label to the open project, or edits [id] when given.
final class ProjectLabelSaved extends ProjectEvent {
  const ProjectLabelSaved(
    super.requestId, {
    this.id,
    required this.name,
    this.color,
    this.description = '',
  });
  final int? id;
  final String name;
  final int? color;
  final String description;

  @override
  List<Object?> get props => [requestId, id, name, color, description];
}

/// Replaces the label [id] by [intoId] everywhere.
final class ProjectLabelMerged extends ProjectEvent {
  const ProjectLabelMerged(super.requestId, this.id, {required this.intoId});
  final int id;
  final int intoId;

  @override
  List<Object?> get props => [requestId, id, intoId];
}

final class ProjectLabelDeleted extends ProjectEvent {
  const ProjectLabelDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}
