import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/widgets/app_dialog.dart';

extension UndoContext on BuildContext {
  /// Reverses the last task change and says what that was.
  Future<void> undoLastChange() async {
    final TaskBloc bloc = read<TaskBloc>();
    if (bloc.state.projectId == null) return;
    await send(bloc, TaskUndone.new);
  }

  /// Shows [text] with an Undo button. Works after this widget is gone.
  void showUndo(String text) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(this);
    final BuildContext app = Navigator.of(this, rootNavigator: true).context;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (app.mounted) unawaited(app.undoLastChange());
            },
          ),
        ),
      );
  }
}
