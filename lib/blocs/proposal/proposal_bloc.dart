import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/repositories/proposal/proposal_repo.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';

part 'proposal_event.dart';
part 'proposal_state.dart';

/// Changes suggested by agents, and the user's decisions about them.
class ProposalBloc extends Bloc<ProposalEvent, ProposalState> {
  ProposalBloc({required this._repo}) : super(ProposalState()) {
    on<ProposalRefreshed>((e, emit) => _load(emit));
    on<ProposalAccepted>(
      (e, emit) => _run(e, emit, () async {
        await _repo.accept(e.id, e.changeIds);
        return 'Accepted. You can undo it any time under Decided.';
      }),
    );
    on<ProposalRejected>(
      (e, emit) => _run(e, emit, () async {
        await _repo.reject(e.id);
        return null;
      }),
    );
    on<ProposalUndone>(
      (e, emit) =>
          _run(e, emit, () async => describeUndo(await _repo.undo(e.id))),
    );
  }

  final ProposalRepo _repo;
  int _turn = 0;

  /// Loads the proposals. Only the latest load is shown. [result] is
  /// reported together with them.
  Future<void> _load(
    Emitter<ProposalState> emit, {
    MutationResult? result,
  }) async {
    final int turn = ++_turn;
    try {
      final List<Proposal> proposals = await _repo.getAll();
      if (turn == _turn) {
        return emit(
          state.copyWith(
            loaded: true,
            failed: false,
            proposals: proposals,
            result: result,
          ),
        );
      }
    } catch (error, stack) {
      addError(error, stack);
      if (turn == _turn) {
        return emit(state.copyWith(failed: true, result: result));
      }
    }
    emit(state.copyWith(result: result));
  }

  /// Runs [write], which returns a message for the user.
  Future<void> _run(
    ProposalEvent e,
    Emitter<ProposalState> emit,
    Future<String?> Function() write,
  ) async {
    String? message;
    final MutationResult result = await runMutation(e.requestId, () async {
      message = await write();
      return e.requestId;
    }, onUnexpected: addError);
    if (!result.ok) return emit(state.copyWith(result: result));
    await _load(emit, result: MutationResult(e.requestId, message: message));
  }
}
