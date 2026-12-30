import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nested/nested.dart';

import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/backup/backup_bloc.dart';
import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/pane/pane_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/search/search_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';

/// App-wide blocs. No bloc knows another one; `BlocListeners` connects them.
/// `TaskDetailBloc`, `HomeBloc` and `ActivityBloc` are created by their page.
List<SingleChildWidget> blocProvider() => [
  BlocProvider<SettingsBloc>(
    lazy: false,
    create: (c) => SettingsBloc(repo: c.read())..add(const SettingsRefreshed()),
  ),
  BlocProvider<ProjectBloc>(
    lazy: false,
    create: (c) => ProjectBloc(repo: c.read())..add(const ProjectRefreshed()),
  ),
  BlocProvider<MemberBloc>(
    create: (c) => MemberBloc(repo: c.read())..add(const MemberRefreshed()),
  ),
  BlocProvider<PaneBloc>(create: (_) => PaneBloc()),
  BlocProvider<TaskBloc>(create: (c) => TaskBloc(repo: c.read())),
  BlocProvider<SprintBloc>(create: (c) => SprintBloc(repo: c.read())),
  BlocProvider<ProposalBloc>(
    create: (c) => ProposalBloc(repo: c.read())..add(const ProposalRefreshed()),
  ),
  BlocProvider<AgentBloc>(create: (c) => AgentBloc(server: c.read())),
  BlocProvider<SearchBloc>(create: (c) => SearchBloc(repo: c.read())),
  BlocProvider<BackupBloc>(
    create: (c) => BackupBloc(repo: c.read(), files: c.read()),
  ),
];
