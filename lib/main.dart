import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/helper/bloc_wrapper.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/instance/instance.dart';
import 'package:task_manager/services/instance/instances.dart';
import 'package:task_manager/services/notification/notification_service.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/breakpoints.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web addresses without "#"; does nothing on other platforms.
  usePathUrlStrategy();
  runApp(MyApp(instance: await makeInstance()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.instance});

  final Instance instance;

  @override
  Widget build(BuildContext context) =>
      BlocWrapper(instance: instance, child: const _App());
}

class _App extends StatefulWidget {
  const _App();

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  late final GoRouter _router = createRouter(context.read<SettingsBloc>());
  late final StreamSubscription<TaskRef> _opened;
  late final StreamSubscription<void> _proposed;
  late final StreamSubscription<void> _changed;

  @override
  void initState() {
    super.initState();
    _opened = context.read<NotificationService>().opened.listen(
      (t) => _router.go(RoutePath.task(t.projectId, t.taskId)),
    );
    final ProposalBloc proposals = context.read<ProposalBloc>();
    final AgentServer server = context.read<AgentServer>();
    _proposed = server.proposed.listen(
      (_) => proposals.add(const ProposalRefreshed()),
    );
    final AgentBloc agents = context.read<AgentBloc>();
    _changed = server.changed.listen((_) => agents.add(const AgentWrote()));
  }

  @override
  void dispose() {
    unawaited(_opened.cancel());
    unawaited(_proposed.cancel());
    unawaited(_changed.cancel());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The settings decide the theme and the first page. They are there after
    // a moment; showing something else until then would flash.
    if (!context.select((SettingsBloc b) => b.state.ready)) {
      return ColoredBox(
        color: MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? AppColors.dark.background
            : AppColors.light.background,
      );
    }
    return BlocSelector<SettingsBloc, SettingsState, ThemePreference>(
      selector: (s) => s.theme,
      builder: (context, theme) => MaterialApp.router(
        title: 'Karya',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: AppTheme.modeOf(theme),
        localizationsDelegates:
            FlutterQuillLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en')],
        routerConfig: _router,
        // Messages stay compact on wide windows.
        builder: (context, child) {
          final ThemeData theme = Theme.of(context);
          final WindowSize wide = WindowSize.of(
            MediaQuery.sizeOf(context).width,
          );
          return Theme(
            data: theme.copyWith(
              snackBarTheme: theme.snackBarTheme.copyWith(
                width: wide == WindowSize.compact ? null : 440,
              ),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
