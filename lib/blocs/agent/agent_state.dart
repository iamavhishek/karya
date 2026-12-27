part of 'agent_bloc.dart';

final class AgentState extends Equatable {
  const AgentState({this.url, this.error, this.changes = 0});

  /// Address for agents; null while they cannot connect.
  final String? url;

  /// Why agents cannot connect although they may; null otherwise.
  final String? error;

  /// How often agents changed data. Pages that show data load again when
  /// this goes up.
  final int changes;

  @override
  List<Object?> get props => [url, error, changes];
}

/// Whether agents changed data between two states.
bool agentsWrote(AgentState before, AgentState after) =>
    before.changes != after.changes;
