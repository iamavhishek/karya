part of 'proposal_bloc.dart';

final class ProposalState extends Equatable implements HasMutationResult {
  ProposalState({
    this.loaded = false,
    this.failed = false,
    this.proposals = const [],
    this.result,
  });

  final bool loaded;

  /// Whether the last load failed; older data is kept.
  final bool failed;

  /// Pending ones first, then the latest decided ones.
  final List<Proposal> proposals;
  @override
  final MutationResult? result;

  /// The same list for the life of this state.
  late final List<Proposal> pending = proposals
      .where((p) => p.status == ProposalStatus.pending)
      .toList();

  ProposalState copyWith({
    bool? loaded,
    bool? failed,
    List<Proposal>? proposals,
    MutationResult? result,
  }) => ProposalState(
    loaded: loaded ?? this.loaded,
    failed: failed ?? this.failed,
    proposals: proposals ?? this.proposals,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [loaded, failed, proposals, result];
}
