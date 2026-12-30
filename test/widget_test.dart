import 'dart:math';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task_link/task_link.dart';
import 'package:task_manager/screens/board/board_screen.dart';
import 'package:task_manager/screens/board/widgets/board_column_view.dart';
import 'package:task_manager/screens/board/widgets/ghost_card.dart';
import 'package:task_manager/screens/board/widgets/task_card.dart';
import 'package:task_manager/screens/home/home_screen.dart';
import 'package:task_manager/screens/home/widgets/project_card.dart';
import 'package:task_manager/screens/list/widgets/task_table_row.dart';
import 'package:task_manager/screens/shell/widgets/shell_nav.dart';
import 'package:task_manager/screens/task_detail/task_detail_screen.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/panel.dart';
import 'package:task_manager/widgets/resize_handle.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/select_field.dart';

import 'helpers/app_harness.dart';

const delta = r'[{"insert":"Hello world\n"}]';

void expectNoError(WidgetTester t, String view) {
  final Object? error = t.takeException() as Object?;
  expect(
    error,
    isNull,
    reason: error is FlutterError ? '$view ${error.toStringDeep()}' : view,
  );
}

/// Every settings page of the app and of project [p].
List<String> _settingsPaths(int p) => [
  for (final s in AppSection.values)
    if (s != AppSection.agents) RoutePath.appSettings(s),
  for (final s in ProjectSection.values) RoutePath.projectSettings(p, s),
];

void main() {
  testWidgets('create project, add task, move by menu and by drag', (t) async {
    final h = Harness(t);
    await h.start();
    expect(find.text('Create your first project'), findsOneWidget);
    await h.tapText('New project');
    await t.enterText(find.widgetWithText(TextField, 'Name'), 'Mobile App');
    await h.tapText('Create project');
    expect(find.text('To Do'), findsOneWidget);
    final Project p = (await h.run(h.projects.getProjects())).single;
    expect(p.key, 'MA');

    await h.tapText('Create');
    await t.enterText(find.widgetWithText(TextField, 'Title'), 'First');
    await h.tapText('Create task');
    // The dialog title and button share the text; the button closes it.
    if (find.byType(Dialog).evaluate().isNotEmpty) {
      await h.tap(find.widgetWithText(FilledButton, 'Create task'));
    }
    expect(find.byType(TaskCard), findsOneWidget);
    final Task task = (await h.run(h.tasks.getByProject(p.id))).single;
    final List<int> columns = await h.columnIds(p.id);

    await h.tapTip('Move MA-1');
    await h.tapText('Move to In Progress');
    expect((await h.get(task.id)).columnId, columns[1]);

    final legacy.Offset from = t.getCenter(find.text('First'));
    final legacy.Offset to =
        t.getCenter(find.text('Done')) + const Offset(0, 300);
    final TestGesture g = await t.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    await g.moveBy(const Offset(20, 20));
    await t.pump();
    await g.moveTo(to);
    await t.pump();
    await g.up();
    await h.settle();
    expect((await h.get(task.id)).columnId, columns[3]);
    expect((await h.get(task.id)).resolvedAt, isNotNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('drag reorders within a column', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    for (final n in ['one', 'two', 'three']) {
      await h.task(p, n);
    }
    await h.start();
    final TestGesture g = await t.startGesture(
      t.getCenter(find.text('three')),
      kind: PointerDeviceKind.mouse,
    );
    await g.moveBy(const Offset(10, -10));
    await t.pump();
    await g.moveTo(t.getTopLeft(find.text('APP-1')) + const Offset(20, 2));
    await t.pump();
    await g.up();
    await h.settle();
    final Iterable<String> order = (await h.run(h.tasks.getByProject(p)))
        .map((t) => t.title);
    expect(order, ['three', 'one', 'two']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('phone: long press drags to the next page', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'one');
    await h.start(size: phone);
    final TestGesture g = await t.startGesture(t.getCenter(find.text('one')));
    await t.pump(const Duration(milliseconds: 600));
    await g.moveBy(const Offset(10, 0));
    await t.pump();
    await g.moveTo(const Offset(380, 500));
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.moveTo(const Offset(200, 500));
    await t.pump(const Duration(milliseconds: 400));
    await g.moveBy(const Offset(0, 5));
    await t.pump();
    await g.up();
    await h.settle();
    expect((await h.get(id)).columnId, (await h.columnIds(p))[1]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  group('task details', () {
    testWidgets('edit, describe, comment, subtask, link, delete', (t) async {
      final h = Harness(t);
      final int p = await h.project();
      final int id = await h.task(p, 'Main');
      final int other = await h.task(p, 'Other');
      await h.start();
      await h.tapText('Main');
      expect(find.byTooltip('Close task'), findsOneWidget);
      // Side panel: the board is still there.
      expect(find.text('In Review'), findsOneWidget);

      final Finder title = find.widgetWithText(TextField, 'Title');
      await t.enterText(title, 'Renamed');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await h.settle();
      expect((await h.get(id)).title, 'Renamed');

      await h.tapText('Medium');
      await h.tapText('Highest');
      expect((await h.get(id)).priority, TaskPriority.highest);

      await h.tapText('Add a description');
      final QuillEditor editor = t.widget<QuillEditor>(
        find.byType(QuillEditor),
      );
      editor.controller.document.insert(0, 'Some text');
      await h.tapText('Save');
      expect((await h.get(id)).descriptionText, 'Some text');

      await t.enterText(
        find.widgetWithText(TextField, 'Add a subtask'),
        'Child',
      );
      await t.testTextInput.receiveAction(TextInputAction.done);
      await h.settle();
      await h.tap(find.byType(Checkbox));
      final Task task = await h.get(id);
      expect((task.subtaskCount, task.subtaskDoneCount), (1, 1));

      await h.tapTip('Link a task');
      await h.tapText('This task is blocked by…');
      await h.tap(find.widgetWithText(ListTile, 'Other'));
      final (TaskLink link, _) = (await h.run(h.tasks.getLinks(id))).single;
      expect((link.sourceId, link.targetId), (other, id));

      await h.tapText('Add a comment');
      t
          .widgetList<QuillEditor>(find.byType(QuillEditor))
          .last
          .controller
          .document
          .insert(0, 'Nice');
      await h.tap(find.widgetWithText(FilledButton, 'Add comment'));
      expect((await h.run(h.tasks.getComments(id))).single.bodyText, 'Nice');
      await h.tapText('History');
      expect(find.text('Title: Main → Renamed'), findsOneWidget);

      await h.tapTip('More actions');
      await h.tapText('Delete task');
      await h.tapText('Delete');
      expect(await h.run(h.tasks.getById(id)), isNull);
      expect(find.byTooltip('Close task'), findsNothing);
      await h.tapText('Undo');
      expect((await h.get(id)).title, 'Renamed');
      expect((await h.run(h.tasks.getComments(id))).single.bodyText, 'Nice');
    });

    testWidgets('unsaved text is guarded and survives resizing', (t) async {
      final h = Harness(t);
      final int p = await h.project();
      await h.task(p, 'Main');
      await h.start();
      await h.tapText('Main');
      await h.tapText('Add a description');
      t
          .widget<QuillEditor>(find.byType(QuillEditor))
          .controller
          .document
          .insert(0, 'draft');
      await h.resize(phone);
      await h.resize(tablet);
      await h.resize(desktop);
      String text() => t
          .widget<QuillEditor>(find.byType(QuillEditor))
          .controller
          .document
          .toPlainText();
      expect(text(), 'draft\n');
      await h.tapTip('Close task');
      expect(find.text('Discard your changes?'), findsOneWidget);
      await h.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')),
      );
      expect(text(), 'draft\n');
      await h.tapTip('Close task');
      await h.tapText('Discard');
      expect(find.byTooltip('Close task'), findsNothing);
    });

    testWidgets('a field being typed in is saved on close', (t) async {
      final h = Harness(t);
      final int p = await h.project();
      final int id = await h.task(p, 'Main');
      await h.start(size: phone);
      await h.tapText('Main');
      await t.enterText(find.widgetWithText(TextField, 'Title'), 'Typed');
      await h.tapTip('Close task');
      expect((await h.get(id)).title, 'Typed');
    });

    testWidgets('Quill follows the dark theme; bad text is shown', (t) async {
      final h = Harness(t);
      final int p = await h.project();
      final int id = await h.task(p, 'Main');
      await h.tasks.edit(id, (d) => d.copyWith(description: 'not json'));
      await h.settings.setTheme(ThemePreference.dark);
      await h.start();
      await h.tapText('Main');
      final legacy.Element context = t.element(find.byType(QuillEditor));
      expect(legacy.Theme.of(context).brightness, Brightness.dark);
      expect(
        legacy.Theme.of(context).textTheme.bodyMedium?.fontFamily,
        'Poppins',
      );
      expect(
        t
            .widget<QuillEditor>(find.byType(QuillEditor))
            .controller
            .document
            .toPlainText(),
        'not json\n',
      );
    });
  });

  testWidgets('create dialog: Tab, Escape and Ctrl+Enter', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.start();
    await h.tapText('Create');
    await h.key(LogicalKeyboardKey.escape);
    expect(find.byType(Dialog), findsNothing);

    await h.tapText('Create');
    await t.enterText(find.widgetWithText(TextField, 'Title'), 'By keyboard');
    await h.key(LogicalKeyboardKey.escape);
    expect(find.text('Discard this task?'), findsOneWidget);
    await h.tap(find.text('Cancel').last);

    // Tab must not get stuck in the description.
    final QuillEditor editor = t.widget(find.byType(QuillEditor));
    editor.focusNode.requestFocus();
    await h.settle();
    expect(editor.focusNode.hasFocus, isTrue);
    await h.key(LogicalKeyboardKey.tab);
    expect(editor.focusNode.hasFocus, isFalse);
    expect(editor.controller.document.toPlainText(), '\n');

    editor.focusNode.requestFocus();
    await h.settle();
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await h.key(LogicalKeyboardKey.enter);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await h.settle();
    expect(find.byType(Dialog), findsNothing);
    expect((await h.run(h.tasks.getByProject(p))).single.title, 'By keyboard');
  });

  testWidgets('a failed load says so and can be tried again', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    await h.run(h.db.customStatement('ALTER TABLE tasks RENAME TO gone'));
    await h.start();
    // Reminders could not be read either; that is reported, not fatal.
    expect(t.takeException(), isNotNull);
    expect(find.text('This could not be loaded'), findsOneWidget);
    await h.run(h.db.customStatement('ALTER TABLE gone RENAME TO tasks'));
    await h.tapText('Try again');
    expect(find.byType(TaskCard), findsOneWidget);
    expect((await h.get(id)).title, 'Main');
  });

  testWidgets('sprint lifecycle', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Plan me');
    await h.start();
    await h.tapText('Backlog');
    await h.tapText('Create sprint');
    // An empty sprint cannot be started.
    await h.tapText('Start');
    expect(find.byType(Dialog), findsNothing);
    expect(find.byTooltip('Add tasks to this sprint first'), findsOneWidget);
    await h.tapTip('Move APP-1');
    await h.tapText('Move to Sprint 1');
    await h.tapText('Start');
    await h.tap(find.widgetWithText(FilledButton, 'Start sprint'));
    Sprint sprint = (await h.run(h.sprints.getByProject(p))).single;
    expect(sprint.state, SprintState.active);
    expect((await h.get(id)).sprintId, sprint.id);
    await h.tapText('Board');
    expect(find.text('14 days left'), findsOneWidget);
    expect(find.text('Plan me'), findsOneWidget);
    await h.tapText('Backlog');
    await h.tapText('Complete');
    await h.tapText('Complete sprint');
    sprint = (await h.run(h.sprints.getByProject(p))).single;
    expect(sprint.state, SprintState.completed);
    expect((await h.get(id)).sprintId, isNull);
  });

  for (final view in ['Board', 'Backlog']) {
    testWidgets('quick add stays open for the next task: $view', (t) async {
      final h = Harness(t);
      final int p = await h.project();
      await h.task(p, 'Existing');
      await h.start();
      await h.tapText(view);
      await t.tap(find.text('Add task').first);
      await t.pumpAndSettle();
      for (final title in ['One', 'Two', 'Three']) {
        // Types into whatever has the focus, as a real keyboard does.
        t.testTextInput.enterText(title);
        await t.testTextInput.receiveAction(TextInputAction.done);
        await h.settle();
        expect(find.text(title), findsOneWidget);
      }
      expect(find.text('What needs to be done?'), findsOneWidget);
    });
  }

  testWidgets('home shows due and recent work and opens a task', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int late = await h.task(p, 'Late one');
    final int far = await h.task(p, 'Far away');
    await h.tasks.edit(late, (d) => d.copyWith(dueDate: DateTime(2020)));
    await h.tasks.edit(far, (d) => d.copyWith(dueDate: DateTime(2100)));
    final int done = await h.task(p, 'Finished');
    final List<BoardColumn> columns = await h.run(h.projects.getColumns(p));
    await h.tasks.move(done, columnId: columns.last.id);
    final int old = await h.projects.create(name: 'Old', key: 'OLD');
    await h.task(old, 'Archived work');
    await h.projects.setArchived(old, true);

    await h.start(home: true);
    expect(find.textContaining('1 task overdue'), findsOneWidget);
    expect(find.text('Late one'), findsNWidgets(2));
    expect(find.text('Far away'), findsOneWidget);
    expect(find.text('Finished'), findsNothing);
    expect(find.text('Archived work'), findsNothing);
    expect(find.text('1 of 3 tasks done'), findsOneWidget);
    await h.tapText('Far away');
    expect(find.byTooltip('Close task'), findsOneWidget);
  });

  testWidgets('top bar only has what the page needs', (t) async {
    final h = Harness(t);
    await h.project();
    await h.start();
    final Finder switcher = find.byType(ProjectSwitcher);
    // The sidebar already lists the projects.
    expect(switcher, findsNothing);
    expect(find.text('Create'), findsOneWidget);
    await h.tapText('Project settings');
    expect(find.text('Create'), findsNothing);
    await h.key(LogicalKeyboardKey.keyC, character: 'c');
    expect(find.text('Create task'), findsNothing);
    await h.tapTip('Collapse sidebar');
    expect(switcher, findsNothing);
    await h.tap(
      find.descendant(
        of: find.byType(ShellSidebar),
        matching: find.byIcon(Icons.view_kanban_outlined),
      ),
    );
    expect(switcher, findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    for (final Size size in [tablet, phone]) {
      await h.resize(size);
      expect(switcher, findsOneWidget);
    }
  });

  /// Drags with the mouse from [from] to [x], a little at a time.
  Future<void> dragTo(Harness h, Offset from, double x) async {
    final WidgetTester t = h.tester;
    final TestGesture g = await t.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    for (final double part in [0.1, 0.5, 1]) {
      await g.moveTo(Offset(from.dx + (x - from.dx) * part, from.dy));
      await t.pump();
    }
    await g.up();
    await h.settle();
    expectNoError(t, 'dragged from $from to $x');
  }

  testWidgets('sidebar: drag its edge to resize, collapse and open', (t) async {
    final h = Harness(t);
    await h.project();
    await h.start();
    double width() => t.getSize(find.byType(ShellSidebar)).width;
    // Below the button.
    Future<void> drag(double x) => dragTo(h, Offset(width(), 400), x);

    expect(width(), ShellSidebar.normalWidth);
    await drag(300);
    expect(width(), moreOrLessEquals(300));
    final Offset button = t.getCenter(find.byTooltip('Collapse sidebar'));
    expect(button.dx, moreOrLessEquals(300));
    expect(button.dy, 56);

    // The width is remembered while collapsed.
    await h.tapTip('Collapse sidebar');
    expect(width(), ShellSidebar.railWidth);
    await h.tapTip('Expand sidebar');
    expect(width(), moreOrLessEquals(300));

    await drag(900);
    expect(width(), moreOrLessEquals(desktop.width * 0.35));
    await drag(140);
    expect(width(), moreOrLessEquals(desktop.width * 0.12));
    await drag(80);
    expect(width(), ShellSidebar.railWidth);
    await drag(250);
    expect(width(), moreOrLessEquals(250));

    // It keeps its share of the window.
    await h.resize(const Size(1200, 900));
    expect(width(), moreOrLessEquals(250 / desktop.width * 1200));
    // Small windows only have the rail.
    await h.resize(tablet);
    expect(width(), ShellSidebar.railWidth);
    expect(find.byTooltip('Expand sidebar'), findsNothing);
  });

  testWidgets('board columns: drag, limits, kept, reset', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    for (var i = 1; i <= 30; i++) {
      await h.task(p, 'Card $i');
    }
    await h.start();
    Rect column(int i) => t.getRect(find.byType(BoardColumnView).at(i));
    Future<void> drag(double by) {
      final Rect r = column(0);
      return dragTo(h, Offset(r.right + 6, 500), r.right + 6 + by);
    }

    final double room = t.getSize(find.byType(BoardScreen)).width;
    final double normal = column(0).width;
    await drag(80);
    expect(column(0).width, moreOrLessEquals(normal + 80));
    // The next one moves over and is as wide as before.
    expect(column(1).width, moreOrLessEquals(normal));
    expect(column(1).left, moreOrLessEquals(column(0).right + 12));
    expect(column(1).top, column(0).top);
    expect(column(1).bottom, column(0).bottom);

    await h.tapText('Backlog');
    await h.tapText('Board');
    expect(column(0).width, moreOrLessEquals(normal + 80));

    await drag(-600);
    expect(column(0).width, moreOrLessEquals(max(room * 0.15, 200)));
    await drag(1000);
    expect(column(0).width, moreOrLessEquals(room * 0.8));

    final edge = Offset(column(0).right + 6, 500);
    await t.tapAt(edge);
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(edge);
    await h.settle();
    expect(column(0).width, moreOrLessEquals(normal));
  });

  testWidgets('task panel and list of settings: drag to resize', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.start();
    await h.tapText('Main');
    Rect panel() => t.getRect(find.byType(TaskDetailScreen));
    for (final (double to, double share) in [
      (100, 0.85),
      (1300, 0.30),
      (720, 0.50),
    ]) {
      await dragTo(h, Offset(panel().left + 4, 500), to + 4);
      expect(panel().width, moreOrLessEquals(desktop.width * share));
      expect(panel().right, desktop.width);
    }
    // The smallest one, in the smallest window that has one.
    await dragTo(h, Offset(panel().left + 4, 500), 1300);
    await h.resize(const Size(600, 900));
    expectNoError(t, 'small panel');
    expect(panel().width, 360);

    await h.resize(desktop);
    await h.tapTip('Close task');
    await h.tapText('Project settings');
    final Finder page = find.byType(SectionPage);
    double edge() => t
        .getCenter(
          find.descendant(of: page, matching: find.byType(ResizeHandle)),
        )
        .dx;
    final Rect r = t.getRect(page);
    expect(edge() - r.left, 220);
    await dragTo(h, Offset(edge(), 500), 1400);
    expect(edge() - r.left, moreOrLessEquals(r.width * 0.4));
    await dragTo(h, Offset(edge(), 500), r.left);
    expect(edge() - r.left, moreOrLessEquals(r.width * 0.15));
  });

  testWidgets('many projects: recent ones, all in order, search', (t) async {
    final h = Harness(t);
    final ids = <int>[
      for (var i = 1; i <= 30; i++)
        await h.project(
          name: 'Project $i',
          key:
              'P${String.fromCharCodes([64 + (i + 25) ~/ 26, 65 + (i - 1) % 26])}',
        ),
    ];
    await h.task(ids[4], 'Only task');
    await h.start(home: true);
    expect(find.text('Projects (30)'), findsOneWidget);
    expect(find.byType(ProjectTile), findsNWidgets(30));
    // Last opened, last worked on, then by name with 2 before 10.
    expect(
      t
          .widgetList<ProjectTile>(find.byType(ProjectTile))
          .take(5)
          .map((w) => w.project.name),
      ['Project 30', 'Project 5', 'Project 1', 'Project 2', 'Project 3'],
    );
    expect(find.text('Recent projects'), findsOneWidget);
    final Finder sidebar = find.byType(ShellSidebar);
    expect(
      find.descendant(of: sidebar, matching: find.textContaining('Project ')),
      findsNWidgets(6),
    );
    await t.enterText(find.byType(TextField), 'project 12');
    await h.settle();
    expect(find.byType(ProjectTile), findsOneWidget);
    await h.tap(find.byType(ProjectTile));
    // The open project is listed, although it is not a recent one.
    expect(
      find.descendant(of: sidebar, matching: find.text('Project 12')),
      findsOneWidget,
    );
    await h.tapText('All projects (30)');
    expect(find.byType(ProjectTile), findsNWidgets(30));
  });

  testWidgets('bare tasks: summary says what to plan', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    for (var i = 1; i <= 30; i++) {
      await h.task(p, 'Card $i');
    }
    await h.start();
    await h.tapText('Summary');
    expect(find.text('By type'), findsNothing);
    expect(find.text('Open tasks by priority'), findsNothing);
    final Finder plan = find.widgetWithText(Panel, 'Open tasks without');
    expect(
      find.descendant(of: plan, matching: find.text('30')),
      findsNWidgets(3),
    );
    // Neighbours are equally high and fill the page to its edges.
    final List<Rect> panels = [
      for (final e in find.byType(Panel).evaluate())
        t.getRect(find.byWidget(e.widget)),
    ];
    expect(panels, hasLength(3));
    for (final r in panels) {
      expect(r.top, panels.first.top);
      expect(r.bottom, moreOrLessEquals(panels.first.bottom));
    }
    expect(panels.last.right, moreOrLessEquals(desktop.width - 16));
    expect(find.text('APP-1 to APP-30'), findsOneWidget);
    expect(find.text('APP-7 Card 7'), findsNothing);
    await h.tapText('APP-1 to APP-30');
    expect(find.text('APP-7 Card 7'), findsOneWidget);
    await h.run(h.tasks.edit(1, (d) => d.copyWith(dueDate: DateTime(2100))));
    await h.tapText('Due date');
    expect(find.text('Missing (1)'), findsOneWidget);
    expect(find.text('Card 30'), findsOneWidget);
  });

  testWidgets('a change in one bloc reaches the others', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int m = await h.members.create(name: 'Sam', projectIds: {p});
    final int l = await h.projects.addLabel(p, name: 'ui');
    final int id = await h.task(p, 'Main');
    await h.tasks.edit(id, (d) => d.copyWith(assigneeId: m, labelIds: [l]));
    await h.start();
    final legacy.Element context = t.element(find.text('Main'));
    final TaskBloc tasks = context.read<TaskBloc>();
    final MemberBloc members = context.read<MemberBloc>();
    final ProjectBloc projects = context.read<ProjectBloc>();
    expect(tasks.state.byId(id)?.assignee?.name, 'Sam');

    members.add(MemberSaved(-1, id: m, name: 'Kim'));
    await h.settle();
    expect(tasks.state.byId(id)?.assignee?.name, 'Kim');
    projects.add(ProjectLabelDeleted(-2, l));
    await h.settle();
    expect(tasks.state.byId(id)?.labels, isEmpty);
    projects.add(
      ProjectSaved(
        -3,
        id: p,
        name: 'New',
        key: 'NEW',
        description: '',
        color: 0,
      ),
    );
    await h.settle();
    expect(tasks.state.byId(id)?.key, 'NEW-1');
    expect((await h.run(h.settings.get())).lastProjectId, p);
  });

  testWidgets('shortcuts work, but not while typing', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.start();
    await h.key(LogicalKeyboardKey.digit4, character: '4');
    expect(find.text('Updated'), findsOneWidget);
    await h.key(LogicalKeyboardKey.keyC, character: 'c');
    expect(find.byType(Dialog), findsOneWidget);
    await h.key(LogicalKeyboardKey.digit2, character: '2');
    await h.tapText('Cancel');
    expect(find.text('Updated'), findsOneWidget);
    await h.key(LogicalKeyboardKey.slash, character: '/');
    expect(find.text('Find any task'), findsOneWidget);
    await h.key(LogicalKeyboardKey.digit2, character: '2');
    expect(find.text('In Review'), findsNothing);
    await t.enterText(find.byType(TextField), 'app-1');
    await h.settle();
    await h.tapText('Main');
    expect(find.byTooltip('Close task'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await h.key(LogicalKeyboardKey.escape);
    expect(find.byTooltip('Close task'), findsNothing);
  });

  testWidgets('reminders follow the data; a tap opens the task', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    final int done = (await h.columnIds(p)).last;
    await h.start();
    final DateTime at = DateTime.now().add(const Duration(days: 2));
    final TaskBloc bloc = t.element(find.text('Main')).read<TaskBloc>();
    bloc.add(TaskEdited(-1, id, (d) => d.copyWith(reminderAt: at)));
    await h.settle();
    expect(h.notifications.scheduled.keys, [id]);
    bloc.add(TaskMoved(-2, id, columnId: done));
    await h.settle();
    expect(h.notifications.scheduled, isEmpty);
    h.notifications.taps.add((projectId: p, taskId: id));
    await h.settle();
    expect(find.byTooltip('Close task'), findsOneWidget);
  });

  testWidgets('backup export and import from settings', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.start();
    await h.tapText('App settings');
    await h.tapText('Backup');
    await h.tap(find.widgetWithText(OutlinedButton, 'Export'));
    expect(h.files.saved, contains('Main'));
    await h.run(h.projects.remove(p));
    await h.settle();
    h.files.toOpen = 'garbage';
    await h.tap(find.widgetWithText(OutlinedButton, 'Import'));
    await h.tap(find.widgetWithText(FilledButton, 'Replace all data'));
    expect(find.text('This file is not a backup'), findsOneWidget);
    h.files.toOpen = h.files.saved;
    await h.tap(find.widgetWithText(OutlinedButton, 'Import'));
    await h.tap(find.widgetWithText(FilledButton, 'Replace all data'));
    expect(find.text('Mobile App'), findsWidgets);
    expect((await h.run(h.tasks.getByProject(p))).single.title, 'Main');
  });

  for (final (name, size, scale) in [
    ('desktop', desktop, 1.0),
    ('tablet', tablet, 1.0),
    ('phone', phone, 1.0),
    ('phone, large text', phone, 1.5),
    ('small phone', const Size(320, 568), 1.0),
  ]) {
    for (final ThemePreference theme in [
      ThemePreference.light,
      ThemePreference.dark,
    ]) {
      testWidgets('all views fit: $name ${theme.name}', (t) async {
        final h = Harness(t);
        final int p = await h.project(name: 'A project with quite a long name');
        final int m = await h.members.create(
          name: 'Alexandra Longname',
          email: 'alexandra.longname@a-very-long-company-name.example',
          jobTitle: 'Principal designer of everything',
          projectIds: {p},
          me: true,
        );
        final int l = await h.projects.addLabel(p, name: 'a rather long label');
        final int epic = await h.task(
          p,
          'Epic with a name',
          type: TaskType.epic,
        );
        final int s = await h.sprints.create(p);
        final int id = await h.task(
          p,
          'Task title that is long ' * 5,
          parent: epic,
        );
        await h.task(p, 'sub', type: TaskType.subtask, parent: id);
        await h.tasks.edit(
          id,
          (d) => d.copyWith(
            assigneeId: m,
            labelIds: [l],
            storyPoints: 100,
            dueDate: DateTime(2020),
            description: delta,
          ),
        );
        await h.task(p, 'In sprint', sprint: s);
        await h.tasks.addChecklistItem(id, 'Something that must be true ' * 4);
        final String key = (await h.tasks.getById(id))!.key;
        await h.propose('A long summary of what is suggested ' * 4, [
          {'action': 'create', 'title': 'Suggested task ' * 6},
          {'action': 'edit', 'task': key, 'title': 'Another title ' * 5},
        ]);
        await h.settings.setTheme(theme);
        await h.start(size: size, textScale: scale, home: true);
        expectNoError(t, 'home');
        await h.tap(find.text('A project with quite a long name').last);
        for (final view in ['Summary', 'Backlog', 'List', 'Board']) {
          if (size == tablet) {
            await h.tapTip(view);
          } else {
            await h.tap(find.text(view));
          }
          expectNoError(t, view);
        }
        await h.tap(
          find.byTooltip('Create task').evaluate().isEmpty
              ? find.text('Create')
              : find.byTooltip('Create task'),
        );
        expectNoError(t, 'create');
        await h.tapText('Cancel');
        await h.tap(find.textContaining('Task title that is long'));
        expect(find.byTooltip('Close task'), findsOneWidget);
        await h.tapText('History');
        expectNoError(t, 'details');
        await h.tapTip('Close task');
        await h.tap(find.text('Review'));
        expect(find.text('Accept 2 changes'), findsOneWidget);
        expectNoError(t, 'suggestions');
        final GoRouter router = GoRouter.of(
          t.element(find.text('Accept 2 changes')),
        );
        for (final String path in _settingsPaths(p)) {
          router.go(path);
          await h.settle();
          expectNoError(t, path);
        }
      });
    }
  }

  testWidgets('suggestions: ghosts, choose, accept, undo', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    final List<int> columns = [
      for (final c in await h.projects.getColumns(p)) c.id,
    ];
    await h.propose('Plan the login', [
      {'action': 'create', 'ref': 'login', 'title': 'Build login'},
      {
        'action': 'create',
        'title': 'Login form',
        'type': 'subtask',
        'parent': 'login',
      },
      {'action': 'edit', 'task': 'APP-1', 'status': 'In Progress'},
    ]);
    await h.start();
    // Ghosts show where things would go; nothing has changed.
    expect(find.byType(GhostCard), findsNWidgets(3));
    expect(find.text('APP-1 moves here'), findsOneWidget);
    expect(find.byTooltip('Change suggested'), findsOneWidget);
    expect((await h.get(id)).columnId, columns.first);

    await h.tapText('Review');
    // Without the task its subtask cannot be made either.
    await h.tap(find.byType(Checkbox));
    await h.tapText('Accept 1 of 3');
    expect((await h.get(id)).columnId, columns[1]);
    expect(await h.run(h.tasks.getByProject(p)), hasLength(1));
    expect(find.text('Accepted 1 of 3'), findsOneWidget);
    await h.tapText('Undo all');
    expect((await h.get(id)).columnId, columns.first);
    expect(find.text('Undone'), findsOneWidget);
  });

  testWidgets('what an agent changes shows at once', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    final int doomed = await h.task(p, 'Doomed');
    await h.start();
    final AgentBloc bloc = t.element(find.text('Main').first).read();
    Future<void> agent(String tool, Map<String, dynamic> args) async {
      await h.run(h.agent.call(tool, {'agent': 'Claude', ...args}));
      bloc.add(const AgentWrote());
      await h.settle();
      await h.run(h.tasks.getByProject(p));
      await h.settle();
      expect(t.takeException(), isNull);
    }

    await agent('create_task', {'project': 'APP', 'title': 'By agent'});
    expect(find.text('By agent'), findsOneWidget);
    await agent('create_column', {
      'project': 'APP',
      'name': 'Blocked',
      'means': 'inProgress',
    });
    expect(find.textContaining('Blocked', findRichText: true), findsWidgets);

    await h.tapText('Doomed');
    await agent('add_comment', {'task': 'APP-2', 'text': 'Looks **fine**'});
    expect(
      find.textContaining('Looks fine', findRichText: true),
      findsOneWidget,
    );
    await agent('update_task', {'task': 'APP-2', 'title': 'Renamed'});
    expect(find.text('Renamed'), findsWidgets);
    await agent('delete_task', {'task': 'APP-2'});
    expect(await h.run(h.tasks.getById(doomed)), isNull);
    expect(find.text('Renamed'), findsNothing);

    await agent('delete_project', {
      'project': 'APP',
      'confirm_name': 'Mobile App',
    });
    expect(find.text('Main'), findsNothing);
  });

  testWidgets('an agent does not disturb what is being typed', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.start();
    await h.tapText('Main');
    await h.tapText('Add a description');
    final QuillController text = t
        .widget<QuillEditor>(find.byType(QuillEditor))
        .controller;
    text.replaceText(0, 0, 'Half a sentence', null);
    await t.pump();
    final AgentBloc bloc = t.element(find.byType(QuillEditor)).read();
    await h.run(
      h.agent.call('update_task', {
        'agent': 'Claude',
        'task': 'APP-1',
        'priority': 'high',
        'status': 'In Progress',
      }),
    );
    bloc.add(const AgentWrote());
    await h.settle();
    await h.run(h.tasks.getByProject(p));
    await h.settle();
    expect(find.text('High'), findsWidgets);
    expect(
      t
          .widget<QuillEditor>(find.byType(QuillEditor))
          .controller
          .document
          .toPlainText(),
      'Half a sentence\n',
    );
  });

  testWidgets('a title that was only clicked does not undo a rename', (
    t,
  ) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    await h.start();
    await h.tapText('Main');
    await h.tap(find.widgetWithText(TextField, 'Main'));
    final AgentBloc bloc = t.element(find.text('Add a description')).read();
    await h.run(
      h.agent.call('update_task', {
        'agent': 'Claude',
        'task': 'APP-1',
        'title': 'Renamed',
      }),
    );
    bloc.add(const AgentWrote());
    await h.settle();
    await h.run(h.tasks.getByProject(p));
    await h.settle();
    expect(find.widgetWithText(TextField, 'Renamed'), findsOneWidget);
    await h.tapTip('Close task');
    expect((await h.get(id)).title, 'Renamed');
  });

  testWidgets('a suggestion that arrives is announced', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.start();
    final ProposalBloc bloc = t.element(find.text('Main')).read();
    await h.run(
      h.propose('More', [
        {'action': 'create', 'title': 'New one'},
      ]),
    );
    bloc.add(const ProposalRefreshed());
    await t.pump();
    await h.run(h.tasks.getByProject(p));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Claude suggests 1 change'), findsOneWidget);
    await h.settle();
    await h.tapText('Suggestions');
    await h.tapText('Reject');
    expect(find.text('Rejected'), findsOneWidget);
    expect(await h.run(h.tasks.getByProject(p)), hasLength(1));
  });

  testWidgets('checklist with proof holds back Done; undo by keys', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    final List<int> columns = [
      for (final c in await h.projects.getColumns(p)) c.id,
    ];
    await h.start();
    await h.tapText('Main');
    final Finder add = find.widgetWithText(
      TextField,
      'What must be true, like "Tests pass"',
    );
    await t.ensureVisible(add);
    await t.enterText(add, 'Tests pass');
    await h.tapTip('Add to checklist');
    expect(find.text('0 of 1 done'), findsOneWidget);
    final TaskBloc bloc = t.element(find.text('0 of 1 done')).read();
    bloc.add(TaskMoved(-1, id, columnId: columns.last));
    await h.settle();
    expect((await h.get(id)).columnId, columns.first);

    await h.tapTip('Options for "Tests pass"');
    await h.tapText('Add proof');
    await t.enterText(
      find.widgetWithText(TextField, 'Result, note or link'),
      '59 passed',
    );
    await h.tapText('Save');
    expect(find.text('59 passed'), findsOneWidget);
    await h.tap(find.byType(Checkbox));
    expect(find.text('1 of 1 done'), findsOneWidget);
    bloc.add(TaskMoved(-2, id, columnId: columns.last));
    await h.settle();
    expect((await h.get(id)).columnId, columns.last);

    FocusManager.instance.primaryFocus?.unfocus();
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await h.settle();
    expect((await h.get(id)).columnId, columns.first);
  });

  for (final double width in [1470, 1920, 2560]) {
    testWidgets('full screen: no empty sides at $width', (t) async {
      final h = Harness(t);
      final int p = await h.project();
      await h.projects.create(name: 'Second', key: 'SEC');
      final int id = await h.task(p, 'Main');
      await h.tasks.edit(id, (d) => d.copyWith(dueDate: DateTime(2020)));
      await h.members.create(name: 'Sam', projectIds: {p});
      await h.projects.addLabel(p, name: 'ui');
      await h.propose('Plan', [
        {'action': 'create', 'title': 'New one'},
      ]);
      await h.start(size: Size(width, 956));
      final GoRouter router = GoRouter.of(t.element(find.text('Main')));
      for (final String path in [
        RoutePath.projects,
        for (final v in ProjectView.values) RoutePath.view(p, v),
        RoutePath.proposals,
        ..._settingsPaths(p),
      ]) {
        router.go(path);
        await h.settle();
        expectNoError(t, path);
        // Everything painted right of the sidebar and below the top bar.
        double left = double.infinity;
        double right = 0;
        for (final Element e
            in find
                .byWidgetPredicate(
                  (w) =>
                      w is Material && w.type != MaterialType.transparency ||
                      w is DecoratedBox ||
                      w is IconButton ||
                      w is Text,
                )
                .evaluate()) {
          final box = e.renderObject! as RenderBox;
          final Rect r = box.localToGlobal(Offset.zero) & box.size;
          if (r.top < 64 || r.left < 232 || r.height > 850) continue;
          left = min(left, r.left);
          right = max(right, r.right);
        }
        expect(left, lessThan(280), reason: path);
        expect(right, greaterThan(width - 48), reason: path);
      }
    });
  }

  testWidgets('arrows turn while their menu is open', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.start();
    await h.tapText('Main');
    Future<void> check(Finder button) async {
      double turns() => t
          .widget<AnimatedRotation>(
            find.descendant(
              of: button,
              matching: find.byType(AnimatedRotation),
            ),
          )
          .turns;
      expect(turns(), 0);
      await h.tap(button);
      expect(turns(), 0.5);
      await t.tapAt(const Offset(700, 890));
      await h.settle();
      expect(turns(), 0);
    }

    await check(find.byType(SelectField<TaskPriority>));
    await h.tapTip('Close task');
    await h.tapTip('Collapse sidebar');
    await check(find.byType(ProjectSwitcher));
  });

  testWidgets('a tap on a dropdown stays inside its box', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.members.create(name: 'Asha', projectIds: {p}, me: true);
    await h.members.create(name: 'Ben', projectIds: {p});
    await h.start(home: true);
    for (final String path in [
      RoutePath.appSettings(AppSection.profile),
      RoutePath.projectSettings(p, ProjectSection.people),
    ]) {
      GoRouter.of(t.element(find.byType(ShellSidebar))).go(path);
      await h.settle();
      final Finder field = find.byWidgetPredicate((w) => w is SelectField);
      expect(field, findsWidgets);
      final Finder ink = find.descendant(
        of: field.first,
        matching: find.byType(InkWell),
      );
      expect(t.widget<InkWell>(ink.first).borderRadius, isNotNull);
      // The outline is as large as what can be tapped.
      final Finder outline = find.descendant(
        of: field.first,
        matching: find.byWidgetPredicate(
          (w) => '${w.runtimeType}' == '_BorderContainer',
        ),
      );
      expect(t.getRect(outline), t.getRect(ink.first));
    }
  });

  testWidgets('phone: a move offers undo', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    await h.start(size: phone);
    final int from = (await h.get(id)).columnId;
    await h.tapTip('Move APP-1');
    await t.tap(find.text('Move to In Progress'));
    await t.pump();
    await h.run(h.tasks.getById(id));
    await t.pump(const Duration(milliseconds: 500));
    expect((await h.get(id)).columnId, isNot(from));
    await h.tapText('Undo');
    expect((await h.get(id)).columnId, from);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('1000 tasks stay usable', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.db.transaction(() async {
      for (var i = 0; i < 1000; i++) {
        await h.task(p, 'Task $i');
      }
    });
    await h.start();
    expect(find.byType(TaskCard).evaluate().length, lessThan(40));
    await h.tapText('List');
    expect(find.text('APP-1000'), findsOneWidget);
  });

  testWidgets('an open task lies over the board, which keeps its size', (
    t,
  ) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.task(p, 'Main');
    await h.task(p, 'Second');
    await h.start();
    final Rect before = t.getRect(find.byType(BoardScreen));
    await h.tapText('Main');
    final Rect panel = t.getRect(find.byType(TaskDetailScreen));
    expect(t.getRect(find.byType(BoardScreen)), before);
    expect(panel.right, desktop.width);
    expect(panel.width, inInclusiveRange(560, 640));
    // Another card opens in its place.
    await h.tap(
      find.descendant(
        of: find.byType(BoardScreen),
        matching: find.text('Second'),
      ),
    );
    expect(find.widgetWithText(TextField, 'Second'), findsOneWidget);
    // Beside the cards it closes.
    await t.tapAt(Offset(before.left + 300, before.bottom - 4));
    await h.settle();
    expect(find.byType(TaskDetailScreen), findsNothing);
  });

  testWidgets('people: profile, a colleague, a role and leaving', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int id = await h.task(p, 'Main');
    await h.start();
    await h.tapTip('Set up your profile');
    await t.enterText(find.widgetWithText(TextField, 'Name'), 'Yuba Raj');
    await h.settle();
    await h.tapText('This is me');
    expect(find.byTooltip('Your profile'), findsOneWidget);

    await h.tapText('Project settings');
    await h.tapText('People');
    expect(find.text('Yuba Raj'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    await h.tapText('Add people');
    await h.tapText('New person');
    await t.enterText(find.widgetWithText(TextField, 'Name').last, 'Sam');
    await t.enterText(
      find.widgetWithText(TextField, 'Email (optional)'),
      'nonsense',
    );
    await h.tapText('Add person');
    expect(find.text('This is not an email address'), findsOneWidget);
    await t.enterText(
      find.widgetWithText(TextField, 'Email (optional)'),
      'sam@example.com',
    );
    await h.tapText('Add person');
    expect(find.text('sam@example.com'), findsOneWidget);
    final Member sam = (await h.run(h.members.getAll()))
        .firstWhere((m) => m.name == 'Sam');
    await h.run(h.tasks.edit(id, (d) => d.copyWith(assigneeId: sam.id)));

    await h.tapText('Board columns');
    await h.tapText('People');
    // Their open work is handed over when they leave the project.
    await h.tapTip('Remove Sam from the project');
    await h.tapText('Nobody for now');
    await h.tap(find.text('Yuba Raj').last);
    await h.tapText('Remove from project');
    expect((await h.get(id)).assignee?.name, 'Yuba Raj');
    // The only admin cannot go.
    await h.tapTip('Remove Yuba Raj from the project');
    await h.tapText('Remove from project');
    expect(find.textContaining('would have no admin'), findsOneWidget);
  });

  testWidgets('labels: made, described, merged inside the project', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    final int ui = await h.projects.addLabel(p, name: 'ui');
    final int id = await h.task(p, 'Main');
    await h.tasks.edit(id, (d) => d.copyWith(labelIds: [ui]));
    await h.start();
    await h.tapText('Project settings');
    await h.tapText('Labels');
    await h.tapText('New label');
    await t.enterText(find.widgetWithText(TextField, 'Label name'), 'design');
    await t.enterText(
      find.widgetWithText(TextField, 'When to use it (optional)'),
      'Looks\nand feel',
    );
    await h.tapText('Add label');
    expect(find.text('Looks\nand feel'), findsOneWidget);
    expect(find.text('Not used'), findsOneWidget);
    await h.tapTip('Options for ui');
    await h.tapText('Merge into another');
    await h.tapText('Merge');
    expect((await h.get(id)).labels.map((l) => l.name), ['design']);
    await h.tapText('1 task');
    expect(find.text('Main'), findsOneWidget);
    expect(find.text('Label (1)'), findsOneWidget);
  });

  testWidgets('phone: the open settings page is in sight above', (t) async {
    final h = Harness(t);
    await h.project();
    await h.start(size: phone, home: true);
    GoRouter.of(t.element(find.byType(HomeScreen)))
        .go(RoutePath.appSettings(AppSection.backup));
    await h.settle();
    final Rect tab = t.getRect(find.widgetWithText(ChoiceChip, 'Backup'));
    expect(tab.left, greaterThanOrEqualTo(0));
    expect(tab.right, lessThanOrEqualTo(phone.width));
  });

  testWidgets('project details: many lines, guarded, saved', (t) async {
    final h = Harness(t);
    final int p = await h.project();
    await h.start();
    await h.tapText('Project settings');
    await t.enterText(
      find.widgetWithText(TextField, 'Description'),
      'One\nTwo\nThree',
    );
    await h.settle();
    await h.tapText('Board');
    expect(find.text('Discard your changes?'), findsOneWidget);
    await h.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')),
    );
    await h.tapText('Save changes');
    expect(
      (await h.run(h.projects.getProjects())).single.description,
      'One\nTwo\nThree',
    );
    // Another project opens on the same page.
    final int other = await h.run(h.projects.create(name: 'B', key: 'BB'));
    expect(
      RouteLocation(
        Uri.parse(RoutePath.projectSettings(p, ProjectSection.labels)),
      ).inProject(other),
      RoutePath.projectSettings(other, ProjectSection.labels),
    );
  });

  testWidgets('highlights reach past the text, menus line up', (t) async {
    // The test font is far wider than the real one.
    await t.runAsync(() async {
      final poppins = FontLoader('Poppins');
      for (final weight in ['Regular', 'Medium', 'SemiBold']) {
        poppins.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
      }
      await poppins.load();
    });
    final h = Harness(t);
    final int p = await h.project();
    final int sprint = await h.sprints.create(p);
    final int id = await h.task(p, 'Main');
    await h.tasks.edit(
      id,
      (d) => d.copyWith(
        sprintId: sprint,
        dueDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
    );
    await h.start(size: const Size(1280, 860), home: true);
    final Finder lines = find.byType(PressLine);
    expect(lines, findsWidgets);
    final Rect line = t.getRect(lines.first);
    final Rect title = t.getRect(find.text('Needs attention'));
    expect(line.left, title.left - 8);

    GoRouter.of(t.element(find.byType(HomeScreen)))
        .go(RoutePath.view(p, ProjectView.backlog));
    await h.settle();
    final List<double> menus = [
      for (final e in find.byType(MoreMenu).evaluate())
        t.getCenter(find.byWidget(e.widget)).dx,
    ];
    expect(menus.length, greaterThan(1));
    expect(menus.toSet(), hasLength(1));

    await h.tapText('List');
    final Finder due = find.descendant(
      of: find.byType(TaskTableRow),
      matching: find.textContaining('Overdue'),
    );
    expect(
      t
          .renderObject<RenderParagraph>(
            find.descendant(of: due, matching: find.byType(RichText)),
          )
          .didExceedMaxLines,
      isFalse,
    );
  });

  testWidgets('shortcuts show the keys of this system', (t) async {
    final h = Harness(t);
    await h.project();
    await h.start();
    final bool mac = defaultTargetPlatform == TargetPlatform.macOS;
    // In the sidebar, then also in the list.
    final Finder command = mac
        ? find.byIcon(Icons.keyboard_command_key)
        : find.text('Ctrl');
    expect(command, findsOneWidget);
    await h.tapText('Keyboard shortcuts');
    expect(command, findsNWidgets(4));
    expect(find.text('Ctrl'), mac ? findsNothing : findsNWidgets(4));
    expect(find.textContaining('Cmd'), findsNothing);
    expect(find.text(mac ? 'esc' : 'Esc'), findsOneWidget);
  }, variant: TargetPlatformVariant.desktop());
}
