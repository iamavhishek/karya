import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';

part 'sprint.freezed.dart';
part 'sprint.g.dart';

/// A time-boxed batch of tasks in a project.
@freezed
abstract class Sprint with _$Sprint {
  const factory Sprint({
    required int id,
    required int projectId,
    required String name,
    @Default('') String goal,
    @Default(SprintState.planned) SprintState state,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? completedAt,
    required DateTime createdAt,
  }) = _Sprint;

  factory Sprint.fromJson(Map<String, dynamic> json) => _$SprintFromJson(json);
}
