import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nested/nested.dart';

import 'package:task_manager/repositories/backup/backup_repo.dart';
import 'package:task_manager/repositories/backup/backup_repo_impl.dart';
import 'package:task_manager/repositories/member/member_repo.dart';
import 'package:task_manager/repositories/member/member_repo_impl.dart';
import 'package:task_manager/repositories/project/project_repo.dart';
import 'package:task_manager/repositories/project/project_repo_impl.dart';
import 'package:task_manager/repositories/proposal/proposal_repo.dart';
import 'package:task_manager/repositories/proposal/proposal_repo_impl.dart';
import 'package:task_manager/repositories/settings/settings_repo.dart';
import 'package:task_manager/repositories/settings/settings_repo_impl.dart';
import 'package:task_manager/repositories/sprint/sprint_repo.dart';
import 'package:task_manager/repositories/sprint/sprint_repo_impl.dart';
import 'package:task_manager/repositories/task/task_repo.dart';
import 'package:task_manager/repositories/task/task_repo_impl.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/agent/agent_tools.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/services/instance/instance.dart';
import 'package:task_manager/services/notification/notification_service.dart';
import 'package:task_manager/services/notification/reminder_sync.dart';
import 'package:task_manager/utils/edit_guard.dart';

/// Services and repositories for the whole app.
List<SingleChildWidget> repositoryProvider(Instance instance) {
  final AppDatabase db = instance.db;
  return [
    RepositoryProvider<NotificationService>.value(
      value: instance.notifications,
    ),
    RepositoryProvider<FileService>.value(value: instance.files),
    RepositoryProvider<EditGuard>(create: (_) => EditGuard()),
    RepositoryProvider<ProjectRepo>(create: (_) => ProjectRepoImpl(db)),
    RepositoryProvider<TaskRepo>(create: (_) => TaskRepoImpl(db)),
    RepositoryProvider<SprintRepo>(create: (_) => SprintRepoImpl(db)),
    RepositoryProvider<MemberRepo>(create: (_) => MemberRepoImpl(db)),
    RepositoryProvider<SettingsRepo>(create: (_) => SettingsRepoImpl(db)),
    RepositoryProvider<BackupRepo>(create: (_) => BackupRepoImpl(db)),
    RepositoryProvider<ProposalRepo>(create: (_) => ProposalRepoImpl(db)),
    RepositoryProvider<AgentServer>(
      create: (context) => AgentServer(
        AgentTools(
          projects: context.read(),
          tasks: context.read(),
          sprints: context.read(),
          members: context.read(),
          proposals: context.read(),
          settings: context.read(),
        ),
      ),
      dispose: (server) => unawaited(server.dispose()),
    ),
    RepositoryProvider<ReminderSync>(
      lazy: false,
      create: (context) => ReminderSync(
        tasks: context.read<TaskRepo>(),
        notifications: instance.notifications,
      )..start(),
    ),
  ];
}
