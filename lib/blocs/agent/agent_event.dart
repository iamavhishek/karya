part of 'agent_bloc.dart';

sealed class AgentEvent extends Equatable {
  const AgentEvent();
}

/// An agent has changed data in the app.
final class AgentWrote extends AgentEvent {
  const AgentWrote();

  @override
  List<Object?> get props => [];
}

/// Lets agents connect with [token]; null stops them.
final class AgentAccessChanged extends AgentEvent {
  const AgentAccessChanged(this.token);
  final String? token;

  @override
  List<Object?> get props => [token];
}
