import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/settings/settings.dart';
import 'package:task_manager/repositories/settings/settings_repo.dart';
import 'package:task_manager/services/agent/agent_server.dart';

part 'settings_event.dart';
part 'settings_state.dart';

/// App preferences.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({required this._repo}) : super(const SettingsState()) {
    on<SettingsRefreshed>((e, emit) => _run(emit));
    on<SettingsThemeChanged>(
      (e, emit) => _run(emit, () => _repo.setTheme(e.theme)),
    );
    on<SettingsLastProjectChanged>(
      (e, emit) => _run(emit, () => _repo.setLastProject(e.projectId)),
    );
    on<SettingsOnboarded>((e, emit) => _run(emit, _repo.setOnboarded));
    on<SettingsAgentAccessChanged>(
      (e, emit) => _run(emit, () async {
        final String? token = e.renew ? null : state.settings?.agentToken;
        await _repo.setAgentAccess(
          enabled: e.enabled,
          token: token ?? AgentServer.newToken(),
        );
      }),
    );
  }

  final SettingsRepo _repo;

  /// Runs [write] and shows the settings as they are afterwards.
  Future<void> _run(
    Emitter<SettingsState> emit, [
    Future<void> Function()? write,
  ]) async {
    try {
      await write?.call();
      emit(SettingsState(settings: await _repo.get()));
    } catch (error, stack) {
      addError(error, stack);
      emit(SettingsState(settings: state.settings, failed: true));
    }
  }
}
