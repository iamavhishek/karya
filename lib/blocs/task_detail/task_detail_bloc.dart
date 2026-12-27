import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task_comment/task_comment.dart';
import 'package:task_manager/models/task_link/task_link.dart';
import 'package:task_manager/repositories/task/task_repo.dart';
import 'package:task_manager/utils/mutation.dart';

part 'task_detail_event.dart';
part 'task_detail_state.dart';

/// Everything shown for one task. Field edits go through `TaskBloc`.
class TaskDetailBloc extends Bloc<TaskDetailEvent, TaskDetailState> {
  TaskDetailBloc({required this._repo, required this.taskId})
    : super(const TaskDetailState()) {
    on<TaskDetailRefreshed>((e, emit) => _load(emit));
    on<TaskCommentSaved>(
      (e, emit) => _run(e, emit, () async {
        final int? id = e.id;
        if (id == null) return _repo.addComment(taskId, e.body, e.bodyText);
        await _repo.editComment(id, e.body, e.bodyText);
        return id;
      }),
    );
    on<TaskCommentDeleted>(
      (e, emit) => _run(e, emit, () async {
        await _repo.removeComment(e.id);
        return null;
      }),
    );
    on<TaskLinkAdded>(
      (e, emit) => _run(
        e,
        emit,
        () async => e.inverse
            ? _repo.addLink(e.otherId, taskId, e.type)
            : _repo.addLink(taskId, e.otherId, e.type),
      ),
    );
    on<TaskLinkDeleted>(
      (e, emit) => _run(e, emit, () async {
        await _repo.removeLink(e.id);
        return null;
      }),
    );
    on<TaskChecklistItemAdded>(
      (e, emit) => _run(e, emit, () => _repo.addChecklistItem(taskId, e.title)),
    );
    on<TaskChecklistItemEdited>(
      (e, emit) => _run(e, emit, () async {
        await _repo.editChecklistItem(
          e.id,
          title: e.title,
          done: e.done,
          evidence: e.evidence,
        );
        return e.id;
      }),
    );
    on<TaskChecklistItemRemoved>(
      (e, emit) => _run(e, emit, () async {
        await _repo.removeChecklistItem(e.id);
        return null;
      }),
    );
  }

  final TaskRepo _repo;
  final int taskId;
  int _turn = 0;

  /// Loads everything about the task. Only the latest load is shown.
  /// [result] is reported together with it.
  Future<void> _load(
    Emitter<TaskDetailState> emit, {
    MutationResult? result,
  }) async {
    final int turn = ++_turn;
    try {
      final (
        Task? task,
        List<ChecklistItem> checklist,
        List<Task> children,
        List<TaskComment> comments,
        List<(TaskLink, Task)> links,
        List<ActivityEntry> activity,
      ) = await (
        _repo.getById(taskId),
        _repo.getChecklist(taskId),
        _repo.getChildren(taskId),
        _repo.getComments(taskId),
        _repo.getLinks(taskId),
        _repo.getActivity(taskId),
      ).wait;
      if (turn == _turn) {
        return emit(
          TaskDetailState(
            loaded: true,
            task: task,
            checklist: checklist,
            children: children,
            comments: comments,
            links: links,
            activity: activity,
            result: result ?? state.result,
          ),
        );
      }
    } catch (error, stack) {
      addError(error, stack);
      if (turn == _turn) {
        return emit(state.withResult(result ?? state.result, failed: true));
      }
    }
    emit(state.withResult(result ?? state.result));
  }

  Future<void> _run(
    TaskDetailEvent e,
    Emitter<TaskDetailState> emit,
    Future<int?> Function() write,
  ) async {
    final MutationResult result = await runMutation(
      e.requestId,
      write,
      onUnexpected: addError,
    );
    if (result.ok) return _load(emit, result: result);
    emit(state.withResult(result));
  }
}
