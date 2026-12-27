import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';

class TypeIcon extends StatelessWidget {
  const TypeIcon(this.type, {super.key, this.size = 18});
  final TaskType type;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    switch (type) {
      TaskType.epic => Icons.bolt,
      TaskType.story => Icons.bookmark,
      TaskType.task => Icons.check_box,
      TaskType.bug => Icons.bug_report,
      TaskType.subtask => Icons.account_tree,
    },
    size: size,
    color: context.colors.taskType(type),
    semanticLabel: type.displayName,
  );
}

class PriorityIcon extends StatelessWidget {
  const PriorityIcon(this.priority, {super.key, this.size = 18});
  final TaskPriority priority;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    switch (priority) {
      TaskPriority.highest => Icons.keyboard_double_arrow_up,
      TaskPriority.high => Icons.keyboard_arrow_up,
      TaskPriority.medium => Icons.drag_handle,
      TaskPriority.low => Icons.keyboard_arrow_down,
      TaskPriority.lowest => Icons.keyboard_double_arrow_down,
    },
    size: size,
    color: context.colors.priority(priority),
    semanticLabel: '${priority.displayName} priority',
  );
}

/// Initials on the member's colour; an outline when unassigned.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar(this.member, {super.key, this.size = 24, this.tip = true});
  final Member? member;
  final double size;

  /// Whether hovering shows the name.
  final bool tip;

  @override
  Widget build(BuildContext context) {
    final Member? m = member;
    if (m == null) {
      return Icon(
        Icons.account_circle_outlined,
        size: size,
        color: context.colors.muted.withValues(alpha: 0.6),
        semanticLabel: 'Unassigned',
      );
    }
    final List<String> words = m.name.trim().split(RegExp(r'\s+'));
    final String initials = words.take(2).map((w) => w.characters.first).join();
    final String name = m.active ? m.name : '${m.name} (deactivated)';
    final avatar = Semantics(
      label: name,
      excludeSemantics: true,
      child: Opacity(
        opacity: m.active ? 1 : 0.5,
        child: ColorBadge(
          color: m.color,
          text: initials.toUpperCase(),
          size: size,
          circle: true,
        ),
      ),
    );
    return tip ? Tooltip(message: name, child: avatar) : avatar;
  }
}

/// Short [text] on a palette colour.
class ColorBadge extends StatelessWidget {
  const ColorBadge({
    super.key,
    required this.color,
    required this.text,
    this.size = 24,
    this.circle = false,
  });

  /// Palette index.
  final int color;
  final String text;
  final double size;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.paletteAt(color),
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(size / 5),
    ),
    child: Text(
      text,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: size * 0.4,
        height: 1,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
  );
}

/// Small rounded box around [child].
class Pill extends StatelessWidget {
  const Pill({super.key, required this.child, this.color});
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color ?? context.colors.sunken,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: context.colors.border),
    ),
    child: DefaultTextStyle.merge(
      style: context.text.labelMedium,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: child,
    ),
  );
}

class LabelChip extends StatelessWidget {
  const LabelChip(this.label, {super.key});
  final Label label;

  @override
  Widget build(BuildContext context) => Pill(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorDot(AppColors.paletteAt(label.color)),
        const SizedBox(width: 5),
        Flexible(child: Text(label.name)),
      ],
    ),
  );
}

class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 8});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Column name with a dot for its category.
class StatusPill extends StatelessWidget {
  const StatusPill(this.column, {super.key});
  final BoardColumn column;

  @override
  Widget build(BuildContext context) => Pill(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorDot(context.colors.category(column.category)),
        const SizedBox(width: 5),
        Flexible(child: Text(column.name)),
      ],
    ),
  );
}

/// Column name and dot, without the box of a [StatusPill].
class StatusText extends StatelessWidget {
  const StatusText(this.column, {super.key});
  final BoardColumn column;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ColorDot(context.colors.category(column.category)),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          column.name,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall,
        ),
      ),
    ],
  );
}

/// Due date; overdue open tasks are marked in words and colour.
class DueLabel extends StatelessWidget {
  const DueLabel(this.task, {super.key});
  final Task task;

  @override
  Widget build(BuildContext context) {
    final DateTime? due = task.dueDate;
    if (due == null) return const SizedBox.shrink();
    final bool overdue = isOverdue(task);
    final bool today = task.resolvedAt == null && daysUntil(due) == 0;
    final Color color = overdue
        ? context.colors.danger
        : today
        ? context.colors.warning
        : context.colors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          overdue ? Icons.error_outline : Icons.event_outlined,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            overdue ? 'Overdue ${formatDay(due)}' : formatNearDay(due),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

bool isOverdue(Task t) =>
    t.dueDate != null && t.resolvedAt == null && daysUntil(t.dueDate!) < 0;
