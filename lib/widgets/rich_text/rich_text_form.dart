import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/edit_guard.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/rich_text/rich_text_codec.dart';
import 'package:task_manager/widgets/rich_text/rich_text_editor.dart';

/// Rich text editor with Save and Cancel. Unsaved text is only thrown away
/// after asking, also when the user navigates elsewhere.
class RichTextForm extends StatefulWidget {
  const RichTextForm({
    super.key,
    this.initialJson,
    this.placeholder,
    this.saveLabel = 'Save',
    this.allowEmpty = false,
    required this.onSave,
    required this.onClose,
  });

  final String? initialJson;
  final String? placeholder;
  final String saveLabel;
  final bool allowEmpty;

  /// Returns true when stored; then [onClose] is called.
  final Future<bool> Function(RichTextValue value) onSave;
  final VoidCallback onClose;

  @override
  State<RichTextForm> createState() => _RichTextFormState();
}

class _RichTextFormState extends State<RichTextForm> {
  late final _controller = QuillController(
    document: decodeRichText(widget.initialJson),
    selection: const TextSelection.collapsed(offset: 0),
  );
  final _focus = FocusNode();
  late final String _initial;
  late final EditGuard _guard = context.read<EditGuard>();
  bool _saving = false;

  RichTextValue get _value => encodeRichText(_controller.document);

  @override
  void initState() {
    super.initState();
    _initial = _value.json;
    _guard.register(_confirmDiscard);
    // Not autofocus: that is ignored when the button that opened this form
    // still has the focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _guard.unregister(_confirmDiscard);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (_value.json == _initial) return true;
    return confirm(
      context,
      title: 'Discard your changes?',
      message: 'The text you wrote has not been saved.',
      action: 'Discard',
      danger: true,
    );
  }

  Future<void> _save() async {
    final RichTextValue value = _value;
    if (_saving) return;
    if (value.plain.isEmpty && !widget.allowEmpty) {
      return showMessage(context, 'Write something first');
    }
    setState(() => _saving = true);
    final bool stored = await widget.onSave(value);
    if (!mounted) return;
    if (stored) return widget.onClose();
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => SubmitShortcut(
    onSubmit: _save,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RichTextEditor(
          controller: _controller,
          placeholder: widget.placeholder,
          focusNode: _focus,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(widget.saveLabel),
            ),
            TextButton(
              onPressed: () async {
                if (await _confirmDiscard()) widget.onClose();
              },
              child: const Text('Cancel'),
            ),
          ],
        ),
      ],
    ),
  );
}
