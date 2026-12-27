part of 'home_bloc.dart';

final class HomeState extends Equatable {
  const HomeState({this.loaded = false, this.overview = const HomeOverview()});

  final bool loaded;
  final HomeOverview overview;

  @override
  List<Object?> get props => [loaded, overview];
}
