part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();
}

/// Loads the overview, at the start and after a change made elsewhere.
final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();

  @override
  List<Object?> get props => [];
}
