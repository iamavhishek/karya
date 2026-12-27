part of 'member_bloc.dart';

sealed class MemberEvent extends Equatable {
  const MemberEvent([this.requestId = 0]);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

/// Loads everyone, at the start and after a change made elsewhere.
final class MemberRefreshed extends MemberEvent {
  const MemberRefreshed();
}

/// Adds a person, or edits [id] when given.
final class MemberSaved extends MemberEvent {
  const MemberSaved(
    super.requestId, {
    this.id,
    required this.name,
    this.color,
    this.email = '',
    this.jobTitle = '',
    this.projectIds = const {},
    this.me = false,
  });
  final int? id;
  final String name;
  final int? color;
  final String email;
  final String jobTitle;

  /// Projects a new person gets access to.
  final Set<int> projectIds;

  /// Whether a new person is the one who uses the app.
  final bool me;

  @override
  List<Object?> get props => [
    requestId,
    id,
    name,
    color,
    email,
    jobTitle,
    projectIds,
    me,
  ];
}

/// Says that the person [id] uses the app.
final class MemberMeChosen extends MemberEvent {
  const MemberMeChosen(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

/// A person left, or came back.
final class MemberActivated extends MemberEvent {
  const MemberActivated(super.requestId, this.id, {required this.active});
  final int id;
  final bool active;

  @override
  List<Object?> get props => [requestId, id, active];
}

final class MemberDeleted extends MemberEvent {
  const MemberDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

/// Gives people access to a project, or changes their [role].
final class MemberAccessGiven extends MemberEvent {
  const MemberAccessGiven(
    super.requestId, {
    required this.projectId,
    required this.memberIds,
    required this.role,
  });
  final int projectId;
  final Set<int> memberIds;
  final MemberRole role;

  @override
  List<Object?> get props => [requestId, projectId, memberIds, role];
}

/// Takes access to a project away. Unfinished tasks go to [assignTo].
final class MemberAccessRemoved extends MemberEvent {
  const MemberAccessRemoved(
    super.requestId, {
    required this.projectId,
    required this.memberId,
    this.assignTo,
  });
  final int projectId;
  final int memberId;
  final int? assignTo;

  @override
  List<Object?> get props => [requestId, projectId, memberId, assignTo];
}
