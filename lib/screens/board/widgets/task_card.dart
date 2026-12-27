import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// A task on the board. Without a [menu] it is only a picture (used while
/// dragging).
class TaskCard extends StatelessWidget {
  const TaskCard(this.task, {super.key, this.menu, this.suggested = false});

  /// Whether an agent suggests to change it.
  final bool suggested;
  final Task task;
  final List<PopupMenuEntry<VoidCallback>> Function()? menu;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final Task t = task;
    final List<PopupMenuEntry<VoidCallback>> Function()? menu = this.menu;
    // With only a title, priority and assignee fit in the first line, so more
    // cards are in sight.
    final bool plain =
        t.storyPoints == null &&
        t.subtaskCount == 0 &&
        t.checklistCount == 0 &&
        t.dueDate == null;
    return Material(
      color: c.surface,
      elevation: menu == null ? 8 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: menu == null ? null : () => context.openTask(t.projectId, t.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TypeIcon(t.type, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      t.key,
                      style: context.text.labelSmall?.copyWith(
                        decoration: t.resolvedAt == null
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (suggested)
                    Tooltip(
                      message: 'Change suggested',
                      child: Icon(
                        Icons.auto_awesome,
                        size: 14,
                        color: c.purple,
                      ),
                    ),
                  if (plain) ...[
                    const SizedBox(width: 8),
                    PriorityIcon(t.priority),
                    if (t.assignee != null) ...[
                      const SizedBox(width: 8),
                      MemberAvatar(t.assignee),
                    ],
                  ],
                  if (menu == null)
                    const SizedBox(height: 40)
                  else
                    MoreMenu(tooltip: 'Move ${t.key}', items: menu),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  t.title,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (t.parentTitle != null || t.labels.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    if (t.parentTitle case final parent?)
                      Pill(child: Text(parent)),
                    for (final l in t.labels) LabelChip(l),
                  ],
                ),
              ],
              if (!plain) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PriorityIcon(t.priority),
                          if (t.storyPoints case final points?)
                            Tooltip(
                              message: 'Story points',
                              child: Pill(child: Text('$points')),
                            ),
                          if (t.subtaskCount > 0)
                            Text(
                              '${t.subtaskDoneCount}/${t.subtaskCount} subtasks',
                              style: context.text.bodySmall,
                            ),
                          if (t.checklistCount > 0)
                            Tooltip(
                              message: 'Checklist',
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.checklist,
                                    size: 14,
                                    color: c.muted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${t.checklistDoneCount}/${t.checklistCount}',
                                    style: context.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          if (t.dueDate != null) DueLabel(t),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8, left: 4),
                      child: MemberAvatar(t.assignee),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
