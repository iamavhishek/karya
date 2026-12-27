// flutter_quill still needs the old library; see QuillThemeBridge.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/rich_text/rich_text_codec.dart';
import 'package:url_launcher/url_launcher.dart';

/// Gives flutter_quill our colours and font.
///
/// Quill still uses Flutter's built-in Material library, which has its own
/// Theme separate from material_ui's. Without this it is always light and
/// in Roboto.
class QuillThemeBridge extends StatelessWidget {
  const QuillThemeBridge({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final legacy.Brightness brightness = Theme.of(context).brightness;
    return legacy.Theme(
      data: legacy.ThemeData(
        brightness: brightness,
        fontFamily: AppTheme.fontFamily,
        canvasColor: c.surface,
        scaffoldBackgroundColor: c.surface,
        colorScheme:
            legacy.ColorScheme.fromSeed(
              seedColor: AppColors.light.accent,
              brightness: brightness,
            ).copyWith(
              primary: c.accent,
              onPrimary: c.onAccent,
              surface: c.surface,
              onSurface: c.text,
              error: c.danger,
            ),
      ),
      child: legacy.Material(
        type: legacy.MaterialType.transparency,
        child: DefaultTextStyle(
          style: Theme.of(context).textTheme.bodyMedium!,
          child: child,
        ),
      ),
    );
  }
}

Future<void> _openLink(String url) async {
  final Uri? uri = Uri.tryParse(url);
  if (uri != null && const {'http', 'https', 'mailto'}.contains(uri.scheme)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// Tab moves on to the next field, as everywhere else, so the keyboard does
/// not get stuck in the editor. It still indents lists and code.
KeyEventResult? _leaveOnTab(KeyEvent event, Node? line) {
  final HardwareKeyboard keys = HardwareKeyboard.instance;
  if (event is! KeyDownEvent ||
      event.logicalKey != LogicalKeyboardKey.tab ||
      keys.isControlPressed ||
      keys.isAltPressed ||
      keys.isMetaPressed) {
    return null;
  }
  final bool indents =
      line is Line &&
      (line.style.containsKey(Attribute.list.key) ||
          line.style.containsKey(Attribute.codeBlock.key));
  final FocusNode? focus = FocusManager.instance.primaryFocus;
  if (indents || focus == null) return null;
  keys.isShiftPressed ? focus.previousFocus() : focus.nextFocus();
  return KeyEventResult.handled;
}

/// Editable rich text with a formatting toolbar.
class RichTextEditor extends StatelessWidget {
  const RichTextEditor({
    super.key,
    required this.controller,
    this.placeholder,
    this.focusNode,
    this.minHeight = 120,
  });

  final QuillController controller;
  final String? placeholder;
  final FocusNode? focusNode;
  final double minHeight;

  @override
  Widget build(BuildContext context) => QuillThemeBridge(
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuillSimpleToolbar(
            controller: controller,
            config: const QuillSimpleToolbarConfig(
              // Its default colour covers our border.
              color: Colors.transparent,
              showClearFormat: false,
              multiRowsDisplay: false,
              showFontFamily: false,
              showFontSize: false,
              showInlineCode: false,
              showColorButton: false,
              showBackgroundColorButton: false,
              showIndent: false,
              showSearchButton: false,
              showSubscript: false,
              showSuperscript: false,
              showUndo: false,
              showRedo: false,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: QuillEditor.basic(
              controller: controller,
              focusNode: focusNode,
              config: QuillEditorConfig(
                scrollable: false,
                minHeight: minHeight,
                placeholder: placeholder,
                customStyles: DefaultStyles(
                  placeHolder: DefaultTextBlockStyle(
                    context.text.bodyMedium!.copyWith(
                      color: context.colors.muted,
                    ),
                    HorizontalSpacing.zero,
                    VerticalSpacing.zero,
                    VerticalSpacing.zero,
                    null,
                  ),
                ),
                // The only way to handle Tab before the editor does.
                // ignore: experimental_member_use
                onKeyPressed: _leaveOnTab,
                onLaunchUrl: _openLink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Read-only rich text from stored Delta JSON.
class RichTextView extends StatefulWidget {
  const RichTextView(this.json, {super.key});
  final String json;

  @override
  State<RichTextView> createState() => _RichTextViewState();
}

class _RichTextViewState extends State<RichTextView> {
  late QuillController _controller = _create();

  QuillController _create() => QuillController(
    document: decodeRichText(widget.json),
    selection: const TextSelection.collapsed(offset: 0),
    readOnly: true,
  );

  @override
  void didUpdateWidget(RichTextView old) {
    super.didUpdateWidget(old);
    if (old.json == widget.json) return;
    final QuillController previous = _controller;
    _controller = _create();
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => QuillThemeBridge(
    child: QuillEditor.basic(
      key: ObjectKey(_controller),
      controller: _controller,
      config: const QuillEditorConfig(
        scrollable: false,
        showCursor: false,
        onLaunchUrl: _openLink,
      ),
    ),
  );
}
