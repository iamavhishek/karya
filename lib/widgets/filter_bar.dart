import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_filter.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/motion.dart';

/// Filters shared by board, backlog and list. Scrolls sideways when the
/// window is narrow.
class FilterBar extends StatefulWidget {
  const FilterBar({super.key, this.leading = const []});
  final List<Widget> leading;

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  late final _text = TextEditingController(
    text: context.read<TaskBloc>().state.filter.text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(TaskFilter filter) =>
      context.read<TaskBloc>().add(TaskFilterChanged(filter));

  Widget _menu<T>(
    String label,
    Set<T> selected,
    List<(T, String)> options,
    ValueChanged<Set<T>> onChanged,
  ) => MenuAnchor(
    menuChildren: [
      for (final (value, name) in options)
        CheckboxMenuButton(
          closeOnActivate: false,
          value: selected.contains(value),
          onChanged: (on) => onChanged(
            on ?? false ? {...selected, value} : ({...selected}..remove(value)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(name, overflow: TextOverflow.ellipsis),
          ),
        ),
      if (options.isEmpty)
        const Padding(padding: EdgeInsets.all(12), child: Text('None yet')),
    ],
    builder: (context, controller, _) => OutlinedButton(
      style: _style(context, on: selected.isNotEmpty),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(selected.isEmpty ? label : '$label (${selected.length})'),
          const SizedBox(width: 4),
          TurningArrow(open: controller.isOpen),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final TaskFilter filter = context.select((TaskBloc b) => b.state.filter);
    final List<Task> epics = context.select((TaskBloc b) => b.state.epics);
    final MemberDirectory people = context.select(
      (MemberBloc b) => b.state.directory,
    );
    final (int? projectId, List<Task> tasks) = context.select(
      (TaskBloc b) => (b.state.projectId, b.state.tasks),
    );
    // Whoever can get tasks here, and whoever still has some.
    final Set<int?> assigned = {for (final t in tasks) t.assigneeId};
    final List<Member> assignable = people.assignable(projectId);
    final List<Member> members = [
      ...assignable,
      for (final m in people.members)
        if (assigned.contains(m.id) && !assignable.contains(m)) m,
    ];
    final int? me = people.meId;
    final bool onlyMine = setEquals(filter.assigneeIds, {me});
    final List<Label> labels = context.select(
      (ProjectBloc b) => b.state.labels,
    );
    final items = <Widget>[
      ...widget.leading,
      SizedBox(
        width: 190,
        child: TextField(
          controller: _text,
          decoration: const InputDecoration(
            hintText: 'Filter tasks',
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            prefixIcon: Icon(Icons.filter_list, size: 18),
          ),
          onChanged: (v) => _set(filter.copyWith(text: v)),
        ),
      ),
      if (me != null)
        FilterToggle(
          label: 'My tasks',
          selected: onlyMine,
          onChanged: (on) =>
              _set(filter.copyWith(assigneeIds: on ? {me} : const {})),
        ),
      _menu<TaskType>('Type', filter.types, [
        for (final t in TaskType.values) (t, t.displayName),
      ], (v) => _set(filter.copyWith(types: v))),
      _menu<TaskPriority>('Priority', filter.priorities, [
        for (final p in TaskPriority.values.reversed) (p, p.displayName),
      ], (v) => _set(filter.copyWith(priorities: v))),
      _menu<int?>('Assignee', filter.assigneeIds, [
        (null, 'Unassigned'),
        for (final m in members) (m.id, m.name),
      ], (v) => _set(filter.copyWith(assigneeIds: v))),
      _menu<int>('Label', filter.labelIds, [
        for (final l in labels) (l.id, l.name),
      ], (v) => _set(filter.copyWith(labelIds: v))),
      _menu<int>(
        'Epic',
        {?filter.epicId},
        [for (final e in epics) (e.id, e.title)],
        // One epic at a time: the newly ticked one wins.
        (v) => _set(
          filter.copyWith(
            epicId: v.where((id) => id != filter.epicId).firstOrNull,
          ),
        ),
      ),
      _menu<TaskGap>('Missing', filter.missing, [
        for (final g in TaskGap.values) (g, g.displayName),
      ], (v) => _set(filter.copyWith(missing: v))),
      if (!filter.isEmpty)
        TextButton(
          onPressed: () {
            _text.clear();
            _set(const TaskFilter());
          },
          child: const Text('Clear'),
        ),
    ];
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            for (final item in items)
              Padding(padding: const EdgeInsets.only(right: 8), child: item),
          ],
        ),
      ),
    );
  }
}

ButtonStyle? _style(BuildContext context, {required bool on}) => on
    ? OutlinedButton.styleFrom(backgroundColor: context.colors.accentSoft)
    : null;

/// Filter that is on or off. Looks like the filter menus next to it.
class FilterToggle extends StatelessWidget {
  const FilterToggle({
    super.key,
    required this.label,
    required this.selected,
    required this.onChanged,
  });
  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: OutlinedButton(
      style: _style(context, on: selected),
      onPressed: () => onChanged(!selected),
      child: Text(label),
    ),
  );
}
