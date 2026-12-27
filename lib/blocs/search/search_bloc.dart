import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/repositories/task/task_repo.dart';

part 'search_event.dart';
part 'search_state.dart';

/// Search over all active projects. Only the latest query shows results.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({required this._repo}) : super(const SearchState()) {
    on<SearchQueryChanged>((e, emit) async {
      final int turn = ++_turn;
      if (e.query.trim().isEmpty) return emit(const SearchState());
      emit(
        SearchState(
          status: SearchStatus.loading,
          query: e.query,
          results: state.results,
        ),
      );
      await Future<void>.delayed(debounce);
      if (turn != _turn) return;
      try {
        final List<Task> results = await _repo.search(e.query);
        if (turn != _turn) return;
        emit(
          SearchState(
            status: SearchStatus.ready,
            query: e.query,
            results: results,
          ),
        );
      } catch (error, stack) {
        addError(error, stack);
        if (turn != _turn) return;
        emit(SearchState(status: SearchStatus.failure, query: e.query));
      }
    });
  }

  static const Duration debounce = Duration(milliseconds: 200);

  final TaskRepo _repo;
  int _turn = 0;
}
