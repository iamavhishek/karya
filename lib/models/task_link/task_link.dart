import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';

part 'task_link.freezed.dart';
part 'task_link.g.dart';

/// A typed link between two tasks.
@freezed
abstract class TaskLink with _$TaskLink {
  const factory TaskLink({
    required int id,
    required int sourceId,
    required int targetId,
    required LinkType type,
  }) = _TaskLink;

  factory TaskLink.fromJson(Map<String, dynamic> json) =>
      _$TaskLinkFromJson(json);
}
