import 'package:material_ui/material_ui.dart';

import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/shortcut_keys.dart';

Future<void> showShortcutsDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AppDialog(
    title: 'Keyboard shortcuts',
    width: 460,
    child: Column(
      children: [
        for (final (List<List<ShortcutKey>> ways, String action)
            in <(List<List<ShortcutKey>>, String)>[
              (
                const [
                  [ShortcutKey('C')],
                ],
                'Create task',
              ),
              (
                const [
                  [ShortcutKey('/')],
                  [ShortcutKey.command, ShortcutKey('K')],
                ],
                'Search',
              ),
              for (final v in ProjectView.values)
                (
                  [
                    [ShortcutKey('${v.index + 1}')],
                  ],
                  v.label,
                ),
              (
                const [
                  [ShortcutKey.command, ShortcutKey.enter],
                ],
                'Save the text or task you are writing',
              ),
              (
                const [
                  [ShortcutKey.command, ShortcutKey('Z')],
                ],
                'Undo the last task change',
              ),
              (
                const [
                  [ShortcutKey.escape],
                ],
                'Close the open task or dialog',
              ),
              (
                const [
                  [ShortcutKey('?')],
                ],
                'Show this list',
              ),
            ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: Text(action)),
                const SizedBox(width: 12),
                for (final (i, keys) in ways.indexed) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('or', style: context.text.bodySmall),
                    ),
                  ShortcutKeys(keys),
                ],
              ],
            ),
          ),
      ],
    ),
  ),
);
