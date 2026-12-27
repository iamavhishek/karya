import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/edit_guard.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';

/// Fields on a page with a Save button below them. Asks before the page is
/// left while something is [changed].
class SaveForm extends StatefulWidget {
  const SaveForm({
    super.key,
    required this.changed,
    required this.onSave,
    required this.onReset,
    this.action = 'Save changes',
    this.saved = 'Saved',
    required this.child,
  });

  final bool changed;
  final Future<MutationResult> Function() onSave;

  /// Puts the stored values back.
  final VoidCallback onReset;
  final String action;
  final String saved;
  final Widget child;

  @override
  State<SaveForm> createState() => _SaveFormState();
}

class _SaveFormState extends State<SaveForm> {
  late final EditGuard _guard = context.read<EditGuard>();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _guard.register(_mayLeave);
  }

  @override
  void dispose() {
    _guard.unregister(_mayLeave);
    super.dispose();
  }

  Future<bool> _mayLeave() async =>
      !widget.changed ||
      !mounted ||
      await confirm(
        context,
        title: 'Discard your changes?',
        message: 'They have not been saved.',
        action: 'Discard',
        danger: true,
      );

  Future<void> _save() async {
    if (_saving || !widget.changed) return;
    setState(() => _saving = true);
    final MutationResult result = await widget.onSave();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = result.error;
    });
    if (result.ok) showMessage(context, widget.saved);
  }

  @override
  Widget build(BuildContext context) => SubmitShortcut(
    onSubmit: _save,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.child,
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Text(error, style: TextStyle(color: context.colors.danger)),
        ],
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: widget.changed && !_saving ? _save : null,
              child: Text(widget.action),
            ),
            if (widget.changed)
              TextButton(
                onPressed: () {
                  widget.onReset();
                  setState(() => _error = null);
                },
                child: const Text('Discard'),
              ),
          ],
        ),
      ],
    ),
  );
}
