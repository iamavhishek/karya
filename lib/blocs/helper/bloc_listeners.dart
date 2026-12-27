import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/backup/backup_bloc.dart';
import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/search/search_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/notification/reminder_sync.dart';
import 'package:task_manager/utils/mutation.dart';

/// Connects the app-wide blocs: when one changes data that another one
/// shows, the other gets an event to load again. The blocs themselves do
/// not know each other. Blocs of a single page listen in that page.
class BlocListeners extends StatelessWidget {
  const BlocListeners({super.key, required this.child});
  final Widget child;

  static void _refreshAll(BuildContext context) {
    context.read<SettingsBloc>().add(const SettingsRefreshed());
    context.read<ProjectBloc>().add(const ProjectRefreshed());
    context.read<MemberBloc>().add(const MemberRefreshed());
    context.read<SprintBloc>().add(const SprintRefreshed());
    context.read<ProposalBloc>().add(const ProposalRefreshed());
    context.read<TaskBloc>().add(const TaskRefreshed());
    context.read<ReminderSync>().refresh();
    final SearchBloc search = context.read<SearchBloc>();
    if (search.state.query.isNotEmpty) {
      search.add(SearchQueryChanged(search.state.query));
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<TaskBloc, TaskState>(
        listenWhen: wroteData,
        listener: (context, _) {
          context.read<ReminderSync>().refresh();
          final SearchBloc search = context.read<SearchBloc>();
          if (search.state.query.isNotEmpty) {
            search.add(SearchQueryChanged(search.state.query));
          }
          // Suggestions show the values they would replace.
          final ProposalBloc proposals = context.read<ProposalBloc>();
          if (proposals.state.pending.isNotEmpty) {
            proposals.add(const ProposalRefreshed());
          }
        },
      ),
      // Tasks show their project's key, columns and labels, and who makes a
      // project gets access to it.
      BlocListener<ProjectBloc, ProjectState>(
        listenWhen: wroteData,
        listener: (context, _) {
          context.read<TaskBloc>().add(const TaskRefreshed());
          context.read<ProposalBloc>().add(const ProposalRefreshed());
          context.read<MemberBloc>().add(const MemberRefreshed());
          context.read<ReminderSync>().refresh();
        },
      ),
      // Accepting or undoing suggestions changes tasks.
      BlocListener<ProposalBloc, ProposalState>(
        listenWhen: wroteData,
        listener: (context, _) {
          context.read<TaskBloc>().add(const TaskRefreshed());
          context.read<ReminderSync>().refresh();
        },
      ),
      BlocListener<SettingsBloc, SettingsState>(
        listenWhen: (a, b) =>
            AgentServer.supported && a.agentToken != b.agentToken,
        listener: (context, state) =>
            context.read<AgentBloc>().add(AgentAccessChanged(state.agentToken)),
      ),
      BlocListener<ProjectBloc, ProjectState>(
        listenWhen: (a, b) => a.selected?.id != b.selected?.id,
        listener: (context, state) {
          if (state.selected case final project?) {
            context.read<SettingsBloc>().add(
              SettingsLastProjectChanged(project.id),
            );
          }
        },
      ),
      // Ending or deleting a sprint moves its tasks.
      BlocListener<SprintBloc, SprintBlocState>(
        listenWhen: wroteData,
        listener: (context, _) =>
            context.read<TaskBloc>().add(const TaskRefreshed()),
      ),
      // Tasks show their assignee.
      BlocListener<MemberBloc, MemberState>(
        listenWhen: wroteData,
        listener: (context, _) =>
            context.read<TaskBloc>().add(const TaskRefreshed()),
      ),
      // An import replaces everything.
      BlocListener<BackupBloc, BackupState>(
        listenWhen: wroteData,
        listener: (context, _) => _refreshAll(context),
      ),
      // Agents write past the blocs, and can change anything.
      BlocListener<AgentBloc, AgentState>(
        listenWhen: agentsWrote,
        listener: (context, _) => _refreshAll(context),
      ),
    ],
    child: child,
  );
}
