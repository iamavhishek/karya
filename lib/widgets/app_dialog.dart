import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/breakpoints.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';

/// Dialog with a title, scrollable [child] and [actions]. Fills the screen
/// on phones when [fullScreenOnCompact] is set.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.width = 520,
    this.fullScreenOnCompact = false,
    this.scrollable = true,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final double width;
  final bool fullScreenOnCompact;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final compact =
        WindowSize.of(MediaQuery.sizeOf(context).width) == WindowSize.compact;
    final bool full = compact && fullScreenOnCompact;
    const padding = EdgeInsets.fromLTRB(20, 8, 20, 16);
    final body = Column(
      mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.text.titleLarge),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
        Flexible(
          fit: full ? FlexFit.tight : FlexFit.loose,
          child: scrollable
              ? SingleChildScrollView(padding: padding, child: child)
              : Padding(padding: padding, child: child),
        ),
        if (actions.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: actions,
            ),
          ),
        ],
      ],
    );
    if (full) return Dialog.fullscreen(child: SafeArea(child: body));
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: body,
      ),
    );
  }
}

/// Asks a yes/no question. False when dismissed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AppDialog(
        title: title,
        width: 420,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            autofocus: true,
            style: danger ? dangerButtonStyle(context) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
        child: Text(message),
      ),
    ) ??
    false;

ButtonStyle dangerButtonStyle(BuildContext context) => FilledButton.styleFrom(
  backgroundColor: context.colors.danger,
  foregroundColor: context.colors.background,
);

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

extension SendMutation on BuildContext {
  /// Sends a write to bloc [B] and reports a failure (or [success]) in a
  /// snackbar.
  Future<MutationResult> send<
    B extends Bloc<E, S>,
    E,
    S extends HasMutationResult
  >(B bloc, E Function(int requestId) make, {String? success}) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(this);
    final MutationResult result = await sendMutation<E, S>(bloc, make);
    final String? text = result.error ?? result.message ?? success;
    if (text != null && messenger.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
    return result;
  }
}
