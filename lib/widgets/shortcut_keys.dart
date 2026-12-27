import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Keys as they are printed on the keyboard of the system the app runs on:
/// ⌘ K on a Mac, Ctrl + K on Windows and Linux.
class ShortcutKeys extends StatelessWidget {
  const ShortcutKeys(this.keys, {super.key, this.boxed = true, this.color});
  final List<ShortcutKey> keys;

  /// Whether each key is drawn as a key, or only its name is shown.
  final bool boxed;

  /// Replaces the usual text colour.
  final Color? color;

  Widget _key(BuildContext context, ShortcutKey key) {
    final TextStyle style = DefaultTextStyle.of(context).style;
    // Icons, because the text font does not have these symbols.
    final IconData? symbol = !isApple
        ? null
        : switch (key) {
            ShortcutKey.command => Icons.keyboard_command_key,
            ShortcutKey.enter => Icons.keyboard_return,
            _ => null,
          };
    final Widget face = symbol == null
        ? Text(key.label)
        : Icon(
            symbol,
            size: MediaQuery.textScalerOf(context)
                .scale((style.fontSize ?? 12) + 1),
            color: style.color,
          );
    // Equally high with a letter and with a symbol.
    return Stack(
      alignment: Alignment.center,
      children: [
        const Opacity(opacity: 0, child: Text('K')),
        face,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: keys.map((k) => k.spoken).join(' '),
    excludeSemantics: true,
    child: DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in keys.indexed) ...[
            // Macs write ⌘K, other systems Ctrl + K.
            if (i > 0)
              isApple
                  ? SizedBox(width: boxed ? 4 : 1)
                  : const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3),
                      child: Text('+'),
                    ),
            if (boxed)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 28),
                child: Pill(child: Builder(builder: (c) => _key(c, key))),
              )
            else
              Builder(builder: (c) => _key(c, key)),
          ],
        ],
      ),
    ),
  );
}
