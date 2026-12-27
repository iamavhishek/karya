import 'package:freezed_annotation/freezed_annotation.dart';

part 'checklist_item.freezed.dart';
part 'checklist_item.g.dart';

/// One thing that must be true before its task is done.
@freezed
abstract class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required int id,
    required int taskId,
    required String title,
    @Default(false) bool done,

    /// What shows that it is true: a result, a note or a link.
    @Default('') String evidence,

    /// Agent that supplied the evidence; null when a person did.
    String? evidenceBy,
  }) = _ChecklistItem;

  factory ChecklistItem.fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemFromJson(json);
}
