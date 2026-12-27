part of 'task_detail_bloc.dart';

sealed class TaskDetailEvent extends Equatable {
  const TaskDetailEvent([this.requestId = 0]);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

/// Loads the task, at the start and after a change made elsewhere.
final class TaskDetailRefreshed extends TaskDetailEvent {
  const TaskDetailRefreshed();
}

/// Adds a comment, or edits [id] when given. [body] is Quill Delta JSON.
final class TaskCommentSaved extends TaskDetailEvent {
  const TaskCommentSaved(
    super.requestId, {
    this.id,
    required this.body,
    required this.bodyText,
  });
  final int? id;
  final String body;
  final String bodyText;

  @override
  List<Object?> get props => [requestId, id, body, bodyText];
}

final class TaskCommentDeleted extends TaskDetailEvent {
  const TaskCommentDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

/// Links this task to [otherId]; [inverse] makes this task the target
/// ("is blocked by").
final class TaskLinkAdded extends TaskDetailEvent {
  const TaskLinkAdded(
    super.requestId,
    this.otherId,
    this.type, {
    this.inverse = false,
  });
  final int otherId;
  final LinkType type;
  final bool inverse;

  @override
  List<Object?> get props => [requestId, otherId, type, inverse];
}

final class TaskLinkDeleted extends TaskDetailEvent {
  const TaskLinkDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

final class TaskChecklistItemAdded extends TaskDetailEvent {
  const TaskChecklistItemAdded(super.requestId, this.title);
  final String title;

  @override
  List<Object?> get props => [requestId, title];
}

/// Changes the given fields of a checklist item.
final class TaskChecklistItemEdited extends TaskDetailEvent {
  const TaskChecklistItemEdited(
    super.requestId,
    this.id, {
    this.title,
    this.done,
    this.evidence,
  });
  final int id;
  final String? title;
  final bool? done;
  final String? evidence;

  @override
  List<Object?> get props => [requestId, id, title, done, evidence];
}

final class TaskChecklistItemRemoved extends TaskDetailEvent {
  const TaskChecklistItemRemoved(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}
