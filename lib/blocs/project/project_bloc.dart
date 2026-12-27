import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/repositories/project/project_repo.dart';
import 'package:task_manager/utils/mutation.dart';

part 'project_event.dart';
part 'project_state.dart';

/// All projects, plus the columns and labels of the open one.
class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  ProjectBloc({required this._repo}) : super(const ProjectState()) {
    on<ProjectRefreshed>((e, emit) => _load(emit));
    on<ProjectSelected>((e, emit) async {
      if (e.id == state.selectedId) return;
      emit(
        state.copyWith(selectedId: e.id, columns: const [], labels: const []),
      );
      await _load(emit, keepRecent: state.loaded);
    });
    on<ProjectSaved>(
      (e, emit) => _run(e, emit, () async {
        final int? id = e.id;
        if (id == null) {
          return _repo.create(
            name: e.name,
            key: e.key,
            description: e.description,
            color: e.color,
          );
        }
        await _repo.edit(
          id,
          name: e.name,
          key: e.key,
          description: e.description,
          color: e.color,
        );
        return id;
      }),
    );
    on<ProjectArchived>(
      (e, emit) =>
          _run(e, emit, () => _done(_repo.setArchived(e.id, e.archived))),
    );
    on<ProjectDeleted>(
      (e, emit) => _run(e, emit, () => _done(_repo.remove(e.id))),
    );
    on<ProjectColumnSaved>(
      (e, emit) => _run(e, emit, () async {
        final int? id = e.id;
        if (id == null) {
          return _repo.addColumn(
            state.selectedId!,
            name: e.name,
            category: e.category,
          );
        }
        await _repo.editColumn(id, name: e.name, category: e.category);
        return id;
      }),
    );
    on<ProjectColumnsReordered>(
      (e, emit) => _run(
        e,
        emit,
        () => _done(_repo.reorderColumns(state.selectedId!, e.orderedIds)),
      ),
    );
    on<ProjectColumnDeleted>(
      (e, emit) => _run(
        e,
        emit,
        () => _done(_repo.removeColumn(e.id, moveTasksTo: e.moveTasksTo)),
      ),
    );
    on<ProjectLabelSaved>(
      (e, emit) => _run(e, emit, () async {
        final int? id = e.id;
        if (id == null) {
          return _repo.addLabel(
            state.selectedId!,
            name: e.name,
            color: e.color ?? state.labels.length,
            description: e.description,
          );
        }
        await _repo.editLabel(
          id,
          name: e.name,
          color: e.color,
          description: e.description,
        );
        return id;
      }),
    );
    on<ProjectLabelMerged>(
      (e, emit) =>
          _run(e, emit, () => _done(_repo.mergeLabel(e.id, intoId: e.intoId))),
    );
    on<ProjectLabelDeleted>(
      (e, emit) => _run(e, emit, () => _done(_repo.removeLabel(e.id))),
    );
  }

  final ProjectRepo _repo;
  int _turn = 0;

  /// Loads the projects and the open one's columns and labels. Only the
  /// latest load is shown. [result] is reported together with it.
  Future<void> _load(
    Emitter<ProjectState> emit, {
    MutationResult? result,
    bool keepRecent = false,
  }) async {
    final int turn = ++_turn;
    final int? id = state.selectedId;
    try {
      final (
        List<Project> projects,
        List<BoardColumn> columns,
        List<Label> labels,
        List<int> recentIds,
      ) = await (
        _repo.getProjects(),
        id == null ? Future.value(<BoardColumn>[]) : _repo.getColumns(id),
        id == null ? Future.value(<Label>[]) : _repo.getLabels(id),
        keepRecent ? Future.value(state.recentIds) : _repo.getRecentIds(),
      ).wait;
      if (turn == _turn) {
        return emit(
          state.copyWith(
            loaded: true,
            failed: false,
            projects: projects,
            columns: columns,
            labels: labels,
            recentIds: recentIds,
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

  Future<void> _run(
    ProjectEvent e,
    Emitter<ProjectState> emit,
    Future<int?> Function() write,
  ) async {
    final MutationResult result = await runMutation(
      e.requestId,
      write,
      onUnexpected: addError,
    );
    if (result.ok) return _load(emit, result: result);
    emit(state.copyWith(result: result));
  }

  static Future<int?> _done(Future<void> write) async {
    await write;
    return null;
  }
}
