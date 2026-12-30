part of 'pane_bloc.dart';

sealed class PaneEvent extends Equatable {
  const PaneEvent();
}

/// Panes got a new width, as a share of the room they are in.
final class PanesResized extends PaneEvent {
  const PanesResized(this.shares);
  final Map<String, double> shares;

  @override
  List<Object?> get props => [shares];
}

/// Panes go back to the width they have by themselves.
final class PanesReset extends PaneEvent {
  const PanesReset(this.panes);
  final Set<String> panes;

  @override
  List<Object?> get props => [panes];
}
