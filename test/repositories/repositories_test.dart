import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/repositories/backup/backup_repo_impl.dart';
import 'package:task_manager/repositories/member/member_repo_impl.dart';
import 'package:task_manager/repositories/project/project_repo_impl.dart';
import 'package:task_manager/repositories/sprint/sprint_repo_impl.dart';
import 'package:task_manager/repositories/task/task_repo_impl.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';

void main() {
  late AppDatabase db;
  late ProjectRepoImpl projects;
  late TaskRepoImpl tasks;
  late SprintRepoImpl sprints;
  late MemberRepoImpl members;
  late BackupRepoImpl backup;
  late int p;
  late int todo;
  late int done;

  setUp(() async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    projects = ProjectRepoImpl(db);
    tasks = TaskRepoImpl(db);
    sprints = SprintRepoImpl(db);
    members = MemberRepoImpl(db);
    backup = BackupRepoImpl(db);
    p = await projects.create(name: 'App', key: 'app');
    final List<BoardColumn> columns = await projects.getColumns(p);
    todo = columns.first.id;
    done = columns.last.id;
  });
  tearDown(() => db.close());

  Future<int> add(
    String title, {
    TaskType type = TaskType.task,
    int? parent,
    int? sprint,
    int? project,
  }) => tasks.create(
    project ?? p,
    TaskDraft(type: type, title: title, parentId: parent, sprintId: sprint),
  );
  Future<Task> get(int id) async => (await tasks.getById(id))!;
  Future<List<String>> titles() async =>
      (await tasks.getByProject(p)).map((t) => t.title).toList();
  final Matcher throwsInput = throwsA(isA<InvalidInputException>());

  group('projects', () {
    test('recent ones by last change, without archived ones', () async {
      final int b = await projects.create(name: 'B', key: 'BB');
      final int c = await projects.create(name: 'C', key: 'CC');
      final int old = await projects.create(name: 'Old', key: 'OLD');
      for (final (int project, int day) in [(p, 3), (b, 1), (c, 2), (old, 9)]) {
        final int id = await add('Task', project: project);
        await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
          TasksCompanion(updatedAt: Value(DateTime(2030, 1, day))),
        );
      }
      await projects.setArchived(old, true);
      expect(await projects.getRecentIds(), [p, c, b]);
    });

    test('creates default columns and validates the key', () async {
      final List<BoardColumn> columns = await projects.getColumns(p);
      expect(columns.map((c) => c.name), [
        'To Do',
        'In Progress',
        'In Review',
        'Done',
      ]);
      expect((await projects.getProjects()).single.key, 'APP');
      expect(projects.create(name: 'B', key: '1x'), throwsInput);
      expect(projects.create(name: ' ', key: 'BB'), throwsInput);
      await expectLater(
        projects.create(name: 'B', key: 'App'),
        throwsA(isA<DuplicateNameException>()),
      );
    });

    test('delete removes everything, also with tasks', () async {
      final int a = await add('a');
      await tasks.addComment(a, '[]', 'hi');
      await projects.remove(p);
      expect(await db.select(db.tasks).get(), isEmpty);
      expect(await db.select(db.boardColumns).get(), isEmpty);
      expect(await db.select(db.comments).get(), isEmpty);
    });

    test('column rules', () async {
      final int a = await add('a');
      await expectLater(projects.removeColumn(todo), throwsInput);
      final int next = await projects.addColumn(
        p,
        name: 'Next',
        category: ColumnCategory.todo,
      );
      await expectLater(
        projects.removeColumn(todo),
        throwsA(isA<ColumnNotEmptyException>()),
      );
      await expectLater(
        projects.editColumn(done, category: ColumnCategory.todo),
        throwsInput,
      );
      await projects.removeColumn(todo, moveTasksTo: done);
      expect((await get(a)).resolvedAt, isNotNull);
      final int shipped = await projects.addColumn(
        p,
        name: 'Shipped',
        category: ColumnCategory.done,
      );
      await projects.editColumn(done, category: ColumnCategory.inProgress);
      expect((await get(a)).resolvedAt, isNull);
      await projects.reorderColumns(p, [
        shipped,
        for (final c in await projects.getColumns(p))
          if (c.id != shipped) c.id,
      ]);
      expect((await projects.getColumns(p)).first.id, shipped);
      expect(next, isPositive);
    });

    test('renaming the key renames tasks', () async {
      final int a = await add('a');
      await projects.edit(p, key: 'NEW');
      expect((await get(a)).key, 'NEW-1');
    });
  });

  group('tasks', () {
    test('numbers are never reused', () async {
      final int a = await add('a');
      await tasks.remove(a);
      expect((await get(await add('b'))).key, 'APP-2');
    });

    test('hierarchy rules', () async {
      final int epic = await add('e', type: TaskType.epic);
      final int story = await add('s', type: TaskType.story, parent: epic);
      final int sub = await add('u', type: TaskType.subtask, parent: story);
      await expectLater(add('x', type: TaskType.subtask), throwsInput);
      await expectLater(
        add('x', type: TaskType.subtask, parent: epic),
        throwsInput,
      );
      await expectLater(add('x', parent: story), throwsInput);
      await expectLater(
        add('x', type: TaskType.epic, parent: epic),
        throwsInput,
      );
      final int other = await projects.create(name: 'O', key: 'OO');
      await expectLater(add('x', project: other, parent: epic), throwsInput);
      await expectLater(
        tasks.edit(story, (d) => d.copyWith(type: TaskType.epic)),
        throwsInput,
      );
      await expectLater(
        tasks.edit(epic, (d) => d.copyWith(type: TaskType.task)),
        throwsInput,
      );
      expect((await get(story)).subtaskCount, 1);
      expect((await get(story)).parentKey, 'APP-1');
      await tasks.remove(epic);
      expect((await get(story)).parentId, isNull);
      await tasks.remove(story);
      expect(await tasks.getById(sub), isNull);
    });

    test('edits merge, and only real changes are logged', () async {
      final int a = await add('a');
      await Future.wait([
        tasks.edit(a, (d) => d.copyWith(storyPoints: 5)),
        tasks.edit(a, (d) => d.copyWith(priority: TaskPriority.high)),
      ]);
      await tasks.edit(a, (d) => d);
      final Task t = await get(a);
      expect((t.storyPoints, t.priority), (5, TaskPriority.high));
      final List<ActivityEntry> log = await tasks.getActivity(a);
      expect(log.map((e) => e.field), [
        ActivityField.priority,
        ActivityField.storyPoints,
        ActivityField.created,
      ]);
      expect(log.first.oldValue, 'Medium');
      expect(log.first.newValue, 'High');
    });

    test('done sets and clears resolvedAt', () async {
      final int a = await add('a');
      await tasks.move(a, columnId: done);
      expect((await get(a)).resolvedAt, isNotNull);
      await tasks.move(a, columnId: todo);
      expect((await get(a)).resolvedAt, isNull);
    });

    test('ordering survives many inserts at one spot', () async {
      final int first = await add('first');
      final int last = await add('last');
      final int a = await add('a');
      final int b = await add('b');
      for (var i = 0; i < 100; i++) {
        await tasks.move(a, columnId: todo, beforeTaskId: last);
        await tasks.move(b, columnId: todo, beforeTaskId: last);
      }
      expect(await titles(), ['first', 'a', 'b', 'last']);
      await tasks.move(last, columnId: todo, beforeTaskId: first);
      expect(await titles(), ['last', 'first', 'a', 'b']);
      await tasks.move(last, columnId: todo);
      expect(await titles(), ['first', 'a', 'b', 'last']);
    });

    test('search', () async {
      await add('Fix 100% crash');
      await add('Other');
      final int hidden = await projects.create(name: 'H', key: 'HID');
      await add('crash too', project: hidden);
      await projects.setArchived(hidden, true);
      Future<List<String>> find(String q) async =>
          (await tasks.search(q)).map((t) => t.key).toList();
      expect(await find('app-2'), ['APP-2']);
      expect(await find('CRASH'), ['APP-1']);
      expect(await find('%'), ['APP-1']);
      expect(await find('_'), isEmpty);
      expect(await find('  '), isEmpty);
    });

    test('links are unique in both directions', () async {
      final int a = await add('a');
      final int b = await add('b');
      await tasks.addLink(a, b, LinkType.blocks);
      await expectLater(tasks.addLink(b, a, LinkType.blocks), throwsInput);
      await expectLater(tasks.addLink(a, a, LinkType.relates), throwsInput);
      expect((await tasks.getLinks(b)).single.$2.title, 'a');
    });

    test('tasks show label and member changes', () async {
      final int m = await members.create(name: 'Sam', projectIds: {p});
      final int l = await projects.addLabel(p, name: 'ui');
      final int a = await add('a');
      await tasks.edit(a, (d) => d.copyWith(assigneeId: m, labelIds: [l]));
      Future<String> shown() async {
        final Task t = await get(a);
        return '${t.assignee?.name} ${t.labels.map((l) => l.name)}';
      }

      expect(await shown(), 'Sam (ui)');
      await members.edit(m, name: 'Kim');
      expect(await shown(), 'Kim (ui)');
      await projects.removeLabel(l);
      expect(await shown(), 'Kim ()');
      await members.remove(m);
      expect(await shown(), 'null ()');
    });

    test('upcoming reminders skip done, past and archived', () async {
      final DateTime soon = DateTime.now().add(const Duration(hours: 1));
      Future<int> reminder(String t, DateTime at) async {
        final int id = await add(t);
        await tasks.edit(id, (d) => d.copyWith(reminderAt: at));
        return id;
      }

      await reminder('soon', soon);
      await reminder('past', DateTime(2020));
      await tasks.move(await reminder('done', soon), columnId: done);
      final List<Task> list = await tasks.getUpcomingReminders();
      expect(list.map((t) => t.title), ['soon']);
      await projects.setArchived(p, true);
      expect(await tasks.getUpcomingReminders(), isEmpty);
    });
  });

  group('sprints', () {
    final start = DateTime(2026, 1, 1);
    final end = DateTime(2026, 1, 15);

    test('lifecycle', () async {
      final int s1 = await sprints.create(p);
      final int s2 = await sprints.create(p, name: 'Two');
      final int open = await add('open', sprint: s1);
      final int sub = await add('sub', type: TaskType.subtask, parent: open);
      final int finished = await add('finished', sprint: s1);
      expect((await get(sub)).sprintId, s1);
      await expectLater(tasks.moveToSprint(sub, s2), throwsInput);
      await expectLater(sprints.start(s1, end, start), throwsInput);
      await sprints.start(s1, start, end);
      await expectLater(
        sprints.start(s2, start, end),
        throwsA(isA<SprintStateException>()),
      );
      await expectLater(
        sprints.remove(s1),
        throwsA(isA<SprintStateException>()),
      );
      await tasks.move(finished, columnId: done);
      await sprints.complete(s1, moveOpenTasksTo: s2);
      expect((await get(open)).sprintId, s2);
      expect((await get(sub)).sprintId, s2);
      expect((await get(finished)).sprintId, s1);
      await expectLater(
        tasks.moveToSprint(open, s1),
        throwsA(isA<SprintStateException>()),
      );
      // Reopened work must not be hidden in a completed sprint.
      await tasks.move(finished, columnId: todo);
      expect((await get(finished)).sprintId, isNull);
      await sprints.remove(s2);
      expect((await get(open)).sprintId, isNull);
      expect((await get(sub)).sprintId, isNull);
    });
  });

  group('backup', () {
    Future<String> state() async {
      final json = jsonDecode(await backup.export()) as Map<String, dynamic>;
      return jsonEncode(json['data']);
    }

    test('round trip', () async {
      final int epic = await add('e', type: TaskType.epic);
      final int child = await add('c', parent: epic);
      // The parent has a higher id than its child.
      final int late = await add('late', type: TaskType.epic);
      await tasks.edit(child, (d) => d.copyWith(parentId: late));
      await tasks.addComment(child, '[{"insert":"x\\n"}]', 'x');
      await tasks.addLink(epic, child, LinkType.relates);
      final String json = await backup.export();
      final String before = await state();
      await projects.remove(p);
      await backup.import(json);
      expect(await state(), before);
      expect((await get(await add('n'))).key, 'APP-4');
    });

    test('bad files change nothing', () async {
      await add('a');
      final String before = await state();
      final String good = await backup.export();
      Map<String, dynamic> copy() => jsonDecode(good) as Map<String, dynamic>;
      final Map<String, dynamic> future = copy()..['version'] = 99;
      final Map<String, dynamic> partial = copy();
      (partial['data'] as Map).remove('tasks');
      final Map<String, dynamic> orphan = copy();
      _firstRow(orphan, 'tasks')['columnId'] = 999;
      final Map<String, dynamic> badNumber = copy();
      _firstRow(badNumber, 'projects')['nextTaskNumber'] = 1;
      for (final String bad in [
        'nope',
        '[]',
        '{}',
        jsonEncode(future),
        jsonEncode(partial),
        jsonEncode(orphan),
        jsonEncode(badNumber),
      ]) {
        await expectLater(backup.import(bad), throwsInput);
        expect(await state(), before);
      }
    });
  });

  group('people', () {
    late int p;
    late int me;
    setUp(() async {
      me = await members.create(name: 'Me', me: true);
      p = await projects.create(name: 'Team', key: 'TEAM');
    });

    Future<int> assigned(int member) => tasks.create(
      p,
      TaskDraft(type: TaskType.task, title: 'x', assigneeId: member),
    );

    test('who makes a project manages it; the last admin stays', () async {
      expect((await members.getDirectory()).inProject(p).single, (
        (await members.getAll()).single,
        MemberRole.admin,
      ));
      await expectLater(
        members.setAccess(p, me, MemberRole.member),
        throwsInput,
      );
      await expectLater(members.removeAccess(p, me), throwsInput);
      await expectLater(members.remove(me), throwsInput);
      await expectLater(members.setActive(me, active: false), throwsInput);
      final int sam = await members.create(name: 'Sam');
      await members.setAccess(p, sam, MemberRole.admin);
      await members.setAccess(p, me, MemberRole.member);
      // Now Sam is the only one.
      await expectLater(members.setActive(sam, active: false), throwsInput);
    });

    test('only active admins and members get tasks', () async {
      final int sam = await members.create(name: 'Sam');
      await expectLater(assigned(sam), throwsInput);
      await members.setAccess(p, sam, MemberRole.viewer);
      await expectLater(assigned(sam), throwsInput);
      await members.setAccess(p, sam, MemberRole.member);
      final int id = await assigned(sam);
      expect((await members.getDirectory()).openTasksOf(sam), 1);
      await members.setActive(sam, active: false);
      await expectLater(assigned(sam), throwsInput);
      // Old work stays, and can still be changed.
      await tasks.edit(id, (d) => d.copyWith(title: 'y'));
      expect((await tasks.getById(id))?.assignee?.name, 'Sam');
    });

    test('names and email addresses are checked', () async {
      await members.create(name: 'Sam', email: 'sam@example.com');
      await expectLater(
        members.create(name: 'sam'),
        throwsA(isA<DuplicateNameException>()),
      );
      await expectLater(
        members.create(name: 'Kim', email: 'SAM@example.com'),
        throwsA(isA<DuplicateNameException>()),
      );
      await expectLater(members.create(name: 'Kim', email: 'no'), throwsInput);
    });

    test('tasks, comments and history say who', () async {
      final int id = await assigned(me);
      await tasks.addComment(id, '[{"insert":"a\\n"}]', 'a');
      final Task t = (await tasks.getById(id))!;
      expect(t.reporter?.name, 'Me');
      expect((await tasks.getComments(id)).single.author?.name, 'Me');
      expect((await tasks.getActivity(id)).single.member?.name, 'Me');
      // Also after the task was deleted and brought back.
      await tasks.remove(id);
      await tasks.undoLast(p);
      expect((await tasks.getComments(id)).single.author?.name, 'Me');
      expect((await tasks.getById(id))?.reporter?.name, 'Me');
    });

    test('merging labels keeps every task grouped', () async {
      final int a = await projects.addLabel(p, name: 'a');
      final int b = await projects.addLabel(p, name: 'b');
      final int both = await assigned(me);
      final int one = await assigned(me);
      await tasks.edit(both, (d) => d.copyWith(labelIds: [a, b]));
      await tasks.edit(one, (d) => d.copyWith(labelIds: [a]));
      await projects.mergeLabel(a, intoId: b);
      for (final id in [both, one]) {
        final Task t = (await tasks.getById(id))!;
        expect(t.labels.map((l) => l.name), ['b']);
      }
      expect((await tasks.getActivity(one)).first.newValue, 'b');
      await expectLater(projects.mergeLabel(b, intoId: b), throwsInput);
    });

    test('backups keep people; older ones give everyone access', () async {
      final int sam = await members.create(
        name: 'Sam',
        email: 'sam@example.com',
        projectIds: {p},
      );
      await assigned(sam);
      final String json = await backup.export();
      await members.setActive(sam, active: false);
      await backup.import(json);
      MemberDirectory people = await members.getDirectory();
      expect(people.me?.name, 'Me');
      expect(people.byId(sam)?.active, isTrue);
      expect(people.inProject(p), hasLength(2));

      final old = jsonDecode(json) as Map<String, dynamic>;
      old['version'] = 2;
      final data = old['data'] as Map<String, dynamic>
        ..remove('me')
        ..remove('project_members');
      void drop(String table, List<String> keys) {
        for (final row in data[table] as List<dynamic>) {
          keys.forEach((row as Map<String, dynamic>).remove);
        }
      }

      drop('members', ['email', 'jobTitle', 'active']);
      drop('labels', ['description']);
      drop('tasks', ['reporterId']);
      drop('activity_entries', ['memberId']);
      await backup.import(jsonEncode(old));
      people = await members.getDirectory();
      expect(people.me, isNull);
      expect(people.assignable(p), hasLength(2));
    });
  });
}

Map<String, dynamic> _firstRow(Map<String, dynamic> backup, String table) {
  final data = backup['data'] as Map<String, dynamic>;
  return (data[table] as List<dynamic>).first as Map<String, dynamic>;
}
