import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_filter.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/label_dialog.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/select_field.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Labels of [project], with how often they are used.
class LabelSettings extends StatefulWidget {
  const LabelSettings(this.project, {super.key});
  final Project project;

  @override
  State<LabelSettings> createState() => _LabelSettingsState();
}

class _LabelSettingsState extends State<LabelSettings> {
  String _search = '';

  Future<void> _delete(Label label, int uses) async {
    final ProjectBloc bloc = context.read<ProjectBloc>();
    final bool sure = await confirm(
      context,
      title: 'Delete "${label.name}"?',
      message: uses == 0
          ? 'No task uses it.'
          : 'It is removed from ${plural(uses, 'task')}. To keep them '
                'grouped, merge it into another label instead.',
      action: 'Delete',
      danger: true,
    );
    if (sure && mounted) {
      await context.send(
        bloc,
        (r) => ProjectLabelDeleted(r, label.id),
        success: 'Label deleted',
      );
    }
  }

  Future<void> _merge(Label label, List<Label> all, int uses) async {
    final ProjectBloc bloc = context.read<ProjectBloc>();
    final int? into = await showDialog<int>(
      context: context,
      builder: (_) => _MergeDialog(
        label,
        uses,
        all.where((l) => l.id != label.id).toList(),
      ),
    );
    if (into != null && mounted) {
      await context.send(
        bloc,
        (r) => ProjectLabelMerged(r, label.id, intoId: into),
        success: 'Labels merged',
      );
    }
  }

  Future<void> _showTasks(Label label) async {
    context.read<TaskBloc>().add(
      TaskFilterChanged(TaskFilter(labelIds: {label.id})),
    );
    await context.goGuarded(
      RoutePath.view(widget.project.id, ProjectView.list),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Label> labels = context.select(
      (ProjectBloc b) => b.state.labels,
    );
    final List<Task> tasks = context.select((TaskBloc b) => b.state.tasks);
    if (labels.isEmpty) {
      return EmptyState(
        icon: Icons.sell_outlined,
        title: 'No labels yet',
        message:
            'Labels group tasks across types and sprints, like "design" or '
            '"waiting for customer".',
        action: FilledButton(
          onPressed: () => showLabelDialog(context),
          child: const Text('Create a label'),
        ),
      );
    }
    final uses = <int, int>{};
    for (final Task t in tasks) {
      for (final Label l in t.labels) {
        uses[l.id] = (uses[l.id] ?? 0) + 1;
      }
    }
    final String search = _search.trim().toLowerCase();
    final List<Label> shown = labels
        .where(
          (l) => '${l.name} ${l.description}'.toLowerCase().contains(search),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: 'Find a label',
            prefixIcon: Icon(Icons.search, size: 18),
          ),
          onChanged: (v) => setState(() => _search = v),
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No label matches "$_search".',
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          )
        else
          RowCard(
            children: [
              for (final l in shown)
                InkWell(
                  onTap: () => showLabelDialog(context, label: l),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        ColorDot(AppColors.paletteAt(l.color), size: 14),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.name,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.labelLarge,
                              ),
                              if (l.description.isNotEmpty)
                                Text(
                                  l.description,
                                  style: context.text.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if ((uses[l.id] ?? 0) == 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'Not used',
                              style: context.text.bodySmall,
                            ),
                          )
                        else
                          TextButton(
                            onPressed: () => _showTasks(l),
                            child: Text(plural(uses[l.id]!, 'task')),
                          ),
                        MoreMenu(
                          tooltip: 'Options for ${l.name}',
                          items: () => [
                            PopupMenuItem(
                              value: () => showLabelDialog(context, label: l),
                              child: const Text('Edit'),
                            ),
                            if (labels.length > 1)
                              PopupMenuItem(
                                value: () => _merge(l, labels, uses[l.id] ?? 0),
                                child: const Text('Merge into another'),
                              ),
                            PopupMenuItem(
                              value: () => _delete(l, uses[l.id] ?? 0),
                              child: Text(
                                'Delete',
                                style: TextStyle(color: context.colors.danger),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _MergeDialog extends StatefulWidget {
  const _MergeDialog(this.label, this.uses, this.others);
  final Label label;
  final int uses;
  final List<Label> others;

  @override
  State<_MergeDialog> createState() => _MergeDialogState();
}

class _MergeDialogState extends State<_MergeDialog> {
  late int _into = widget.others.first.id;

  @override
  Widget build(BuildContext context) => AppDialog(
    title: 'Merge "${widget.label.name}"',
    width: 420,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _into),
        child: const Text('Merge'),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Its ${plural(widget.uses, 'task')} get the other label, and '
          '"${widget.label.name}" is deleted.',
        ),
        const SizedBox(height: 16),
        SelectField<int>(
          label: 'Merge into',
          value: _into,
          options: [
            for (final l in widget.others)
              (
                value: l.id,
                label: l.name,
                icon: ColorDot(AppColors.paletteAt(l.color), size: 10),
              ),
          ],
          onChanged: (id) => setState(() => _into = id),
        ),
      ],
    ),
  );
}
