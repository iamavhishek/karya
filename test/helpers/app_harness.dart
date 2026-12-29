import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/main.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/repositories/member/member_repo_impl.dart';
import 'package:task_manager/repositories/project/project_repo_impl.dart';
import 'package:task_manager/repositories/proposal/proposal_repo_impl.dart';
import 'package:task_manager/repositories/settings/settings_repo_impl.dart';
import 'package:task_manager/repositories/sprint/sprint_repo_impl.dart';
import 'package:task_manager/repositories/task/task_repo_impl.dart';
import 'package:task_manager/screens/home/home_screen.dart';
import 'package:task_manager/services/agent/agent_tools.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/services/instance/instance.dart';
import 'package:task_manager/services/notification/notification_service.dart';
import 'package:task_manager/services/router/router_path.dart';

const desktop = Size(1440, 900);
const tablet = Size(800, 1000);
const phone = Size(390, 844);

class FakeNotifications implements NotificationService {
  // Lives as long as the test.
  // ignore: close_sinks
  final StreamController<TaskRef> taps = StreamController();
  final Map<int, DateTime> scheduled = {};
  bool allowed = true;

  @override
  Stream<TaskRef> get opened => taps.stream;
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> cancelScheduled() async => scheduled.clear();
  @override
  Future<void> schedule(
    TaskRef task, {
    required String title,
    required String body,
    required DateTime at,
  }) async => scheduled[task.taskId] = at;
  @override
  Future<void> cancel(int taskId) async => scheduled.remove(taskId);
}

class FakeFiles implements FileService {
  String? saved;
  String? toOpen;

  @override
  Future<String?> pickText() async => toOpen;
  @override
  Future<bool> saveText(String fileName, String text) async {
    saved = text;
    return true;
  }
}

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// The whole app on an in-memory database.
class Harness {
  Harness(this.tester);
  final WidgetTester tester;
  final AppDatabase db = memoryDatabase();
  int? _project;
  final notifications = FakeNotifications();
  final files = FakeFiles();

  late final projects = ProjectRepoImpl(db);
  late final tasks = TaskRepoImpl(db);
  late final sprints = SprintRepoImpl(db);
  late final members = MemberRepoImpl(db);
  late final settings = SettingsRepoImpl(db);
  late final agent = AgentTools(
    projects: projects,
    tasks: tasks,
    sprints: sprints,
    members: members,
    proposals: ProposalRepoImpl(db),
    settings: settings,
  );

  /// Starts on the board of the last made [project], or on the home page
  /// when there is none or with [home]. The first steps only show on a
  /// [firstRun].
  Future<void> start({
    Size size = desktop,
    double textScale = 1,
    bool home = false,
    bool firstRun = false,
  }) async {
    if (!firstRun) await settings.setOnboarded();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Not awaited: the test clock has stopped by then.
    addTearDown(() => unawaited(db.close()));
    await tester.pumpWidget(
      MyApp(
        instance: Instance(db: db, notifications: notifications, files: files),
      ),
    );
    await settle();
    if (_project case final id? when !home) {
      GoRouter.of(tester.element(find.byType(HomeScreen)))
          .go(RoutePath.view(id, ProjectView.board));
      await settle();
    }
  }

  Future<void> settle() async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  /// Pumps frames until database [work] is done.
  Future<T> run<T>(Future<T> work) async {
    late T value;
    Object? error;
    StackTrace? trace;
    var done = false;
    unawaited(
      work
          .then((v) => value = v)
          .then(
            (_) => done = true,
            onError: (Object e, StackTrace s) {
              error = e;
              trace = s;
              done = true;
            },
          ),
    );
    for (var i = 0; i < 1000 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    if (!done) fail('Database work did not finish');
    if (error case final error?) Error.throwWithStackTrace(error, trace!);
    return value;
  }

  Future<void> resize(Size size) async {
    tester.view.physicalSize = size;
    await settle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await settle();
  }

  Future<void> tapText(String text) => tap(find.text(text));
  Future<void> tapTip(String text) => tap(find.byTooltip(text));

  Future<void> key(LogicalKeyboardKey k, {String? character}) async {
    await tester.sendKeyEvent(k, character: character);
    await settle();
  }

  Future<int> project({String name = 'Mobile App', String key = 'APP'}) async {
    final int id = await projects.create(name: name, key: key);
    await settings.setLastProject(id);
    _project = id;
    return id;
  }

  Future<int> task(
    int project,
    String title, {
    TaskType type = TaskType.task,
    int? parent,
    int? sprint,
  }) => tasks.create(
    project,
    TaskDraft(type: type, title: title, parentId: parent, sprintId: sprint),
  );

  /// Hands in a proposal the way an agent does.
  Future<void> propose(String summary, List<Map<String, dynamic>> changes) =>
      agent.call('propose_changes', {
        'project': 'APP',
        'agent': 'Claude',
        'summary': summary,
        'changes': changes,
      });

  Future<List<int>> columnIds(int project) async =>
      (await run(projects.getColumns(project))).map((c) => c.id).toList();

  Future<Task> get(int id) async {
    final Task? task = await run<Task?>(tasks.getById(id));
    return task!;
  }
}
