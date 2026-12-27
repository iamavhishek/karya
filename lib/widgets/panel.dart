import 'package:material_ui/material_ui.dart';

import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';

/// Titled card.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.title,
    required this.child,
    this.lines = false,
  });
  final String title;
  final Widget child;

  /// Whether [child] is made of [PressLine]s, which bring their own space at
  /// the sides so that their highlight reaches past the text.
  final bool lines;

  /// Space between the edge of a [PressLine] and its text.
  static const lineInset = EdgeInsets.symmetric(horizontal: 8);

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.border),
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: lineInset,
          child: Text(title, style: context.text.titleMedium),
        ),
        const SizedBox(height: 8),
        if (lines) child else Padding(padding: lineInset, child: child),
      ],
    ),
  );
}

/// Line that can be pressed. The rounded highlight reaches a little past the
/// text on both sides instead of ending right at it.
class PressLine extends StatelessWidget {
  const PressLine({
    super.key,
    required this.onTap,
    required this.child,
    this.minHeight = 0,
  });
  final VoidCallback onTap;
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(padding: Panel.lineInset, child: child),
      ),
    ),
  );
}

/// Line in a [Panel] that opens a task.
class TaskLine extends StatelessWidget {
  const TaskLine({
    super.key,
    required this.projectId,
    required this.taskId,
    required this.title,
    this.subtitle,
    this.leading,
    this.footer,
    this.trailing,
  });
  final int projectId;
  final int taskId;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? footer;

  /// At the end of the line.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => PressLine(
    onTap: () => context.openTask(projectId, taskId),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle case final subtitle?)
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ?footer,
              ],
            ),
          ),
          if (trailing case final trailing?) ...[
            const SizedBox(width: 16),
            trailing,
          ],
        ],
      ),
    ),
  );
}
