import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/repositories/member/member_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/members_dao.dart';

/// [MemberRepo] backed by the local drift database.
class MemberRepoImpl implements MemberRepo {
  MemberRepoImpl(AppDatabase db) : _dao = db.membersDao;

  final MembersDao _dao;

  @override
  Future<List<Member>> getAll() => _dao.getAll();

  @override
  Future<MemberDirectory> getDirectory() => _dao.getDirectory();

  @override
  Future<int> create({
    required String name,
    int color = 0,
    String email = '',
    String jobTitle = '',
    Set<int> projectIds = const {},
    bool me = false,
  }) => _dao.add(
    name: name,
    color: color,
    email: email,
    jobTitle: jobTitle,
    projectIds: projectIds,
    me: me,
  );

  @override
  Future<void> edit(
    int id, {
    String? name,
    int? color,
    String? email,
    String? jobTitle,
  }) =>
      _dao.edit(id, name: name, color: color, email: email, jobTitle: jobTitle);

  @override
  Future<void> setMe(int id) => _dao.setMe(id);

  @override
  Future<void> setActive(int id, {required bool active}) =>
      _dao.setActive(id, active: active);

  @override
  Future<void> remove(int id) => _dao.remove(id);

  @override
  Future<void> setAccess(int projectId, int memberId, MemberRole role) =>
      _dao.setAccess(projectId, memberId, role);

  @override
  Future<void> removeAccess(int projectId, int memberId, {int? assignTo}) =>
      _dao.removeAccess(projectId, memberId, assignTo: assignTo);
}
