import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/repositories/proposal/proposal_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/proposals_dao.dart';

/// [ProposalRepo] backed by the local drift database.
class ProposalRepoImpl implements ProposalRepo {
  ProposalRepoImpl(AppDatabase db) : _dao = db.proposalsDao;

  final ProposalsDao _dao;

  @override
  Future<List<Proposal>> getAll() => _dao.getAll();

  @override
  Future<int> propose(
    int projectId, {
    required String agent,
    required String summary,
    required List<ChangeInput> changes,
  }) =>
      _dao.propose(projectId, agent: agent, summary: summary, changes: changes);

  @override
  Future<void> accept(int id, Set<int> changeIds) => _dao.accept(id, changeIds);

  @override
  Future<void> reject(int id) => _dao.reject(id);

  @override
  Future<UndoResult> undo(int id) => _dao.undo(id);
}
