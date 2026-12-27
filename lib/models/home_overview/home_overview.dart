import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/task/task.dart';

part 'home_overview.freezed.dart';

/// What the home page shows, over all active projects.
@freezed
abstract class HomeOverview with _$HomeOverview {
  const factory HomeOverview({
    /// Open tasks that are overdue or due within a week, soonest first.
    @Default(<Task>[]) List<Task> due,

    /// Open tasks changed last, newest first.
    @Default(<Task>[]) List<Task> recent,

    /// Task counts by project id; projects without tasks are missing.
    @Default(<int, ProjectProgress>{}) Map<int, ProjectProgress> progress,
  }) = _HomeOverview;
}

@freezed
abstract class ProjectProgress with _$ProjectProgress {
  const factory ProjectProgress({
    @Default(0) int total,
    @Default(0) int done,

    /// When one of its tasks was changed last.
    DateTime? lastChange,
  }) = _ProjectProgress;
}
