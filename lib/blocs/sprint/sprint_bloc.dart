import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/repositories/sprint/sprint_repo.dart';
import 'package:task_manager/utils/mutation.dart';

part 'sprint_event.dart';
part 'sprint_state.dart';

/// Sprints of the open project. The state is `SprintBlocState` because
/// `SprintState` is the sprint lifecycle enum.
class SprintBloc extends Bloc<SprintEvent, SprintBlocState> {
  SprintBloc({required this._repo}) : super(const SprintBlocState()) {
    on<SprintProjectOpened>((e, emit) async {
      if (e.projectId == state.projectId) return;
      emit(SprintBlocState(projectId: e.projectId));
      await _load(emit);
    });
    on<SprintRefreshed>((e, emit) => _load(emit));
    on<SprintSaved>(
      (e, emit) => _run(e, emit, () async {
        final int? id = e.id;
        if (id == null) {
          return _repo.create(state.projectId!, name: e.name, goal: e.goal);
        }
        await _repo.edit(id, name: e.name, goal: e.goal);
        return id;
      }),
    );
    on<SprintBegun>(
      (e, emit) => _run(e, emit, () async {
        await _repo.start(e.id, e.start, e.end);
        return e.id;
      }),
    );
    on<SprintFinished>(
      (e, emit) => _run(e, emit, () async {
        await _repo.complete(e.id, moveOpenTasksTo: e.moveOpenTasksTo);
        return e.id;
      }),
    );
    on<SprintDeleted>(
      (e, emit) => _run(e, emit, () async {
        await _repo.remove(e.id);
        return null;
      }),
    );
  }

  final SprintRepo _repo;
  int _turn = 0;

  /// Loads the open project's sprints. Only the latest load is shown.
  /// [result] is reported together with the new sprints.
  Future<void> _load(
    Emitter<SprintBlocState> emit, {
    MutationResult? result,
  }) async {
    final int turn = ++_turn;
    final int? projectId = state.projectId;
    List<Sprint>? sprints;
    if (projectId != null) {
      try {
        sprints = await _repo.getByProject(projectId);
      } catch (error, stack) {
        addError(error, stack);
      }
    }
    if (turn != _turn) sprints = null;
    emit(
      SprintBlocState(
        projectId: state.projectId,
        sprints: sprints ?? state.sprints,
        result: result ?? state.result,
      ),
    );
  }

  Future<void> _run(
    SprintEvent e,
    Emitter<SprintBlocState> emit,
    Future<int?> Function() write,
  ) async {
    final MutationResult result = await runMutation(
      e.requestId,
      write,
      onUnexpected: addError,
    );
    if (result.ok) return _load(emit, result: result);
    emit(
      SprintBlocState(
        projectId: state.projectId,
        sprints: state.sprints,
        result: result,
      ),
    );
  }
}
