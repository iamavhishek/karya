import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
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
import 'package:task_manager/utils/markdown.dart';

import '../helpers/app_harness.dart';

void main() {
  late AppDatabase db;
  late ProjectRepoImpl projects;
  late TaskRepoImpl tasks;
  late SprintRepoImpl sprints;
  late MemberRepoImpl members;
  late SettingsRepoImpl settings;
  late AgentTools tools;

  Future<Json> read(String tool, [Json args = const {}]) async =>
      await tools.call(tool, args) as Json;
  Future<Json> write(String tool, Json args) =>
      read(tool, {'agent': 'Claude', ...args});
  Future<Json> app(String tool, [Json args = const {}]) =>
      write(tool, {'project': 'APP', ...args});
  Future<Json> onTask(String tool, [Json args = const {}]) =>
      write(tool, {'task': 'APP-1', ...args});
  Future<Json> task([String key = 'APP-1']) => read('get_task', {'task': key});
  Future<Json> project([String key = 'APP']) =>
      read('get_project', {'project': key});
  List<Object?> names(Object? list) => [
    for (final x in (list! as List<dynamic>).cast<Json>()) x['name'],
  ];
  Json first(Object? list) => (list! as List<dynamic>).first as Json;
  Future<void> refuses(Future<Object> work, String text) => expectLater(
    work,
    throwsA(
      isA<DbException>().having(describeDbException, 'message', contains(text)),
    ),
  );

  setUp(() async {
    db = memoryDatabase();
    projects = ProjectRepoImpl(db);
    tasks = TaskRepoImpl(db);
    sprints = SprintRepoImpl(db);
    members = MemberRepoImpl(db);
    settings = SettingsRepoImpl(db);
    tools = AgentTools(
      projects: projects,
      tasks: tasks,
      sprints: sprints,
      members: members,
      proposals: ProposalRepoImpl(db),
      settings: settings,
    );
    await write('create_project', {'name': 'App', 'key': 'APP'});
  });
  tearDown(() => db.close());

  test('every tool is described, and says what it does to data', () {
    final List<Json> all = AgentTools.definitions;
    expect({for (final d in all) d['name']}, hasLength(all.length));
    for (final d in all) {
      final schema = d['inputSchema'] as Json;
      final Iterable<String> known = (schema['properties'] as Json).keys;
      expect(known, containsAll(schema['required'] as List<dynamic>));
      final hints = d['annotations'] as Json;
      final name = d['name'] as String;
      final bool reads = name.startsWith(RegExp('get_|list_|search_'));
      expect(hints['readOnlyHint'], reads, reason: name);
      if (name.startsWith(RegExp('delete_|merge_|complete_'))) {
        expect(hints['destructiveHint'], isTrue, reason: name);
      }
      if (AgentTools.writes(name)) {
        expect(schema['required'], contains('agent'));
      }
    }
    expect(jsonEncode(all), isNotEmpty);
  });

  test('says what is wrong with a call', () async {
    await refuses(tools.call('nope', {}), 'no tool');
    await refuses(read('get_task', {'key': 'APP-1'}), 'It takes task');
    await refuses(
      read('create_task', {'project': 'APP', 'title': 'x'}),
      '"agent" is missing',
    );
    await refuses(write('create_task', {'project': 'X', 'title': 'x'}), 'APP');
    await app('create_task', {'title': 'x'});
    await refuses(onTask('update_task'), 'Nothing to change');
    await refuses(
      onTask('update_task', {'due_date': '2026-02-30'}),
      'must look like',
    );
    await refuses(onTask('update_task', {'status': 'Nope'}), 'To Do');
    await refuses(
      onTask('update_checklist_item', {'item': 99}),
      'no checklist',
    );
  });

  test('a task with all its fields, and its history', () async {
    await app('create_label', {'name': 'ui', 'color': 'teal'});
    await write('create_person', {
      'name': 'Sam',
      'projects': ['APP'],
    });
    await app('create_sprint');
    await app('create_task', {'title': 'Epic', 'type': 'epic'});
    final Json made = await app('create_task', {
      'title': 'Login',
      'type': 'story',
      'description': '# Why\n\n- **safe**\n- fast',
      'status': 'in progress',
      'priority': 'high',
      'assignee': 'sam',
      'reporter': 'Sam',
      'parent': 'APP-1',
      'sprint': 'Sprint 1',
      'story_points': 3,
      'due_date': '2030-01-31',
      'reminder': '2030-01-30T09:15',
      'labels': ['UI'],
      'checklist': ['Tests pass'],
    });
    expect(made['key'], 'APP-2');
    final Json t = await task('APP-2');
    expect(t, containsPair('description', '# Why\n\n- **safe**\n- fast'));
    expect(t, containsPair('status', 'In Progress'));
    expect(t, containsPair('assignee', 'Sam'));
    expect(t, containsPair('reporter', 'Sam'));
    expect(t, containsPair('parent', 'APP-1'));
    expect(t, containsPair('sprint', 'Sprint 1'));
    expect(t, containsPair('due_date', '2030-01-31'));
    expect(t, containsPair('reminder', '2030-01-30T09:15'));
    expect(t, containsPair('labels', ['ui']));
    expect(t, containsPair('story_points', 3));

    await write('update_task', {
      'task': 'APP-2',
      'assignee': null,
      'reminder': null,
      'labels': <String>[],
      'title': 'Sign in',
    });
    final Json after = await task('APP-2');
    expect(after['assignee'], isNull);
    expect(after['reminder'], isNull);
    expect(after['labels'], isEmpty);
    expect(after['title'], 'Sign in');
    // What was not named stays.
    expect(after['priority'], 'high');
    expect(after['description'], t['description']);

    final Task stored = (await tasks.search('APP-2', limit: 1)).single;
    final List<ActivityEntry> history = await tasks.getActivity(stored.id);
    expect(history.map((e) => e.actor).toSet(), {'Claude'});
    final Json seen = await read('get_activity', {'task': 'APP-2'});
    expect(first(seen['activity'])['by'], 'Claude');
    expect(
      (await read('get_activity', {'project': 'APP'}))['activity'],
      isNotEmpty,
    );
  });

  test('a done task cannot be made with an open checklist', () async {
    await refuses(
      app('create_task', {
        'title': 'x',
        'status': 'Done',
        'checklist': ['a'],
      }),
      'cannot be done yet',
    );
    await refuses(
      app('create_task', {
        'title': 'x',
        'checklist': ['a', 'b' * 300],
      }),
      'Checklist item',
    );
    expect((await read('list_tasks', {'project': 'APP'}))['total'], 0);
  });

  test('checklist holds back Done', () async {
    await app('create_task', {'title': 'x'});
    await onTask('add_checklist_items', {
      'items': ['a', 'b'],
    });
    final List<Json> items = ((await task())['checklist'] as List<dynamic>)
        .cast<Json>();
    await refuses(onTask('move_task', {'status': 'Done'}), '');
    await onTask('update_checklist_item', {
      'item': items[0]['id'],
      'ticked': true,
      'evidence': '3 passed',
    });
    await onTask('delete_checklist_item', {'item': items[1]['id']});
    expect((await onTask('move_task', {'status': 'Done'}))['done'], isTrue);
    final Task stored = (await tasks.search('APP-1', limit: 1)).single;
    expect((await tasks.getChecklist(stored.id)).single.evidenceBy, 'Claude');
  });

  test('move, delete and undo', () async {
    for (final title in ['a', 'b', 'c']) {
      await app('create_task', {'title': title});
    }
    await app('create_sprint', {'name': 'S'});
    Future<List<Object?>> order() async => [
      for (final x
          in ((await read('list_tasks', {'project': 'APP'}))['tasks']
                  as List<dynamic>)
              .cast<Json>())
        x['title'],
    ];
    await write('move_task', {'task': 'APP-3', 'before': 'APP-1'});
    expect(await order(), ['c', 'a', 'b']);
    final Json moved = await onTask('move_task', {
      'sprint': 'S',
      'status': 'In Review',
    });
    expect((moved['sprint'], moved['status']), ('S', 'In Review'));
    expect((await onTask('move_task', {'sprint': null}))['sprint'], isNull);
    await onTask('delete_task');
    expect(await order(), ['c', 'b']);
    expect((await app('undo_last_change'))['undone'], contains('APP-1'));
    expect((await order()).toSet(), {'a', 'b', 'c'});
  });

  test('comments and links', () async {
    await app('create_task', {'title': 'a'});
    await app('create_task', {'title': 'b'});
    final Object? id = (await onTask('add_comment', {
      'text': 'It is **ok**',
    }))['comment'];
    Json comment = first((await task())['comments']);
    expect((comment['by'], comment['text']), ('Claude', 'It is **ok**'));
    await onTask('update_comment', {'comment': id, 'text': 'No'});
    comment = first((await task())['comments']);
    expect(comment['text'], 'No');
    await onTask('delete_comment', {'comment': id});
    expect((await task())['comments'], isEmpty);
    // The words of the user stay theirs.
    final Task stored = (await tasks.search('APP-1', limit: 1)).single;
    final int mine = await tasks.addComment(stored.id, '[]', 'mine');
    await refuses(
      onTask('update_comment', {'comment': mine, 'text': 'x'}),
      'A person wrote',
    );

    await onTask('link_tasks', {'relation': 'blocked_by', 'other': 'APP-2'});
    expect(first((await task())['links'])['relation'], 'blocked_by');
    expect(first((await task('APP-2'))['links'])['relation'], 'blocks');
    await refuses(
      onTask('unlink_tasks', {'other': 'APP-2', 'relation': 'blocks'}),
      'not linked',
    );
    await onTask('unlink_tasks', {'other': 'APP-2'});
    expect((await task())['links'], isEmpty);
  });

  test('sprints from start to end', () async {
    await app('create_sprint', {'name': 'One', 'goal': 'g'});
    await app('create_sprint', {'name': 'Two'});
    await refuses(app('start_sprint', {'sprint': 'One'}), 'Add tasks');
    await app('create_task', {'title': 'x', 'sprint': 'One'});
    final Json dates = await app('start_sprint', {
      'sprint': 'One',
      'start_date': '2030-01-01',
    });
    expect(dates['end'], '2030-01-15');
    await app('update_sprint', {'sprint': 'One', 'goal': 'ship'});
    expect(first((await project())['sprints'])['goal'], 'ship');
    await app('complete_sprint', {
      'sprint': 'One',
      'move_open_tasks_to': 'Two',
    });
    expect((await task())['sprint'], 'Two');
    await app('delete_sprint', {'sprint': 'Two'});
    expect((await task())['sprint'], isNull);
    final Project p = (await projects.getProjects()).single;
    final List<Sprint> left = await sprints.getByProject(p.id);
    expect(left.single.state, SprintState.completed);
  });

  test('two sprints of the same name are told apart', () async {
    await app('create_sprint', {'name': 'S'});
    await app('create_sprint', {'name': 'S'});
    await refuses(app('delete_sprint', {'sprint': 'S'}), 'Use "#');
    final Project p = (await projects.getProjects()).single;
    final int last = (await sprints.getByProject(p.id)).last.id;
    await app('delete_sprint', {'sprint': '#$last'});
    expect((await sprints.getByProject(p.id)).single.id, isNot(last));
  });

  test('columns and labels', () async {
    await app('create_column', {
      'name': 'Blocked',
      'means': 'inProgress',
      'position': 2,
    });
    expect(names((await project())['statuses']).take(3), [
      'To Do',
      'Blocked',
      'In Progress',
    ]);
    await app('update_column', {
      'column': 'Blocked',
      'name': 'Waiting',
      'position': 99,
    });
    expect(names((await project())['statuses']).last, 'Waiting');
    await app('create_task', {'title': 'x', 'status': 'Waiting'});
    await app('delete_column', {'column': 'Waiting', 'move_tasks_to': 'To Do'});
    expect((await task())['status'], 'To Do');

    await app('create_label', {'name': 'bug'});
    await app('create_label', {'name': 'defect'});
    await onTask('update_task', {
      'labels': ['defect'],
    });
    await app('merge_label', {'label': 'defect', 'into': 'bug'});
    expect((await task())['labels'], ['bug']);
    await app('update_label', {'label': 'bug', 'name': 'Bug', 'color': 'pink'});
    expect(first((await project())['labels'])['color'], 'pink');
    await app('delete_label', {'label': 'Bug'});
    expect((await task())['labels'], isEmpty);
  });

  test('projects: edit, archive, and delete only by name', () async {
    await app('create_task', {'title': 'x'});
    await app('update_project', {'key': 'NEW', 'name': 'Better'});
    expect((await task('NEW-1'))['title'], 'x');
    await write('update_project', {'project': 'NEW', 'archived': true});
    expect((await read('list_projects'))['projects'], isEmpty);
    await write('update_project', {'project': 'NEW', 'archived': false});
    await refuses(
      write('delete_project', {'project': 'NEW', 'confirm_name': 'App'}),
      'not the name',
    );
    await write('delete_project', {'project': 'NEW', 'confirm_name': 'Better'});
    expect(await projects.getProjects(), isEmpty);
  });

  test('people and their access', () async {
    for (final name in ['Sam', 'Kim']) {
      await write('create_person', {'name': name});
    }
    await write('update_person', {'person': 'kim', 'name': 'Lee'});
    for (final name in ['Sam', 'Lee']) {
      await app('set_project_access', {'person': name, 'role': 'member'});
    }
    await app('create_task', {'title': 'x', 'assignee': 'Sam'});
    await app('set_project_access', {
      'person': 'Sam',
      'role': null,
      'assign_open_tasks_to': 'Lee',
    });
    expect((await task())['assignee'], 'Lee');
    await refuses(
      write('update_person', {'person': 'Lee', 'name': 'x', 'active': false}),
      'calls of their own',
    );
    await write('update_person', {'person': 'Sam', 'uses_this_app': true});
    expect((await read('get_overview'))['you_work_for'], 'Sam');
    await write('delete_person', {'person': 'Lee'});
    expect((await task())['assignee'], isNull);
    expect(
      names((await read('list_people'))['people']),
      isNot(contains('Lee')),
    );
  });

  test('theme and decisions about proposals', () async {
    await write('set_theme', {'theme': 'dark'});
    expect((await settings.get()).themePreference.name, 'dark');
    final Json made = await app('propose_changes', {
      'summary': 's',
      'changes': [
        {'action': 'create', 'title': 'a'},
        {'action': 'create', 'title': 'b'},
      ],
    });
    final Json x = first((await read('list_proposals'))['proposals']);
    await refuses(
      write('decide_proposal', {
        'proposal': x['id'],
        'decision': 'accept',
        'changes': [12345],
      }),
      'ids of this proposal',
    );
    await write('decide_proposal', {
      'proposal': made['proposal'],
      'decision': 'accept',
      'changes': [first(x['changes'])['id']],
    });
    expect((await read('list_tasks', {'project': 'APP'}))['total'], 1);
    await write('decide_proposal', {'proposal': x['id'], 'decision': 'undo'});
    expect((await read('list_tasks', {'project': 'APP'}))['total'], 0);
  });

  test('several changes are told once', () async {
    final server = AgentServer(tools, port: 0);
    await server.start('secret');
    final client = HttpClient();
    var told = 0;
    server.changed.listen((_) => told++);
    Future<void> call(String tool, Json args) async {
      final HttpClientRequest r = await client.postUrl(Uri.parse(server.url));
      r.headers.set('Authorization', 'Bearer secret');
      r.write(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'tools/call',
          'params': {'name': tool, 'arguments': args},
        }),
      );
      await (await r.close()).drain<void>();
    }

    await call('list_projects', {});
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(told, 0);
    for (final title in ['a', 'b', 'c']) {
      await call('create_task', {
        'agent': 'Claude',
        'project': 'APP',
        'title': title,
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(told, inInclusiveRange(1, 2));
    client.close(force: true);
    await server.dispose();
  });

  group('Markdown', () {
    String again(String text) {
      final (:String json, :String plain) = markdownToRichText(text);
      return richTextToMarkdown(json, plain);
    }

    test('comes back as it was written', () {
      for (final text in [
        'Plain text',
        '# One\n## Two\n\ntext',
        '**bold** and *italic* and ~~gone~~ and <u>under</u> and `code`',
        '***both***',
        '- a\n  - b\n- c',
        '1. a\n2. b',
        '- [ ] open\n- [x] done',
        '> said',
        '```\nfinal x = a * b * c;\n# no heading\n```',
        '[site](https://example.com/a_b)',
        'snake_case_name and 2 * 3 * 4',
        r'\# not a heading',
        r'1\. not a list',
      ]) {
        expect(again(text), text);
      }
    });

    test('plain text has no signs, and bad links stay text', () {
      expect(markdownToRichText('# A\n- **b**').plain, 'A\nb');
      expect(
        markdownToRichText('[x](javascript:alert)').json,
        isNot(contains('"link"')),
      );
    });

    test('text of the editor that looks like Markdown stays text', () {
      for (final text in [
        '# a',
        '- a',
        '> a',
        '1. a',
        '**a**',
        '*a*',
        '_a_',
        '`a`',
        r'a\*b',
        '[a](https://b.c)',
        '```',
        '- [ ] a',
        '<u>a</u>',
        'a*b*c_d_e',
      ]) {
        final String json = jsonEncode([
          {'insert': '$text\n'},
        ]);
        final String markdown = richTextToMarkdown(json, text);
        expect(jsonDecode(markdownToRichText(markdown).json), [
          {'insert': text},
          {'insert': '\n'},
        ], reason: markdown);
      }
    });
  });
}
