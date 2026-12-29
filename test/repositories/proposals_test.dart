import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/settings/settings.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/repositories/backup/backup_repo_impl.dart';
import 'package:task_manager/repositories/member/member_repo_impl.dart';
import 'package:task_manager/repositories/project/project_repo_impl.dart';
import 'package:task_manager/repositories/proposal/proposal_repo_impl.dart';
import 'package:task_manager/repositories/settings/settings_repo_impl.dart';
import 'package:task_manager/repositories/sprint/sprint_repo_impl.dart';
import 'package:task_manager/repositories/task/task_repo_impl.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/agent/agent_tools.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';

void main() {
  // The upgrade test opens its file twice, one after the other.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late ProjectRepoImpl projects;
  late TaskRepoImpl tasks;
  late SprintRepoImpl sprints;
  late ProposalRepoImpl proposals;
  late AgentTools tools;
  late int p;
  late List<int> columns;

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
    proposals = ProposalRepoImpl(db);
    tools = AgentTools(
      projects: projects,
      tasks: tasks,
      sprints: sprints,
      members: MemberRepoImpl(db),
      proposals: proposals,
      settings: SettingsRepoImpl(db),
    );
    p = await projects.create(name: 'App', key: 'APP');
    columns = [for (final c in await projects.getColumns(p)) c.id];
  });
  tearDown(() => db.close());

  Future<int> add(String title, {TaskType type = TaskType.task, int? parent}) =>
      tasks.create(p, TaskDraft(type: type, title: title, parentId: parent));
  Future<Task> get(int id) async => (await tasks.getById(id))!;
  Future<List<String>> titles() async =>
      (await tasks.getByProject(p)).map((t) => t.title).toList();
  Matcher throwsInput(String text) => throwsA(
    isA<InvalidInputException>().having(
      (e) => e.message,
      'message',
      contains(text),
    ),
  );

  Future<Proposal> propose(List<Map<String, dynamic>> changes) async {
    await tools.call('propose_changes', {
      'project': 'APP',
      'agent': 'Claude',
      'summary': 'Test',
      'changes': changes,
    });
    return (await proposals.getAll()).first;
  }

  Future<void> acceptAll(Proposal x) =>
      proposals.accept(x.id, x.changes.map((c) => c.id).toSet());

  group('undo', () {
    test('edit, move and create', () async {
      final int a = await add('a');
      await tasks.edit(a, (d) => d.copyWith(title: 'b', storyPoints: 3));
      await tasks.move(a, columnId: columns.last);
      expect((await tasks.undoLast(p))!.label, 'Move APP-1 to Done');
      expect((await get(a)).resolvedAt, isNull);
      await tasks.undoLast(p);
      expect(((await get(a)).title, (await get(a)).storyPoints), ('a', null));
      await tasks.undoLast(p);
      expect(await tasks.getById(a), isNull);
      expect(await tasks.undoLast(p), isNull);
    });

    test('order is put back', () async {
      final int a = await add('a');
      await add('b');
      await tasks.move(a, columnId: columns.first);
      expect(await titles(), ['b', 'a']);
      expect((await tasks.undoLast(p))!.label, 'Reorder APP-1');
      expect(await titles(), ['a', 'b']);
    });

    test('a deleted task comes back with everything', () async {
      final int a = await add('a');
      final int other = await add('other');
      final int label = await projects.addLabel(p, name: 'x');
      await tasks.edit(a, (d) => d.copyWith(labelIds: [label]));
      final int sub = await add('sub', type: TaskType.subtask, parent: a);
      await tasks.addComment(a, '[]', 'hi');
      await tasks.addLink(a, other, LinkType.blocks);
      await tasks.addLink(a, sub, LinkType.relates);
      await tasks.addChecklistItem(a, 'check');
      final Task before = await get(a);
      final int history = (await tasks.getActivity(a)).length;
      await tasks.remove(a);
      expect(await titles(), ['other']);
      await tasks.undoLast(p);
      expect(await get(a), before);
      expect((await get(sub)).parentId, a);
      expect((await tasks.getComments(a)).single.bodyText, 'hi');
      expect(await tasks.getLinks(a), hasLength(2));
      expect((await tasks.getChecklist(a)).single.title, 'check');
      expect(await tasks.getActivity(a), hasLength(history));
    });

    test('a deleted epic gets its tasks back', () async {
      final int epic = await add('e', type: TaskType.epic);
      final int a = await add('a', parent: epic);
      await tasks.remove(epic);
      expect((await get(a)).parentId, isNull);
      await tasks.undoLast(p);
      expect((await get(a)).parentId, epic);
    });

    test('a moved sprint takes the subtasks back too', () async {
      final int s = await sprints.create(p);
      final int a = await add('a');
      final int sub = await add('sub', type: TaskType.subtask, parent: a);
      await tasks.moveToSprint(a, s);
      expect((await get(sub)).sprintId, s);
      await tasks.undoLast(p);
      expect(
        ((await get(a)).sprintId, (await get(sub)).sprintId),
        (null, null),
      );
    });
  });

  group('checklist', () {
    test('blocks done until every item is ticked', () async {
      final int a = await add('a');
      final int item = await tasks.addChecklistItem(a, 'Tests pass');
      await expectLater(
        tasks.move(a, columnId: columns.last),
        throwsInput('1 item is still open'),
      );
      await tasks.editChecklistItem(item, done: true, evidence: '44 passed');
      await tasks.move(a, columnId: columns.last);
      final Task task = await get(a);
      expect(task.resolvedAt, isNotNull);
      expect((task.checklistCount, task.checklistDoneCount), (1, 1));
      final ChecklistItem stored = (await tasks.getChecklist(a)).single;
      expect((stored.evidence, stored.evidenceBy), ('44 passed', null));
      await tasks.undoLast(p);
      await tasks.undoLast(p);
      expect((await tasks.getChecklist(a)).single.done, isFalse);
    });

    test('is part of a backup; older backups have none', () async {
      final backup = BackupRepoImpl(db);
      final int a = await add('a');
      await tasks.addChecklistItem(a, 'x');
      final json = jsonDecode(await backup.export()) as Map<String, dynamic>;
      await tasks.removeChecklistItem((await tasks.getChecklist(a)).single.id);
      await backup.import(jsonEncode(json));
      expect((await tasks.getChecklist(a)).single.title, 'x');
      expect(await tasks.undoLast(p), isNull);
      (json['data'] as Map<String, dynamic>).remove('checklist_items');
      json['version'] = 1;
      await backup.import(jsonEncode(json));
      expect(await tasks.getChecklist(a), isEmpty);
    });
  });

  group('proposals', () {
    test('change nothing until accepted, and undo as a whole', () async {
      final int a = await add('Ship it');
      final int item = await tasks.addChecklistItem(a, 'Tests pass');
      final Proposal x = await propose([
        {'action': 'create', 'ref': 'e', 'title': 'Epic', 'type': 'epic'},
        {
          'action': 'create',
          'title': 'Part',
          'parent': 'e',
          'status': 'in progress',
          'checklist': ['Reviewed'],
        },
        {'action': 'edit', 'task': 'APP-1', 'status': 'Done', 'parent': null},
        {
          'action': 'submit_evidence',
          'task': 'app-1',
          'checklist_item': item,
          'evidence': '44 tests passed',
        },
        {'action': 'comment', 'task': 'APP-1', 'text': 'All good'},
      ]);
      expect(await titles(), ['Ship it']);
      expect((await get(a)).resolvedAt, isNull);
      expect(x.changes[1].dependsOn, x.changes[0].id);
      expect(x.changes[2].fields.first.to, 'Done');

      await acceptAll(x);
      expect(await titles(), ['Ship it', 'Epic', 'Part']);
      expect((await get(a)).resolvedAt, isNotNull);
      final ChecklistItem proof = (await tasks.getChecklist(a)).single;
      expect((proof.done, proof.evidenceBy), (true, 'Claude'));
      expect(
        (await tasks.getActivity(a)).map((e) => e.actor),
        containsAll(['Claude', null]),
      );
      expect((await tasks.getByProject(p)).last.key, 'APP-3');

      expect((await proposals.undo(x.id)).kept, 0);
      expect(await titles(), ['Ship it']);
      expect((await get(a)).resolvedAt, isNull);
      expect((await tasks.getChecklist(a)).single.evidence, '');
      expect(await tasks.getComments(a), isEmpty);
      await expectLater(proposals.undo(x.id), throwsInput('nothing to undo'));
    });

    test('undo keeps newer work', () async {
      final int a = await add('a');
      final Proposal x = await propose([
        {'action': 'edit', 'task': 'APP-1', 'title': 'b', 'priority': 'high'},
        {'action': 'create', 'title': 'new'},
      ]);
      await acceptAll(x);
      await tasks.edit(a, (d) => d.copyWith(title: 'mine'));
      final int created = (await tasks.getByProject(p)).last.id;
      await tasks.addComment(created, '[]', 'my note');
      expect((await proposals.undo(x.id)).kept, 2);
      final Task task = await get(a);
      expect((task.title, task.priority), ('mine', TaskPriority.medium));
      expect(await titles(), ['mine', 'new']);
    });

    test('a new subtask is in the sprint of its new or old parent', () async {
      final int s = await sprints.create(p);
      final String name = (await sprints.getByProject(p)).single.name;
      final int old = await add('Old');
      await tasks.edit(old, (d) => d.copyWith(sprintId: s));
      final Proposal x = await propose([
        {'action': 'create', 'ref': 'n', 'title': 'New', 'sprint': name},
        {'action': 'create', 'title': 'a', 'type': 'subtask', 'parent': 'n'},
        {
          'action': 'create',
          'title': 'b',
          'type': 'subtask',
          'parent': 'APP-1',
        },
        {'action': 'edit', 'task': 'APP-1', 'sprint': null},
        {'action': 'comment', 'task': 'APP-1', 'text': 'x'},
      ]);
      expect(x.changes.map((c) => c.sprintId), [s, s, s, null, s]);
    });

    test('some changes, none, or a missing parent', () async {
      final Proposal x = await propose([
        {'action': 'create', 'ref': 's', 'title': 'Story', 'type': 'story'},
        {'action': 'create', 'title': 'Sub', 'type': 'subtask', 'parent': 's'},
        {'action': 'create', 'title': 'Other'},
      ]);
      await expectLater(
        proposals.accept(x.id, {x.changes[1].id}),
        throwsInput('not included'),
      );
      await expectLater(
        proposals.accept(x.id, {}),
        throwsInput('at least one'),
      );
      expect(await titles(), isEmpty);
      await proposals.accept(x.id, {x.changes[2].id});
      expect(await titles(), ['Other']);
      final Proposal after = (await proposals.getAll()).single;
      expect(after.changes.map((c) => c.accepted), [false, false, true]);
      await expectLater(proposals.reject(x.id), throwsInput('already decided'));
    });

    test('marks values that changed since', () async {
      final int a = await add('a');
      await propose([
        {'action': 'edit', 'task': 'APP-1', 'priority': 'high'},
      ]);
      expect(
        (await proposals.getAll()).single.changes.single.fields.single.outdated,
        isFalse,
      );
      await tasks.edit(a, (d) => d.copyWith(priority: TaskPriority.low));
      final FieldChange field =
          (await proposals.getAll()).single.changes.single.fields.single;
      expect((field.from, field.to, field.outdated), ('Low', 'High', true));
    });

    test('agents hear what is wrong, and nothing is stored', () async {
      final int a = await add('a');
      await tasks.addChecklistItem(a, 'x');
      final cases = <Map<String, dynamic>, String>{
        {'action': 'delete', 'task': 'APP-1'}: '"action" must be',
        {'action': 'edit', 'task': 'APP-9', 'title': 'x'}: 'no task "APP-9"',
        {'action': 'edit', 'task': 'APP-1', 'status': 'Nope'}: 'To Do',
        {'action': 'edit', 'task': 'APP-1', 'due_date': '31/12'}: '2026-12-31',
        {'action': 'edit', 'task': 'APP-1', 'text': 'x'}: 'does not take text',
        {'action': 'edit', 'task': 'APP-1'}: 'at least one field',
        // Not proven.
        {'action': 'edit', 'task': 'APP-1', 'status': 'Done'}: 'checklist',
        {
          'action': 'submit_evidence',
          'task': 'APP-1',
          'checklist_item': 99,
          'evidence': 'x',
        }: 'no checklist item',
        {'action': 'create', 'title': 'x', 'type': 'subtask'}: 'parent',
        {
          'action': 'create',
          'title': 'x',
          'status': 'Done',
          'checklist': ['y'],
        }: 'open checklist',
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        await expectLater(propose([key]), throwsInput(value));
      }
      expect(await proposals.getAll(), isEmpty);
      expect(await titles(), ['a']);
    });
  });

  group('server', () {
    late AgentServer server;
    late HttpClient client;
    setUp(() async {
      server = AgentServer(tools, port: 0);
      await server.start('secret');
      client = HttpClient();
    });
    tearDown(() async {
      client.close(force: true);
      await server.dispose();
    });

    Future<(int, Object?)> post(
      Object body, {
      Map<String, String> headers = const {},
      String? token = 'secret',
      String method = 'POST',
    }) async {
      final HttpClientRequest r = await client.openUrl(
        method,
        Uri.parse(server.url),
      );
      if (token != null) r.headers.set('Authorization', 'Bearer $token');
      headers.forEach(r.headers.set);
      r.write(body is String ? body : jsonEncode(body));
      final HttpClientResponse a = await r.close();
      final String text = await utf8.decodeStream(a);
      return (a.statusCode, text.isEmpty ? null : jsonDecode(text));
    }

    Object? at(Object? json, String path) => path
        .split('.')
        .fold(json, (value, key) => (value! as Map<String, dynamic>)[key]);

    Map<String, dynamic> rpc(String method, [Map<String, dynamic>? params]) => {
      'jsonrpc': '2.0',
      'id': 1,
      'method': method,
      'params': ?params,
    };

    test('refuses strangers and web pages', () async {
      final Map<String, dynamic> ping = rpc('ping');
      expect((await post(ping, token: null)).$1, 401);
      expect((await post(ping, token: 'secreT')).$1, 401);
      expect(
        (await post(ping, headers: {'Origin': 'https://evil.example'})).$1,
        403,
      );
      expect((await post(ping, headers: {'Host': 'evil.example'})).$1, 403);
      expect((await post('', method: 'GET')).$1, 405);
      expect((await post('{')).$1, 400);
      expect((await post('x' * (1024 * 1024 + 1))).$1, 413);
      expect((await post(ping)).$1, 200);
    });

    test('older clients', () async {
      final (int status, Object? body) = await post(
        rpc('initialize', {'protocolVersion': '2025-06-18'}),
      );
      expect((status, at(body, 'result.protocolVersion')), (200, '2025-06-18'));
      expect(
        (await post({'jsonrpc': '2.0', 'method': 'notifications/initialized'}))
            .$1,
        202,
      );
      final (_, Object? list) = await post(rpc('tools/list'));
      expect(
        at(list, 'result.tools'),
        hasLength(AgentTools.definitions.length),
      );
      final Future<void> told = server.proposed.first;
      final (_, Object? call) = await post(
        rpc('tools/call', {
          'name': 'propose_changes',
          'arguments': {
            'project': 'APP',
            'agent': 'Claude',
            'summary': 's',
            'changes': [
              {'action': 'create', 'title': 'From outside'},
            ],
          },
        }),
      );
      expect(at(call, 'result.isError'), isFalse);
      await told;
      expect(
        (await proposals.getAll()).single.changes.single.title,
        'From outside',
      );
      final (_, Object? wrong) = await post(
        rpc('tools/call', {
          'name': 'get_task',
          'arguments': {'task': 'X-1'},
        }),
      );
      expect(at(wrong, 'result.isError'), isTrue);
    });

    test('newest protocol', () async {
      const Map<String, Map<String, Object>> meta = {
        '_meta': {
          'io.modelcontextprotocol/protocolVersion': '2026-07-28',
          'io.modelcontextprotocol/clientCapabilities': <String, dynamic>{},
        },
      };
      Map<String, String> headers(String m) => {
        'MCP-Protocol-Version': '2026-07-28',
        'Mcp-Method': m,
      };
      final (int status, Object? body) = await post(
        rpc('server/discover', meta),
        headers: headers('server/discover'),
      );
      expect(status, 200);
      expect(at(body, 'result.supportedVersions'), contains('2026-07-28'));
      expect(at(body, 'result.resultType'), 'complete');
      final (int bad, Object? mismatch) = await post(rpc('tools/list', meta));
      expect((bad, at(mismatch, 'error.code')), (400, -32020));
      final (int old, Object? version) = await post(
        rpc('tools/list', {
          '_meta': {'io.modelcontextprotocol/protocolVersion': '1900-01-01'},
        }),
      );
      expect((old, at(version, 'error.code')), (400, -32022));
      final (int unknown, _) = await post(
        rpc('nope', meta),
        headers: headers('nope'),
      );
      expect(unknown, 404);
    });
  });

  for (final version in [1, 2, 3]) {
    test('a database of version $version is upgraded with its data', () async {
      final file = File(
        '${Directory.systemTemp.createTempSync('tm').path}/old.sqlite',
      );
      addTearDown(() => file.parent.deleteSync(recursive: true));
      final made = AppDatabase(NativeDatabase(file));
      final repo = TaskRepoImpl(made);
      final int project = await ProjectRepoImpl(made)
          .create(name: 'O', key: 'OLD');
      final int sam = await MemberRepoImpl(made)
          .create(name: 'Sam', projectIds: {project});
      final int id = await repo.create(
        project,
        TaskDraft(type: TaskType.task, title: 'k', assigneeId: sam),
      );
      await repo.addComment(id, r'[{"insert":"hi\n"}]', 'hi');
      // Back to what the old version looked like.
      for (final String sql in [
        'PRAGMA foreign_keys = OFF',
        'ALTER TABLE app_settings DROP COLUMN onboarded',
        if (version < 3) 'DROP TABLE project_members',
        for (final (table, column) in [
          if (version < 3) ...[
            ('members', 'email'),
            ('members', 'job_title'),
            ('members', 'active'),
            ('labels', 'description'),
            ('tasks', 'reporter_id'),
            ('comments', 'author_id'),
            ('comments', 'agent'),
            ('activity_entries', 'member_id'),
            ('app_settings', 'current_member_id'),
          ],
        ])
          'ALTER TABLE $table DROP COLUMN $column',
        if (version == 1) ...[
          'DROP TABLE checklist_items',
          'DROP TABLE proposal_changes',
          'DROP TABLE proposals',
          'ALTER TABLE activity_entries DROP COLUMN actor',
          'ALTER TABLE app_settings DROP COLUMN agent_access',
          'ALTER TABLE app_settings DROP COLUMN agent_token',
        ],
        'PRAGMA user_version = $version',
      ]) {
        await made.customStatement(sql);
      }
      await made.close();
      final upgraded = AppDatabase(NativeDatabase(file));
      addTearDown(upgraded.close);
      final repo2 = TaskRepoImpl(upgraded);
      final Task task = (await repo2.getByProject(project)).single;
      expect((task.title, task.assignee?.name), ('k', 'Sam'));
      expect(await repo2.getActivity(task.id), hasLength(1));
      expect((await repo2.getComments(task.id)).single.bodyText, 'hi');
      await repo2.addChecklistItem(task.id, 'works');
      final Settings settings = await upgraded.settingsDao.get();
      expect(settings.agentAccess, isFalse);
      // Not new here, so no first steps.
      expect(settings.onboarded, isTrue);
      // Whoever could get tasks before still can.
      final people = MemberRepoImpl(upgraded);
      expect(
        (await people.getDirectory()).assignable(project).single.name,
        'Sam',
      );
      await people.setMe(sam);
      final int next = await repo2.create(
        project,
        const TaskDraft(type: TaskType.task, title: 'new'),
      );
      expect((await repo2.getById(next))?.reporter?.name, 'Sam');
    });
  }
}
