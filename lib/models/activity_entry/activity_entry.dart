import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';

part 'activity_entry.freezed.dart';
part 'activity_entry.g.dart';

/// One changed field in a task's history. Values are display strings.
@freezed
abstract class ActivityEntry with _$ActivityEntry {
  const factory ActivityEntry({
    required int id,
    required int taskId,
    required ActivityField field,
    String? oldValue,
    String? newValue,

    /// Agent that made the change; null for a person.
    String? actor,

    /// Person who made it, when known.
    Member? member,
    required DateTime createdAt,
  }) = _ActivityEntry;

  factory ActivityEntry.fromJson(Map<String, dynamic> json) =>
      _$ActivityEntryFromJson(json);
}
