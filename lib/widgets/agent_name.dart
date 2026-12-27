import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';

/// "Claude", marked as an agent.
class AgentName extends StatelessWidget {
  const AgentName(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.auto_awesome, size: 12, color: context.colors.purple),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          name,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(color: context.colors.purple),
        ),
      ),
    ],
  );
}
