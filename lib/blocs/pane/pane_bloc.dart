import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'pane_event.dart';
part 'pane_state.dart';

/// How wide the user made the parts of the window, until the app closes.
class PaneBloc extends Bloc<PaneEvent, PaneState> {
  PaneBloc() : super(const PaneState()) {
    on<PanesResized>(
      (e, emit) => emit(PaneState({...state.shares, ...e.shares})),
    );
    on<PanesReset>(
      (e, emit) => emit(
        PaneState({
          for (final MapEntry(:key, :value) in state.shares.entries)
            if (!e.panes.contains(key)) key: value,
        }),
      ),
    );
  }
}
