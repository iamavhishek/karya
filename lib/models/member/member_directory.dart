import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';

part 'member_directory.freezed.dart';

/// One person's access to one project.
typedef ProjectAccess = ({int projectId, int memberId, MemberRole role});

/// Everyone, what they can reach, and who uses the app.
@freezed
abstract class MemberDirectory with _$MemberDirectory {
  const factory MemberDirectory({
    /// By name, people who left included.
    @Default(<Member>[]) List<Member> members,
    @Default(<ProjectAccess>[]) List<ProjectAccess> access,

    /// The person who uses the app; null until they said who they are.
    int? meId,

    /// Unfinished tasks per project and person.
    @Default(<(int, int), int>{}) Map<(int, int), int> openTasks,
  }) = _MemberDirectory;

  const MemberDirectory._();

  Member? byId(int? id) => members.where((m) => m.id == id).firstOrNull;

  Member? get me => byId(meId);

  /// Everyone with access to the project, by name.
  List<(Member, MemberRole)> inProject(int? projectId) {
    final Map<int, MemberRole> roles = {
      for (final a in access)
        if (a.projectId == projectId) a.memberId: a.role,
    };
    return [
      for (final m in members)
        if (roles[m.id] case final role?) (m, role),
    ];
  }

  /// Who can get tasks in the project; the person using the app first.
  List<Member> assignable(int? projectId) {
    final List<Member> found = [
      for (final (m, role) in inProject(projectId))
        if (m.active && role != MemberRole.viewer) m,
    ];
    return [
      ...found.where((m) => m.id == meId),
      ...found.where((m) => m.id != meId),
    ];
  }

  int openTasksOf(int memberId, {int? projectId}) => openTasks.entries
      .where(
        (e) =>
            e.key.$2 == memberId &&
            (projectId == null || e.key.$1 == projectId),
      )
      .fold(0, (sum, e) => sum + e.value);
}
