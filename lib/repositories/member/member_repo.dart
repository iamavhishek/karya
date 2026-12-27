import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';

/// People, their access to projects, and which of them uses the app.
///
/// Writes throw `DbException` subtypes from `db_exceptions.dart`.
abstract interface class MemberRepo {
  /// Everyone by name, people who left included.
  Future<List<Member>> getAll();

  /// Everyone, with their access and open work.
  Future<MemberDirectory> getDirectory();

  /// Adds a person with access to [projectIds]. With [me] they are the one
  /// who uses the app.
  Future<int> create({
    required String name,
    int color,
    String email,
    String jobTitle,
    Set<int> projectIds,
    bool me,
  });

  /// Fields left null keep their value.
  Future<void> edit(
    int id, {
    String? name,
    int? color,
    String? email,
    String? jobTitle,
  });

  /// Says who uses the app.
  Future<void> setMe(int id);

  /// People who left keep their old tasks but get no new ones.
  Future<void> setActive(int id, {required bool active});

  /// Their tasks become unassigned.
  Future<void> remove(int id);

  /// Gives access to a project, or changes it.
  Future<void> setAccess(int projectId, int memberId, MemberRole role);

  /// Takes access away. Their unfinished tasks there go to [assignTo], or
  /// become unassigned.
  Future<void> removeAccess(int projectId, int memberId, {int? assignTo});
}
