import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';

/// The "…" button with more actions for one thing. Looks the same wherever
/// it is used and opens below itself.
class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key, required this.tooltip, required this.items});
  final String tooltip;
  final List<PopupMenuEntry<VoidCallback>> Function() items;

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: tooltip,
    icon: Icon(Icons.more_horiz, size: 20, color: context.colors.muted),
    position: PopupMenuPosition.under,
    onSelected: (run) => run(),
    itemBuilder: (_) => items(),
  );
}
