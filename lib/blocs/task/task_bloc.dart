import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/models/task/task_filter.dart';
import 'package:task_manager/repositories/task/task_repo.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';

part 'task_event.dart';
part 'task_state.dart';

/// Tasks of the open project, their filter, and all task writes.
///
/// Moves show at once and roll back when the write fails.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc({required this._repo}) : super(TaskState()) {
    on<TaskProjectOpened>((e, emit) async {
      if (e.projectId == state.projectId) return;
      emit(TaskState(projectId: e.projectId));
      _stored = const [];
      await _load(emit);
    });
    on<TaskRefreshed>((e, emit) => _load(emit));
    on<TaskFilterChanged>((e, emit) => emit(state.copyWith(filter: e.filter)));
    on<TaskCreated>(
      (e, emit) =>
          _run(e, emit, () async => _repo.create(e.projectId, e.draft)),
    );
    on<TaskEdited>(
      (e, emit) => _run(e, emit, () async {
        await _repo.edit(e.id, e.change);
        return e.id;
      }),
    );
    on<TaskMoved>((e, emit) {
      final BoardColumn? column = state.tasks
          .map((t) => t.column)
          .where((c) => c.id == e.columnId)
          .firstOrNull;
      _showMoved(emit, e.id, e.beforeTaskId, column: column);
      return _run(e, emit, () async {
        await _repo.move(
          e.id,
          columnId: e.columnId,
          beforeTaskId: e.beforeTaskId,
        );
        return e.id;
      });
    });
    on<TaskSprintChanged>((e, emit) {
      return _run(e, emit, () async {
        await _repo.moveToSprint(
          e.id,
          e.sprintId,
          beforeTaskId: e.beforeTaskId,
        );
        return e.id;
      });
    });
    on<TaskDeleted>(
      (e, emit) => _run(e, emit, () async {
        await _repo.remove(e.id);
        return null;
      }),
    );
    on<TaskUndone>((e, emit) async {
      final int? projectId = state.projectId;
      if (projectId == null) return;
      String? message;
      await _run(e, emit, () async {
        final UndoResult? undone = await _repo.undoLast(projectId);
        message = undone == null ? 'Nothing to undo' : describeUndo(undone);
        return null;
      }, message: () => message);
    });
  }

  final TaskRepo _repo;

  /// Last loaded list, for rolling back.
  List<Task> _stored = const [];
  int _turn = 0;
  int _writing = 0;

  /// Loads the open project's tasks. Only the latest load is shown.
  /// [result] is reported together with the new tasks.
  Future<void> _load(Emitter<TaskState> emit, {MutationResult? result}) async {
    final int turn = ++_turn;
    final int? projectId = state.projectId;
    List<Task>? tasks;
    if (projectId != null) {
      try {
        tasks = await _repo.getByProject(projectId);
      } catch (error, stack) {
        addError(error, stack);
      }
    }
    if (turn != _turn) return emit(state.copyWith(result: result));
    if (tasks == null) {
      return emit(state.copyWith(failed: projectId != null, result: result));
    }
    _stored = tasks;
    emit(
      state.copyWith(loaded: true, failed: false, tasks: tasks, result: result),
    );
  }

  void _showMoved(
    Emitter<TaskState> emit,
    int id,
    int? beforeId, {
    BoardColumn? column,
  }) {
    final Task? task = state.byId(id);
    // Without a task in the target column its details are unknown here;
    // the reload after the write shows the move a moment later.
    if (task == null || column == null || beforeId == id) return;
    final List<Task> rest = state.tasks.where((t) => t.id != id).toList();
    final int at = rest.indexWhere((t) => t.id == beforeId);
    rest.insert(
      at < 0 ? rest.length : at,
      task.copyWith(columnId: column.id, column: column),
    );
    emit(state.copyWith(tasks: rest));
  }

  Future<void> _run(
    TaskEvent e,
    Emitter<TaskState> emit,
    Future<int?> Function() write, {
    String? Function()? message,
  }) async {
    _writing++;
    MutationResult result = await runMutation(
      e.requestId,
      write,
      onUnexpected: addError,
    );
    if (result.ok && message != null) {
      result = MutationResult(result.requestId, message: message());
    }
    _writing--;
    if (!result.ok) emit(state.copyWith(tasks: _stored, result: result));
    // While more writes run, a reload would undo what they already show.
    if (_writing > 0) return emit(state.copyWith(result: result));
    await _load(emit, result: result);
  }
}
