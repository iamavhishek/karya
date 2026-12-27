import 'package:freezed_annotation/freezed_annotation.dart';

part 'label.freezed.dart';
part 'label.g.dart';

/// A project label tasks can be tagged with.
@freezed
abstract class Label with _$Label {
  const factory Label({
    required int id,
    required int projectId,
    required String name,
    required int color,
    @Default('') String description,
  }) = _Label;

  factory Label.fromJson(Map<String, dynamic> json) => _$LabelFromJson(json);
}
