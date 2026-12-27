import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_theme.dart';

/// Decoration for text edited in place: no box until it is focused.
InputDecoration quietInput({required String hint}) => InputDecoration(
  hintText: hint,
  // The border adds 4 on each side.
  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
  enabledBorder: const OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppTheme.radius)),
    borderSide: BorderSide(color: Colors.transparent),
  ),
);

/// Text field that reports its text on Enter or when it loses focus.
/// Outside changes to [value] never overwrite text being typed.
class CommitTextField extends StatefulWidget {
  const CommitTextField({
    super.key,
    required this.value,
    required this.onCommit,
    this.decoration,
    this.style,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.allowEmpty = true,
  });

  final String value;
  final ValueChanged<String> onCommit;
  final InputDecoration? decoration;
  final TextStyle? style;
  final int? maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  /// When false, empty text goes back to [value].
  final bool allowEmpty;

  @override
  State<CommitTextField> createState() => _CommitTextFieldState();
}

class _CommitTextFieldState extends State<CommitTextField> {
  late final _controller = TextEditingController(text: widget.value);
  late final _focus = FocusNode()..addListener(_onFocus);

  @override
  void didUpdateWidget(CommitTextField old) {
    super.didUpdateWidget(old);
    // While someone types, their text stays. Untouched text follows, or the old
    // value would be written back when the field is left.
    final bool untouched = _controller.text == old.value;
    if ((!_focus.hasFocus || untouched) && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  void _onFocus() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    final String text = _controller.text.trim();
    if (text.isEmpty && !widget.allowEmpty) {
      _controller.text = widget.value;
    } else if (text != widget.value) {
      widget.onCommit(text);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    decoration: widget.decoration,
    style: widget.style,
    maxLines: widget.maxLines,
    keyboardType: widget.keyboardType,
    textInputAction: TextInputAction.done,
    inputFormatters: widget.inputFormatters,
    onSubmitted: (_) => _focus.unfocus(),
  );
}
