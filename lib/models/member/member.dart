import 'package:freezed_annotation/freezed_annotation.dart';

part 'member.freezed.dart';
part 'member.g.dart';

/// A person who works in one or more projects.
@freezed
abstract class Member with _$Member {
  const factory Member({
    required int id,
    required String name,
    required int color,
    @Default('') String email,
    @Default('') String jobTitle,

    /// False once they left: they stay on old tasks but get no new ones.
    @Default(true) bool active,
  }) = _Member;

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
}
