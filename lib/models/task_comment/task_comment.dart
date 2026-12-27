import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/member/member.dart';

part 'task_comment.freezed.dart';
part 'task_comment.g.dart';

/// A comment on a task. [body] is Quill Delta JSON, [bodyText] its plain
/// text.
@freezed
abstract class TaskComment with _$TaskComment {
  const factory TaskComment({
    required int id,
    required int taskId,
    required String body,
    required String bodyText,
    Member? author,

    /// Agent that wrote it; null for a person.
    String? agent,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _TaskComment;

  factory TaskComment.fromJson(Map<String, dynamic> json) =>
      _$TaskCommentFromJson(json);
}
