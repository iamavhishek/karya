import 'package:task_manager/models/proposal/proposal.dart';

/// Changes suggested by agents.
///
/// Writes throw `DbException` subtypes from `db_exceptions.dart`.
abstract interface class ProposalRepo {
  /// Pending proposals first, then the latest decided ones.
  Future<List<Proposal>> getAll();

  /// Stores a proposal after checking that every change is allowed.
  Future<int> propose(
    int projectId, {
    required String agent,
    required String summary,
    required List<ChangeInput> changes,
  });

  /// Applies the chosen changes, all or none.
  Future<void> accept(int id, Set<int> changeIds);

  Future<void> reject(int id);

  /// Reverses an accepted proposal, except for what was worked on since.
  Future<UndoResult> undo(int id);
}
