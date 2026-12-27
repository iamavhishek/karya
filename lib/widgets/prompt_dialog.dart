import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';

/// Asks for a text. Stays open with a
/// message when [onSave] fails. Returns the saved row's id.
Future<int?> showPromptDialog(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  int lines = 1,
  String action = 'Save',
  required Future<MutationResult> Function(String text) onSave,
}) => showDialog<int>(
  context: context,
  builder: (_) => _PromptDialog(
    title: title,
    label: label,
    initial: initial,
    lines: lines,
    action: action,
    onSave: onSave,
  ),
);

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.label,
    required this.initial,
    required this.lines,
    required this.action,
    required this.onSave,
  });
  final String title;
  final String label;
  final String initial;
  final int lines;
  final String action;
  final Future<MutationResult> Function(String text) onSave;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  late final _text = TextEditingController(text: widget.initial);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final MutationResult result = await widget.onSave(_text.text);
    if (!mounted) return;
    if (result.ok) return Navigator.pop(context, result.id);
    setState(() {
      _saving = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) => SubmitShortcut(
    onSubmit: _save,
    child: AppDialog(
      title: widget.title,
      width: 400,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(widget.action),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          TextField(
            controller: _text,
            autofocus: true,
            minLines: widget.lines,
            maxLines: widget.lines == 1 ? 1 : 8,
            decoration: InputDecoration(
              labelText: widget.label,
              alignLabelWithHint: true,
            ),
            onSubmitted: (_) => _save(),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            Text(error, style: TextStyle(color: context.colors.danger)),
          ],
        ],
      ),
    ),
  );
}
