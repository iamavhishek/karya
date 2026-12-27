import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/repositories/task/task_repo.dart';

part 'activity_event.dart';
part 'activity_state.dart';

/// Latest changes in one project. Created with the summary page.
class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  ActivityBloc({required this._repo, required this.projectId})
    : super(const ActivityState()) {
    on<ActivityRefreshed>((e, emit) async {
      final int turn = ++_turn;
      try {
        final List<(ActivityEntry, int, String, String)> entries = await _repo
            .getProjectActivity(projectId);
        if (turn == _turn) emit(ActivityState(entries: entries));
      } catch (error, stack) {
        addError(error, stack);
      }
    });
  }

  final TaskRepo _repo;
  final int projectId;
  int _turn = 0;
}
