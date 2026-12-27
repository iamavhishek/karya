import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/repositories/member/member_repo.dart';
import 'package:task_manager/utils/mutation.dart';

part 'member_event.dart';
part 'member_state.dart';

/// People, their access to projects, and who uses the app.
class MemberBloc extends Bloc<MemberEvent, MemberState> {
  MemberBloc({required this._repo}) : super(const MemberState()) {
    on<MemberRefreshed>((e, emit) => _load(emit));
    on<MemberSaved>(
      (e, emit) => _run(e, emit, () async {
        final int? id = e.id;
        if (id == null) {
          return _repo.create(
            name: e.name,
            color: e.color ?? state.members.length,
            email: e.email,
            jobTitle: e.jobTitle,
            projectIds: e.projectIds,
            me: e.me,
          );
        }
        await _repo.edit(
          id,
          name: e.name,
          color: e.color,
          email: e.email,
          jobTitle: e.jobTitle,
        );
        return id;
      }),
    );
    on<MemberMeChosen>(
      (e, emit) => _run(e, emit, () => _done(_repo.setMe(e.id))),
    );
    on<MemberActivated>(
      (e, emit) =>
          _run(e, emit, () => _done(_repo.setActive(e.id, active: e.active))),
    );
    on<MemberDeleted>(
      (e, emit) => _run(e, emit, () => _done(_repo.remove(e.id))),
    );
    on<MemberAccessGiven>(
      (e, emit) => _run(e, emit, () async {
        for (final int id in e.memberIds) {
          await _repo.setAccess(e.projectId, id, e.role);
        }
        return null;
      }),
    );
    on<MemberAccessRemoved>(
      (e, emit) => _run(
        e,
        emit,
        () => _done(
          _repo.removeAccess(e.projectId, e.memberId, assignTo: e.assignTo),
        ),
      ),
    );
  }

  final MemberRepo _repo;
  int _turn = 0;

  /// Only the latest load is shown. [result] is reported together with it.
  Future<void> _load(
    Emitter<MemberState> emit, {
    MutationResult? result,
  }) async {
    final int turn = ++_turn;
    MemberDirectory? found;
    try {
      found = await _repo.getDirectory();
    } catch (error, stack) {
      addError(error, stack);
    }
    if (turn != _turn) found = null;
    emit(
      MemberState(
        loaded: state.loaded || found != null,
        directory: found ?? state.directory,
        result: result ?? state.result,
      ),
    );
  }

  Future<void> _run(
    MemberEvent e,
    Emitter<MemberState> emit,
    Future<int?> Function() write,
  ) async {
    final MutationResult result = await runMutation(
      e.requestId,
      write,
      onUnexpected: addError,
    );
    if (result.ok) return _load(emit, result: result);
    emit(
      MemberState(
        loaded: state.loaded,
        directory: state.directory,
        result: result,
      ),
    );
  }

  static Future<int?> _done(Future<void> write) async {
    await write;
    return null;
  }
}
