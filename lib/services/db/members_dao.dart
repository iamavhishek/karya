import 'package:drift/drift.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/tables.dart';

part 'members_dao.g.dart';

/// People, their access to projects, and which of them uses the app.
@DriftAccessor(
  tables: [
    Members,
    ProjectMembers,
    Projects,
    Tasks,
    ActivityEntries,
    AppSettings,
  ],
)
class MembersDao extends DatabaseAccessor<AppDatabase> with _$MembersDaoMixin {
  MembersDao(super.attachedDatabase);

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Everyone by name, people who left included.
  Future<List<Member>> getAll() =>
      (select(members)..orderBy([
            (m) => OrderingTerm.asc(m.name),
            (m) => OrderingTerm.asc(m.id),
          ]))
          .map(memberFromRow)
          .get();

  Future<MemberDirectory> getDirectory() async {
    final Expression<int> count = tasks.id.count();
    final List<TypedResult> open =
        await (selectOnly(tasks).join([
                innerJoin(
                  projects,
                  projects.id.equalsExp(tasks.projectId),
                  useColumns: false,
                ),
              ])
              ..addColumns([tasks.projectId, tasks.assigneeId, count])
              ..where(
                tasks.assigneeId.isNotNull() &
                    tasks.resolvedAt.isNull() &
                    projects.archived.equals(false),
              )
              ..groupBy([tasks.projectId, tasks.assigneeId]))
            .get();
    return MemberDirectory(
      members: await getAll(),
      access: [
        for (final r in await select(projectMembers).get())
          (projectId: r.projectId, memberId: r.memberId, role: r.role),
      ],
      meId: attachedDatabase.meId,
      openTasks: {
        for (final r in open)
          (r.read(tasks.projectId)!, r.read(tasks.assigneeId)!):
              r.read(count) ?? 0,
      },
    );
  }

  /// Adds a person with access to [projectIds] and returns their id. With
  /// [me] they are the one who uses the app.
  Future<int> add({
    required String name,
    int color = 0,
    String email = '',
    String jobTitle = '',
    Set<int> projectIds = const {},
    bool me = false,
  }) async {
    final int id = await transaction(() async {
      final int id = await into(members).insert(
        MembersCompanion.insert(
          name: await _checkName(name),
          color: color,
          email: Value(await _checkEmail(email)),
          jobTitle: Value(_checkJobTitle(jobTitle)),
        ),
      );
      for (final p in projectIds) {
        await setAccess(p, id, MemberRole.member);
      }
      return id;
    });
    if (me) await setMe(id);
    return id;
  }

  /// Fields left null keep their value.
  Future<void> edit(
    int id, {
    String? name,
    int? color,
    String? email,
    String? jobTitle,
  }) => transaction(() async {
    await _get(id);
    await (update(members)..where((m) => m.id.equals(id))).write(
      MembersCompanion(
        name: Value.absentIfNull(
          name == null ? null : await _checkName(name, exceptId: id),
        ),
        color: Value.absentIfNull(color),
        email: Value.absentIfNull(
          email == null ? null : await _checkEmail(email, exceptId: id),
        ),
        jobTitle: Value.absentIfNull(
          jobTitle == null ? null : _checkJobTitle(jobTitle),
        ),
      ),
    );
  });

  /// Says who uses the app. They manage every project nobody manages yet.
  Future<void> setMe(int id) async {
    await transaction(() async {
      if (!(await _get(id)).active) {
        throw const InvalidInputException('Reactivate this person first');
      }
      await update(appSettings)
          .write(AppSettingsCompanion(currentMemberId: Value(id)));
      await customUpdate(
        'INSERT INTO project_members (project_id, member_id, role) '
        "SELECT p.id, ?1, 'admin' FROM projects p WHERE NOT EXISTS ("
        'SELECT 1 FROM project_members a WHERE a.project_id = p.id '
        "AND a.role = 'admin') "
        "ON CONFLICT (project_id, member_id) DO UPDATE SET role = 'admin'",
        variables: [Variable(id)],
        updates: {projectMembers},
      );
    });
    attachedDatabase.meId = id;
  }

  /// People who left keep their old tasks but get no new ones.
  Future<void> setActive(int id, {required bool active}) =>
      transaction(() async {
        await _get(id);
        if (!active) await _checkCanLeave(id);
        await (update(members)..where((m) => m.id.equals(id))).write(
          MembersCompanion(active: Value(active)),
        );
      });

  /// Deletes a person. Their tasks become unassigned, and comments and
  /// history no longer have their name.
  Future<void> remove(int id) => transaction(() async {
    final MemberRow member = await _get(id);
    await _checkCanLeave(id);
    await _reassign(member, null, (t) => const Constant(true));
    await (delete(members)..where((m) => m.id.equals(id))).go();
  });

  /// Gives access to a project, or changes it.
  Future<void> setAccess(int projectId, int memberId, MemberRole role) =>
      transaction(() async {
        await _get(memberId);
        if (role != MemberRole.admin) {
          await _requireOtherAdmin(memberId, projectId: projectId);
        }
        await into(projectMembers).insertOnConflictUpdate(
          ProjectMembersCompanion.insert(
            projectId: projectId,
            memberId: memberId,
            role: Value(role),
          ),
        );
      });

  /// Takes access away. Their unfinished tasks there go to [assignTo], or
  /// become unassigned.
  Future<void> removeAccess(int projectId, int memberId, {int? assignTo}) =>
      transaction(() async {
        final MemberRow member = await _get(memberId);
        await _requireOtherAdmin(memberId, projectId: projectId);
        if (assignTo != null &&
            !await attachedDatabase.tasksDao.canBeAssigned(
              projectId,
              assignTo,
            )) {
          throw const InvalidInputException('Choose someone else');
        }
        await _reassign(
          member,
          assignTo == null ? null : await _get(assignTo),
          (t) => t.projectId.equals(projectId) & t.resolvedAt.isNull(),
        );
        await (delete(projectMembers)..where(
              (a) =>
                  a.projectId.equals(projectId) & a.memberId.equals(memberId),
            ))
            .go();
      });

  // --------------------------------------------------------------- helpers

  Future<void> _reassign(
    MemberRow from,
    MemberRow? to,
    Expression<bool> Function($TasksTable t) where,
  ) async {
    final DateTime at = nowTimestamp();
    final List<TaskRow> assigned = await (select(
      tasks,
    )..where((t) => t.assigneeId.equals(from.id) & where(t))).get();
    await (update(tasks)..where((t) => t.assigneeId.equals(from.id) & where(t)))
        .write(TasksCompanion(assigneeId: Value(to?.id), updatedAt: Value(at)));
    for (final task in assigned) {
      await logActivity(
        attachedDatabase,
        taskId: task.id,
        field: ActivityField.assignee,
        oldValue: from.name,
        newValue: to?.name ?? 'Unassigned',
        createdAt: at,
      );
    }
  }

  Future<void> _checkCanLeave(int id) async {
    if (id == attachedDatabase.meId) {
      throw const InvalidInputException(
        'This is you. Choose another person as you first',
      );
    }
    await _requireOtherAdmin(id);
  }

  /// Every project that has an admin keeps one.
  Future<void> _requireOtherAdmin(int memberId, {int? projectId}) async {
    final QueryRow? project = await customSelect(
      'SELECT p.name FROM project_members a '
      'JOIN projects p ON p.id = a.project_id '
      "WHERE a.member_id = ?1 AND a.role = 'admin' "
      'AND (?2 IS NULL OR p.id = ?2) AND NOT EXISTS ('
      'SELECT 1 FROM project_members o JOIN members m ON m.id = o.member_id '
      "WHERE o.project_id = p.id AND o.role = 'admin' AND m.active = 1 "
      'AND o.member_id <> ?1) LIMIT 1',
      variables: [Variable(memberId), Variable(projectId)],
    ).getSingleOrNull();
    if (project != null) {
      throw InvalidInputException(
        '${project.read<String>('name')} would have no admin. Make someone '
        'else its admin first',
      );
    }
  }

  Future<MemberRow> _get(int id) async =>
      await (select(
        members,
      )..where((m) => m.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Person', id));

  Future<String> _checkName(String name, {int? exceptId}) async {
    final String clean = requireText(name, label: 'Name', maxLength: 40);
    await _unique((m) => m.name.equals(clean), clean, exceptId);
    return clean;
  }

  Future<String> _checkEmail(String email, {int? exceptId}) async {
    final String clean = email.trim();
    if (clean.isEmpty) return clean;
    if (clean.length > 254 || !_email.hasMatch(clean)) {
      throw const InvalidInputException('This is not an email address');
    }
    await _unique(
      (m) => m.email.collate(Collate.noCase).equals(clean),
      clean,
      exceptId,
    );
    return clean;
  }

  static String _checkJobTitle(String text) {
    if (text.trim().length > 60) {
      throw const InvalidInputException('Job title is too long');
    }
    return text.trim();
  }

  Future<void> _unique(
    Expression<bool> Function($MembersTable m) same,
    String value,
    int? exceptId,
  ) async {
    final List<MemberRow> found = await (select(members)..where(same)).get();
    if (found.any((m) => m.id != exceptId)) throw DuplicateNameException(value);
  }
}
