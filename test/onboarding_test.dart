import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/repositories/backup/backup_repo_impl.dart';
import 'package:task_manager/screens/home/home_screen.dart';
import 'package:task_manager/screens/onboarding/onboarding_screen.dart';

import 'helpers/app_harness.dart';

Finder field(String label) => find.widgetWithText(TextField, label);

Future<bool> onboarded(Harness h) async =>
    (await h.run(h.settings.get())).onboarded;

void main() {
  for (final (name, size) in [
    ('desktop', desktop),
    ('tablet', tablet),
    ('phone', phone),
  ]) {
    testWidgets('$name: profile, theme and project, then the board', (t) async {
      final h = Harness(t);
      await h.start(size: size, firstRun: true);
      expect(find.text('Welcome to Karya'), findsOneWidget);
      expect(t.takeException(), isNull);
      await h.tapText('Get started');

      // Without a name there is nothing to save.
      await h.tapText('Continue');
      expect(find.text('Who are you?'), findsOneWidget);
      await t.enterText(field('Name'), 'Asha Rai');
      await h.settle();
      await h.tapText('Continue');
      expect(find.text('Choose a look'), findsOneWidget);
      await h.tapText('Dark');

      // Going back edits the same person.
      await h.tapText('Back');
      await t.enterText(field('Name'), 'Asha R');
      await h.settle();
      await h.tapText('Continue');
      await h.tapText('Continue');
      expect(find.text('Create your first project'), findsOneWidget);
      expect(await onboarded(h), isFalse);
      await t.enterText(field('Name'), 'Mobile App');
      await h.settle();
      await h.tapText('Create project');

      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.text('To Do'), findsOneWidget);
      expect(t.takeException(), isNull);
      expect(await onboarded(h), isTrue);
      expect(
        (await h.run(h.settings.get())).themePreference,
        ThemePreference.dark,
      );
      final Project p = (await h.run(h.projects.getProjects())).single;
      expect(p.key, 'MA');
      final MemberDirectory people = await h.run(h.members.getDirectory());
      expect(people.members.single.name, 'Asha R');
      expect(people.me?.name, 'Asha R');
      expect(people.assignable(p.id).single.name, 'Asha R');
    });
  }

  testWidgets('everything can be skipped, and it does not come back', (
    t,
  ) async {
    final h = Harness(t);
    await h.start(firstRun: true);
    await h.tapText('Get started');
    await h.tapText('Skip for now');
    await h.tapText('Continue');
    await h.tapText('Skip for now');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('New project'), findsOneWidget);
    expect(await onboarded(h), isTrue);
    GoRouter.of(t.element(find.byType(HomeScreen))).go('/welcome');
    await h.settle();
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('a wrong key is explained and can be corrected', (t) async {
    final h = Harness(t);
    await h.start(firstRun: true);
    await h.tapText('Get started');
    await h.tapText('Skip for now');
    await h.tapText('Continue');
    await t.enterText(field('Name'), 'Website');
    await t.enterText(field('Key'), '');
    await h.settle();
    await h.tapText('Create project');
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(await h.run(h.projects.getProjects()), isEmpty);
    await t.enterText(field('Key'), 'WEB');
    await h.tapText('Create project');
    expect(find.text('To Do'), findsOneWidget);
    expect(await h.run(h.projects.getProjects()), hasLength(1));
  });

  testWidgets('a backup replaces the first steps', (t) async {
    final h = Harness(t);
    h.files.toOpen = await t.runAsync(() async {
      final from = Harness(t);
      await from.project(name: 'Old work');
      final String json = await BackupRepoImpl(from.db).export();
      await from.db.close();
      return json;
    });
    await h.start(firstRun: true);
    await h.tapText('Restore a backup');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Old work'), findsWidgets);
    expect(await onboarded(h), isTrue);
  });

  testWidgets('phone: the system back button goes one step back', (t) async {
    final h = Harness(t);
    await h.start(size: phone, firstRun: true);
    await h.tapText('Get started');
    await t.binding.handlePopRoute();
    await h.settle();
    expect(find.text('Welcome to Karya'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('phone: large text fits on every step', (t) async {
    final h = Harness(t);
    await h.start(size: const Size(360, 640), textScale: 2, firstRun: true);
    expect(t.takeException(), isNull);
    for (final button in ['Get started', 'Skip for now', 'Continue']) {
      await h.tapText(button);
      expect(t.takeException(), isNull, reason: 'after $button');
    }
    expect(find.text('Create your first project'), findsOneWidget);
  });

  testWidgets('resizing keeps the step, the text and the focus', (t) async {
    final h = Harness(t);
    await h.start(firstRun: true);
    await h.tapText('Get started');
    await h.tap(field('Name'));
    await t.enterText(field('Name'), 'Asha');
    await h.settle();
    for (final Size size in [
      tablet,
      phone,
      const Size(320, 568),
      const Size(844, 390),
      const Size(1100, 400),
      const Size(2560, 1440),
      desktop,
    ]) {
      await h.resize(size);
      expect(t.takeException(), isNull, reason: '$size');
      expect(find.text('Who are you?'), findsOneWidget);
      final EditableText name = t.widget(
        find.descendant(of: field('Name'), matching: find.byType(EditableText)),
      );
      expect(name.controller.text, 'Asha', reason: '$size');
      expect(name.focusNode.hasFocus, isTrue, reason: '$size');
    }
  });

  testWidgets('phone on its side, with the keyboard open', (t) async {
    final h = Harness(t);
    await h.start(size: const Size(844, 390), firstRun: true);
    await h.tapText('Get started');
    t.view.viewInsets = const FakeViewPadding(bottom: 230);
    await h.settle();
    expect(t.takeException(), isNull);
    await t.enterText(field('Name'), 'Asha');
    await h.settle();
    await h.tapText('Continue');
    expect(t.takeException(), isNull);
    expect(find.text('Choose a look'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
