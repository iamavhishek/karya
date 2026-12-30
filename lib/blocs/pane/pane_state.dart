part of 'pane_bloc.dart';

final class PaneState extends Equatable {
  const PaneState([this.shares = const {}]);

  /// Width of every resized pane, as a share of the room it is in.
  final Map<String, double> shares;

  @override
  List<Object?> get props => [shares];
}
