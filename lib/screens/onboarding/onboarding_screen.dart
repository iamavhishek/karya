import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/backup/backup_bloc.dart';
import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/screens/home/widgets/project_dialog.dart';
import 'package:task_manager/screens/onboarding/widgets/onboarding_frame.dart';
import 'package:task_manager/screens/onboarding/widgets/welcome_step.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/import_backup.dart';
import 'package:task_manager/widgets/member_fields.dart';
import 'package:task_manager/widgets/theme_picker.dart';

/// First steps on a new device: who you are, how the app looks and a first
/// project. Everything but the welcome can be skipped.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  OnboardingStep _step = OnboardingStep.welcome;

  final _me = MemberInput(null);
  final _name = TextEditingController();
  final _key = TextEditingController();
  final _description = TextEditingController();
  int _color = 0;
  bool _keyEdited = false;

  bool _busy = false;
  String? _error;

  /// The project made here, opened at the end.
  int? _projectId;

  @override
  void dispose() {
    _me.dispose();
    _name.dispose();
    _key.dispose();
    _description.dispose();
    super.dispose();
  }

  void _go(OnboardingStep step) => setState(() {
    _step = step;
    _error = null;
  });

  void _back() => _go(OnboardingStep.values[_step.index - 1]);

  /// Runs [write] once at a time and shows why it failed.
  Future<bool> _save(Future<MutationResult> Function() write) async {
    if (_busy) return false;
    setState(() => _busy = true);
    final MutationResult result = await write();
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _error = result.error;
    });
    return result.ok;
  }

  Future<void> _saveMe() async {
    if (_me.name.text.trim().isEmpty) return;
    final MemberBloc bloc = context.read<MemberBloc>();
    final int? id = bloc.state.me?.id;
    final bool saved = await _save(
      () => sendMutation<MemberEvent, MemberState>(
        bloc,
        (r) => MemberSaved(
          r,
          id: id,
          name: _me.name.text,
          color: _me.color,
          email: _me.email.text,
          jobTitle: _me.jobTitle.text,
          me: id == null,
        ),
      ),
    );
    if (saved) _go(OnboardingStep.look);
  }

  Future<void> _saveProject() async {
    if (_projectId == null) {
      if (_name.text.trim().isEmpty) return;
      final bool saved = await _save(() async {
        final MutationResult result =
            await sendMutation<ProjectEvent, ProjectState>(
              context.read<ProjectBloc>(),
              (r) => ProjectSaved(
                r,
                name: _name.text,
                key: _key.text,
                description: _description.text,
                color: _color,
              ),
            );
        _projectId = result.id;
        return result;
      });
      if (!saved) return;
    }
    _finish();
  }

  Future<void> _restore() async {
    final bool restored = await importBackup(
      context,
      ask: context.read<MemberBloc>().state.members.isNotEmpty,
    );
    if (restored && mounted) _finish();
  }

  /// The app opens once this is stored.
  void _finish() => context.read<SettingsBloc>().add(const SettingsOnboarded());

  void _onSettings(BuildContext context, SettingsState state) {
    if (!state.isNew) {
      final int? id = _projectId;
      context.go(
        id == null ? RoutePath.projects : RoutePath.view(id, ProjectView.board),
      );
    } else if (state.failed) {
      showMessage(context, 'Something went wrong. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool restoring = context.select((BackupBloc b) => b.state.busy);
    final Widget skip = TextButton(
      onPressed: _busy
          ? null
          : () => _step == OnboardingStep.project
                ? _finish()
                : _go(OnboardingStep.look),
      child: const Text('Skip for now'),
    );
    final (
      String title,
      String note,
      Widget child,
      List<Widget> actions,
    ) = switch (_step) {
      OnboardingStep.welcome => (
        'Welcome to Karya',
        'Plan your projects and see what is next. '
            'It takes a minute to set up.',
        const WelcomeStep(),
        [
          TextButton(
            onPressed: restoring ? null : _restore,
            child: const Text('Restore a backup'),
          ),
          FilledButton(
            onPressed: restoring ? null : () => _go(OnboardingStep.profile),
            child: const Text('Get started'),
          ),
        ],
      ),
      OnboardingStep.profile => (
        'Who are you?',
        'Your tasks, comments and changes are recorded under this name. '
            'It stays on this device.',
        MemberFields(
          input: _me,
          autofocus: hasKeyboard,
          onChanged: () => setState(() {}),
          onSubmitted: _saveMe,
        ),
        [
          skip,
          FilledButton(
            onPressed: _busy || _me.name.text.trim().isEmpty ? null : _saveMe,
            child: const Text('Continue'),
          ),
        ],
      ),
      OnboardingStep.look => (
        'Choose a look',
        'You can change it at any time in App settings.',
        const ThemePicker(),
        [
          FilledButton(
            onPressed: () => _go(OnboardingStep.project),
            child: const Text('Continue'),
          ),
        ],
      ),
      OnboardingStep.project => (
        'Create your first project',
        'Each project gets its own board, backlog and sprints.',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjectFields(
              name: _name,
              projectKey: _key,
              description: _description,
              color: _color,
              autofocus: hasKeyboard,
              onColor: (c) => setState(() => _color = c),
              onName: (v) => setState(() {
                if (!_keyEdited) _key.text = suggestProjectKey(v);
              }),
              onKey: (_) => _keyEdited = true,
              onSubmitted: _saveProject,
            ),
            if (hasKeyboard) ...[
              const SizedBox(height: 16),
              Text(
                'Tip: press ? in the app to see all keyboard shortcuts.',
                style: context.text.bodySmall,
              ),
            ],
          ],
        ),
        [
          skip,
          FilledButton(
            onPressed: _busy || _name.text.trim().isEmpty ? null : _saveProject,
            child: const Text('Create project'),
          ),
        ],
      ),
    };
    final bool first = _step == OnboardingStep.welcome;
    return BlocListener<SettingsBloc, SettingsState>(
      listener: _onSettings,
      child: PopScope(
        canPop: first,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && !_busy) _back();
        },
        child: SubmitShortcut(
          onSubmit: () => switch (_step) {
            OnboardingStep.profile => _saveMe(),
            OnboardingStep.project => _saveProject(),
            _ => null,
          },
          child: OnboardingFrame(
            step: _step,
            title: title,
            note: note,
            error: _error,
            onStep: _busy ? null : _go,
            onBack: first || _busy ? null : _back,
            actions: actions,
            child: child,
          ),
        ),
      ),
    );
  }
}
