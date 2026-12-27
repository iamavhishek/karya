import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/blocs/task_detail/task_detail_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task_link/task_link.dart';
import 'package:task_manager/screens/task_detail/widgets/task_link_row.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/task_picker_dialog.dart';

/// A link type as seen from one end.
enum _Relation {
  blocks('blocks', LinkType.blocks, false),
  blockedBy('is blocked by', LinkType.blocks, true),
  relates('relates to', LinkType.relates, false),
  duplicates('duplicates', LinkType.duplicates, false),
  duplicatedBy('is duplicated by', LinkType.duplicates, true);

  const _Relation(this.label, this.type, this.inverse);
  final String label;
  final LinkType type;
  final bool inverse;

  static _Relation of(LinkType type, {required bool isSource}) =>
      switch (type) {
        LinkType.blocks => isSource ? blocks : blockedBy,
        LinkType.relates => relates,
        LinkType.duplicates => isSource ? duplicates : duplicatedBy,
      };
}

/// Tasks linked to this one.
class LinksSection extends StatelessWidget {
  const LinksSection(this.task, {super.key});
  final Task task;

  Future<void> _add(BuildContext context, _Relation relation) async {
    final TaskDetailBloc bloc = context.read<TaskDetailBloc>();
    final ({Task? task})? picked = await showTaskPicker(
      context,
      title: '${task.key} ${relation.label}…',
      candidates: context
          .read<TaskBloc>()
          .state
          .tasks
          .where((t) => t.id != task.id)
          .toList(),
    );
    final Task? other = picked?.task;
    if (other == null || !context.mounted) return;
    await context.send(
      bloc,
      (r) =>
          TaskLinkAdded(r, other.id, relation.type, inverse: relation.inverse),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<(TaskLink, Task)> links = context.select(
      (TaskDetailBloc b) => b.state.links,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Linked tasks', style: context.text.titleSmall),
            ),
            PopupMenuButton<_Relation>(
              tooltip: 'Link a task',
              icon: const Icon(Icons.add_link, size: 20),
              onSelected: (r) => _add(context, r),
              itemBuilder: (_) => [
                for (final r in _Relation.values)
                  PopupMenuItem(value: r, child: Text('This task ${r.label}…')),
              ],
            ),
          ],
        ),
        if (links.isEmpty) Text('None', style: context.text.bodySmall),
        for (final relation in _Relation.values)
          for (final (i, (link, other))
              in links
                  .where(
                    (l) =>
                        _Relation.of(
                          l.$1.type,
                          isSource: l.$1.sourceId == task.id,
                        ) ==
                        relation,
                  )
                  .indexed) ...[
            if (i == 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(relation.label, style: context.text.labelSmall),
              ),
            TaskLinkRow(
              other,
              trailing: IconButton(
                tooltip: 'Remove link to ${other.key}',
                icon: const Icon(Icons.link_off, size: 18),
                onPressed: () => context.send(
                  context.read<TaskDetailBloc>(),
                  (r) => TaskLinkDeleted(r, link.id),
                ),
              ),
            ),
          ],
      ],
    );
  }
}
