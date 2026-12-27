import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// One task in the backlog. Hides details as it gets narrower.
class BacklogRow extends StatelessWidget {
  const BacklogRow(this.task, {super.key, this.menu});
  final Task task;
  final List<PopupMenuEntry<VoidCallback>> Function()? menu;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Task t = task;
    final List<PopupMenuEntry<VoidCallback>> Function()? menu = this.menu;
    return Material(
      color: c.surface,
      elevation: menu == null ? 6 : 0,
      // On its own while it is dragged, otherwise part of its section's box.
      shape: menu == null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(color: c.border),
            )
          : Border(
              left: BorderSide(color: c.border),
              right: BorderSide(color: c.border),
              bottom: BorderSide(color: c.border),
            ),
      child: InkWell(
        onTap: menu == null ? null : () => context.openTask(t.projectId, t.id),
        child: LayoutBuilder(
          builder: (context, box) {
            // Larger text needs more room before the extra columns fit.
            final double width =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            final bool wide = width > 620;
            final bool showLabels = width > 900;
            return Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.only(left: 15, right: 1),
              child: Row(
                children: [
                  TypeIcon(t.type),
                  const SizedBox(width: 10),
                  if (wide)
                    // A common width lines the titles up.
                    Container(
                      constraints: const BoxConstraints(minWidth: 56),
                      padding: const EdgeInsets.only(right: 10),
                      child: Text(t.key, style: context.text.labelSmall),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.title,
                            maxLines: wide ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(
                              decoration: t.resolvedAt == null
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                          ),
                          if (!wide)
                            Text(
                              '${t.key} · ${t.column.name}',
                              overflow: TextOverflow.ellipsis,
                              style: context.text.labelSmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (wide) ...[
                    if (showLabels)
                      for (final l in t.labels.take(2))
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 110),
                            child: LabelChip(l),
                          ),
                        ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 130),
                      child: StatusPill(t.column),
                    ),
                    if (t.dueDate != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: DueLabel(t),
                      ),
                  ],
                  if (t.storyPoints case final points?)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Pill(child: Text('$points')),
                    ),
                  const SizedBox(width: 8),
                  PriorityIcon(t.priority),
                  const SizedBox(width: 8),
                  MemberAvatar(t.assignee),
                  if (menu != null)
                    MoreMenu(tooltip: 'Move ${t.key}', items: menu)
                  else
                    const SizedBox(width: 12),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
