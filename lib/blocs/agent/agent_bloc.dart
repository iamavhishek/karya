import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/services/agent/agent_server.dart';

part 'agent_event.dart';
part 'agent_state.dart';

/// Whether agents on this computer can connect right now.
class AgentBloc extends Bloc<AgentEvent, AgentState> {
  AgentBloc({required this._server}) : super(const AgentState()) {
    on<AgentWrote>(
      (e, emit) => emit(
        AgentState(
          url: state.url,
          error: state.error,
          changes: state.changes + 1,
        ),
      ),
    );
    on<AgentAccessChanged>((e, emit) async {
      final String? token = e.token;
      try {
        if (token == null) {
          await _server.stop();
          return emit(AgentState(changes: state.changes));
        }
        await _server.start(token);
        emit(AgentState(url: _server.url, changes: state.changes));
      } catch (error, stack) {
        addError(error, stack);
        emit(
          AgentState(
            changes: state.changes,
            error:
                'Agents cannot connect: port ${_server.port} is used by '
                'another program. Close it, or restart this computer, and '
                'try again.',
          ),
        );
      }
    }, transformer: (events, mapper) => events.asyncExpand(mapper));
  }

  final AgentServer _server;
}
