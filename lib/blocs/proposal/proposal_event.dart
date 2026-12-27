part of 'proposal_bloc.dart';

sealed class ProposalEvent extends Equatable {
  const ProposalEvent([this.requestId = 0]);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

/// Loads the proposals, at the start and after a change made elsewhere.
final class ProposalRefreshed extends ProposalEvent {
  const ProposalRefreshed();
}

/// Applies the changes [changeIds] of a proposal.
final class ProposalAccepted extends ProposalEvent {
  const ProposalAccepted(super.requestId, this.id, this.changeIds);
  final int id;
  final Set<int> changeIds;

  @override
  List<Object?> get props => [requestId, id, changeIds];
}

final class ProposalRejected extends ProposalEvent {
  const ProposalRejected(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

/// Reverses an accepted proposal.
final class ProposalUndone extends ProposalEvent {
  const ProposalUndone(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}
