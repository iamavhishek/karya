import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/models/home_overview/home_overview.dart';
import 'package:task_manager/repositories/task/task_repo.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Overview for the home page. Created with that page.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required this._repo}) : super(const HomeState()) {
    on<HomeRefreshed>((e, emit) async {
      final int turn = ++_turn;
      HomeOverview overview = state.overview;
      try {
        overview = await _repo.getHome();
      } catch (error, stack) {
        // The projects still work, so keep what is there.
        addError(error, stack);
      }
      if (turn == _turn) emit(HomeState(loaded: true, overview: overview));
    });
  }

  final TaskRepo _repo;
  int _turn = 0;
}
