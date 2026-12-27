import 'package:freezed_annotation/freezed_annotation.dart';

part 'project.freezed.dart';
part 'project.g.dart';

/// A project grouping tasks, its board columns, sprints and labels.
@freezed
abstract class Project with _$Project {
  const factory Project({
    required int id,
    required String name,
    required String key,
    @Default('') String description,
    @Default(0) int color,
    @Default(false) bool archived,
    @Default(1) int nextTaskNumber,
    required DateTime createdAt,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);
}
