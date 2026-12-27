import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// A related task that opens on tap.
class TaskLinkRow extends StatelessWidget {
  const TaskLinkRow(this.task, {super.key, this.leading, this.trailing});
  final Task task;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.openTask(task.projectId, task.id),
    borderRadius: BorderRadius.circular(AppTheme.radius),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          leading ?? const SizedBox(width: 8),
          TypeIcon(task.type),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    decoration: task.resolvedAt == null
                        ? null
                        : TextDecoration.lineThrough,
                  ),
                ),
                Text(
                  '${task.key} · ${task.column.name}',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}
