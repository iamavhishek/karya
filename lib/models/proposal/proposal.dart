import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';

part 'proposal.freezed.dart';

/// Changes an agent suggests for one project. Nothing in it has happened
/// until it is accepted.
@freezed
abstract class Proposal with _$Proposal {
  const factory Proposal({
    required int id,
    required int projectId,
    required String projectName,

    /// Name the agent gave itself.
    required String agent,
    required String summary,
    required ProposalStatus status,
    required DateTime createdAt,
    DateTime? decidedAt,
    required List<ProposedChange> changes,
  }) = _Proposal;
}

/// One change of a [Proposal], ready to show.
@freezed
abstract class ProposedChange with _$ProposedChange {
  const factory ProposedChange({
    required int id,
    required ProposalAction action,

    /// Task it changes; null for a new task or one that was deleted.
    int? taskId,

    /// Key of that task, such as "APP-3".
    String? taskKey,

    /// Title of the new or changed task.
    required String title,
    TaskType? type,

    /// Column the task would be in, when it is new or moves.
    int? columnId,

    /// Sprint the task would be in.
    int? sprintId,
    @Default(<FieldChange>[]) List<FieldChange> fields,

    /// Another change this one needs, such as the task a subtask belongs to.
    int? dependsOn,

    /// Whether it was part of what the user accepted; null while pending.
    bool? accepted,
  }) = _ProposedChange;
}

/// "Status: To Do → Done" as display text.
@freezed
abstract class FieldChange with _$FieldChange {
  const factory FieldChange({
    required String label,

    /// Current value; null when there is nothing to replace.
    String? from,
    required String to,

    /// The value was changed after the agent looked at it.
    @Default(false) bool outdated,
  }) = _FieldChange;
}

/// A change as an agent hands it in, with ids instead of names.
@freezed
abstract class ChangeInput with _$ChangeInput {
  const factory ChangeInput({
    required ProposalAction action,
    int? taskId,

    /// Name for a new task, so other changes in the proposal can point to it.
    String? ref,
    required Map<String, dynamic> data,
  }) = _ChangeInput;
}

/// Outcome of undoing something.
typedef UndoResult = ({
  String label,

  /// Changes left alone because somebody worked on them since.
  int kept,
});
