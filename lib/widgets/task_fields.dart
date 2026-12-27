import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/services/notification/notification_service.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/commit_text_field.dart';
import 'package:task_manager/widgets/label_picker_dialog.dart';
import 'package:task_manager/widgets/member_dialog.dart';
import 'package:task_manager/widgets/select_field.dart';
import 'package:task_manager/widgets/task_badges.dart';
import 'package:task_manager/widgets/task_picker_dialog.dart';

typedef DraftChange = TaskDraft Function(TaskDraft current);

/// Everything about a task except title and description. Used by the
/// create dialog and the details panel; each edit is reported as a change
/// to apply to the current draft.
class TaskFields extends StatelessWidget {
  const TaskFields({
    super.key,
    required this.draft,
    required this.onChanged,
    this.taskId,
  });

  final TaskDraft draft;
  final ValueChanged<DraftChange> onChanged;

  /// The task being edited; null while creating.
  final int? taskId;

  Future<({int? id})?> _pickParent(BuildContext context, TaskType type) async {
    final List<Task> tasks = context.read<TaskBloc>().state.tasks;
    final subtask = type == TaskType.subtask;
    final ({Task? task})? picked = await showTaskPicker(
      context,
      title: subtask ? 'Choose the parent task' : 'Choose an epic',
      allowNone: !subtask,
      candidates: tasks
          .where(
            (t) =>
                t.id != taskId &&
                (subtask
                    ? t.type != TaskType.epic && t.type != TaskType.subtask
                    : t.type == TaskType.epic),
          )
          .toList(),
    );
    return picked == null ? null : (id: picked.task?.id);
  }

  Future<void> _changeType(BuildContext context, TaskType type) async {
    if (type == TaskType.subtask) {
      final ({int? id})? parent = await _pickParent(context, type);
      if (parent == null) return;
      onChanged((d) => d.copyWith(type: type, parentId: parent.id));
      return;
    }
    final bool keepParent =
        type != TaskType.epic && draft.type != TaskType.subtask;
    onChanged(
      (d) => d.copyWith(type: type, parentId: keepParent ? d.parentId : null),
    );
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final now = DateTime.now();
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: draft.dueDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
    );
    if (day != null) onChanged((d) => d.copyWith(dueDate: day));
  }

  Future<void> _pickReminder(BuildContext context) async {
    final NotificationService notifications = context
        .read<NotificationService>();
    final now = DateTime.now();
    final DateTime? current = draft.reminderAt;
    final DateTime initial = current != null && current.isAfter(now)
        ? current
        : now.add(const Duration(hours: 1));
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (day == null || !context.mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !context.mounted) return;
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (!at.isAfter(DateTime.now())) {
      return showMessage(context, 'Choose a time in the future');
    }
    onChanged((d) => d.copyWith(reminderAt: at));
    final bool allowed = await notifications.requestPermission();
    if (!context.mounted) return;
    if (!allowed) {
      showMessage(
        context,
        'Reminder saved, but notifications are turned off for this app. '
        'Allow them in your system settings.',
      );
    } else if (LocalNotificationService.onlyWhileOpen) {
      showMessage(
        context,
        'On this device reminders only appear while the app is open.',
      );
    }
  }

  static Widget _pointsField(
    BuildContext context,
    Widget Function(InputDecoration decoration) field,
  ) => InlineFields.of(context)
      ? Padding(
          padding: const EdgeInsets.only(left: 8),
          child: MergeSemantics(
            child: InlineRow(
              label: 'Story points',
              // Moved left by its padding, so the text lines up with the rows.
              child: Transform.translate(
                offset: const Offset(-8, 0),
                child: field(quietInput(hint: 'None')),
              ),
            ),
          ),
        )
      : field(
          const InputDecoration(
            labelText: 'Story points',
            hintText: 'None',
            floatingLabelBehavior: FloatingLabelBehavior.always,
            constraints: BoxConstraints(minHeight: 48),
          ),
        );

  @override
  Widget build(BuildContext context) {
    final ProjectState project = context.watch<ProjectBloc>().state;
    final SprintBlocState sprints = context.watch<SprintBloc>().state;
    final MemberDirectory people = context.select(
      (MemberBloc b) => b.state.directory,
    );
    final TaskDraft d = draft;
    final Task? parent = context.select(
      (TaskBloc b) => b.state.byId(d.parentId),
    );
    final int? columnId =
        d.columnId ??
        project.columns
            .where((c) => c.category == ColumnCategory.todo)
            .firstOrNull
            ?.id;
    final Sprint? sprint = sprints.byId(d.sprintId);
    final String names = project.labels
        .where((l) => d.labelIds.contains(l.id))
        .map((l) => l.name)
        .join(', ');

    /// Someone who may no longer be chosen stays visible where they are.
    List<SelectOption<int?>> choices(int? current, String none) {
      final List<Member> found = people.assignable(project.selectedId);
      final Member? kept = people.byId(current);
      return [
        (value: null, label: none, icon: const MemberAvatar(null, size: 20)),
        for (final m in [
          ...found,
          if (kept != null && !found.contains(kept)) kept,
        ])
          (
            value: m.id,
            label: m.id == people.meId ? '${m.name} (you)' : m.name,
            icon: MemberAvatar(m, size: 20),
          ),
      ];
    }

    Widget clear(String what, DraftChange change) => IconButton(
      tooltip: 'Clear $what',
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.close),
      onPressed: () => onChanged(change),
    );
    Widget text(String? value) =>
        Text(value ?? 'None', maxLines: 1, overflow: TextOverflow.ellipsis);

    final fields = <Widget>[
      SelectField<TaskType>(
        label: 'Type',
        value: d.type,
        options: [
          for (final t in TaskType.values)
            (value: t, label: t.displayName, icon: TypeIcon(t)),
        ],
        onChanged: (t) => _changeType(context, t),
      ),
      SelectField<int?>(
        label: 'Status',
        value: columnId,
        options: [
          for (final c in project.columns)
            (
              value: c.id,
              label: c.name,
              icon: ColorDot(context.colors.category(c.category), size: 10),
            ),
        ],
        onChanged: (id) => onChanged((d) => d.copyWith(columnId: id)),
      ),
      SelectField<TaskPriority>(
        label: 'Priority',
        value: d.priority,
        options: [
          for (final p in TaskPriority.values.reversed)
            (value: p, label: p.displayName, icon: PriorityIcon(p)),
        ],
        onChanged: (p) => onChanged((d) => d.copyWith(priority: p)),
      ),
      SelectField<int?>(
        label: 'Assignee',
        value: d.assigneeId,
        options: choices(d.assigneeId, 'Unassigned'),
        onChanged: (id) => onChanged((d) => d.copyWith(assigneeId: id)),
        actionLabel: 'New person',
        onAction: () async {
          final int? id = await showMemberDialog(
            context,
            projectId: project.selectedId,
          );
          if (id != null) onChanged((d) => d.copyWith(assigneeId: id));
        },
      ),
      // While creating it is the person who creates the task.
      if (taskId != null)
        SelectField<int?>(
          label: 'Reporter',
          value: d.reporterId,
          options: choices(d.reporterId, 'None'),
          onChanged: (id) => onChanged((d) => d.copyWith(reporterId: id)),
        ),
      if (d.type != TaskType.epic)
        FieldFrame(
          label: d.type == TaskType.subtask ? 'Parent' : 'Epic',
          icon: Icons.search,
          onTap: () async {
            final ({int? id})? picked = await _pickParent(context, d.type);
            if (picked != null) {
              onChanged((d) => d.copyWith(parentId: picked.id));
            }
          },
          child: text(parent == null ? null : '${parent.key} ${parent.title}'),
        ),
      if (d.type != TaskType.epic && d.type != TaskType.subtask)
        SelectField<int?>(
          label: 'Sprint',
          value: d.sprintId,
          options: [
            (value: null, label: 'Backlog', icon: null),
            for (final s in sprints.open)
              (value: s.id, label: s.name, icon: null),
            if (sprint != null && sprint.state == SprintState.completed)
              (value: sprint.id, label: sprint.name, icon: null),
          ],
          onChanged: (id) => onChanged((d) => d.copyWith(sprintId: id)),
        ),
      FieldFrame(
        label: 'Labels',
        icon: Icons.sell_outlined,
        onTap: () async {
          final List<int>? ids = await showLabelPicker(context, d.labelIds);
          if (ids != null) onChanged((d) => d.copyWith(labelIds: ids));
        },
        child: text(names.isEmpty ? null : names),
      ),
      _pointsField(
        context,
        (decoration) => CommitTextField(
          value: d.storyPoints?.toString() ?? '',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          decoration: decoration,
          onCommit: (v) =>
              onChanged((d) => d.copyWith(storyPoints: int.tryParse(v))),
        ),
      ),
      FieldFrame(
        label: 'Due date',
        icon: Icons.calendar_today_outlined,
        onTap: () => _pickDueDate(context),
        trailing: d.dueDate == null
            ? null
            : clear('due date', (d) => d.copyWith(dueDate: null)),
        child: text(d.dueDate == null ? null : formatNearDay(d.dueDate!)),
      ),
      FieldFrame(
        label: 'Reminder',
        icon: Icons.notifications_none,
        onTap: () => _pickReminder(context),
        trailing: d.reminderAt == null
            ? null
            : clear('reminder', (d) => d.copyWith(reminderAt: null)),
        child: text(
          d.reminderAt == null ? null : formatDateTime(d.reminderAt!),
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final double scale = MediaQuery.textScalerOf(context).scale(1);
        final bool inline = InlineFields.of(context);
        final columns = box.maxWidth / scale >= (inline ? 560 : 340) ? 2 : 1;
        final double width = (box.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: inline ? 0 : 16,
          children: [for (final f in fields) SizedBox(width: width, child: f)],
        );
      },
    );
  }
}
