import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether shortcuts use the Apple keyboard. In a browser this is the system
/// that the browser runs on.
bool get isApple =>
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// Whether to mention keyboard shortcuts: not on phones and tablets.
bool get hasKeyboard =>
    defaultTargetPlatform != TargetPlatform.android &&
    defaultTargetPlatform != TargetPlatform.iOS;

/// A key in a shortcut. Show it with `ShortcutKeys`.
class ShortcutKey {
  /// A key with a letter, digit or sign on it.
  const ShortcutKey(this._name);
  final String _name;

  /// Combined with letters: ⌘ on a Mac, Ctrl elsewhere.
  static const command = ShortcutKey('Ctrl');
  static const enter = ShortcutKey('Enter');
  static const escape = ShortcutKey('Esc');

  /// What is printed on the key where it has no symbol.
  String get label => isApple && this == escape ? 'esc' : _name;

  /// For screen readers.
  String get spoken => switch (this) {
    command => isApple ? 'Command' : 'Control',
    enter => isApple ? 'Return' : 'Enter',
    escape => 'Escape',
    _ => _name,
  };
}

/// "Create task (C)" where there is a keyboard, otherwise "Create task".
String withShortcut(String label, String keys) =>
    hasKeyboard ? '$label ($keys)' : label;

/// Runs [onSubmit] on Cmd/Ctrl + Enter, for forms where Enter alone adds a
/// line.
class SubmitShortcut extends StatelessWidget {
  const SubmitShortcut({
    super.key,
    required this.onSubmit,
    required this.child,
  });
  final VoidCallback onSubmit;
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.enter, meta: true): onSubmit,
      const SingleActivator(LogicalKeyboardKey.enter, control: true): onSubmit,
    },
    child: child,
  );
}
