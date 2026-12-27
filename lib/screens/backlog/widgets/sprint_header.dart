import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/screens/backlog/widgets/sprint_dialogs.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/more_menu.dart';

/// Title, totals and actions of a sprint, or of the backlog when null.
class SprintHeader extends StatelessWidget {
  const SprintHeader({
    super.key,
    required this.sprint,
    required this.tasks,
    required this.startBlocked,
  });
  final Sprint? sprint;
  final List<Task> tasks;

  /// Why the sprint cannot be started now; null when it can.
  final String? startBlocked;

  Future<void> _delete(BuildContext context, Sprint s) async {
    final SprintBloc bloc = context.read<SprintBloc>();
    final bool sure = await confirm(
      context,
      title: 'Delete ${s.name}?',
      message: 'Its tasks go back to the backlog.',
      action: 'Delete',
      danger: true,
    );
    if (sure && context.mounted) {
      await context.send(bloc, (r) => SprintDeleted(r, s.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Sprint? s = sprint;
    final int points = tasks.fold(0, (sum, t) => sum + (t.storyPoints ?? 0));
    final active = s?.state == SprintState.active;
    final String details = [
      plural(tasks.length, 'task'),
      plural(points, 'point'),
      if (s?.startDate != null && s?.endDate != null)
        '${formatDay(s!.startDate!)} – ${formatDay(s.endDate!)}',
    ].join(' · ');
    return Container(
      // The menu lines up with the menus of the rows below.
      padding: EdgeInsets.fromLTRB(14, 8, s == null ? 14 : 0, 8),
      decoration: BoxDecoration(
        color: context.colors.sunken,
        border: Border.all(color: context.colors.border),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTheme.radius),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s == null
                      ? 'Backlog'
                      : active
                      ? '${s.name} (active)'
                      : s.name,
                  style: context.text.titleSmall,
                ),
                Text(details, style: context.text.bodySmall),
                if (s != null && s.goal.isNotEmpty)
                  Text(
                    s.goal,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (s == null)
            OutlinedButton(
              onPressed: () =>
                  context.send(context.read<SprintBloc>(), SprintSaved.new),
              child: const Text('Create sprint'),
            )
          else ...[
            if (active)
              OutlinedButton(
                onPressed: () => showCompleteSprintDialog(context, s),
                child: const Text('Complete'),
              )
            else
              Tooltip(
                message: startBlocked ?? '',
                child: OutlinedButton(
                  onPressed: startBlocked == null
                      ? () => showStartSprintDialog(context, s)
                      : null,
                  child: const Text('Start'),
                ),
              ),
            MoreMenu(
              tooltip: 'Options for ${s.name}',
              items: () => [
                PopupMenuItem(
                  value: () => showEditSprintDialog(context, s),
                  child: const Text('Edit sprint'),
                ),
                if (!active)
                  PopupMenuItem(
                    value: () => _delete(context, s),
                    child: Text(
                      'Delete sprint',
                      style: TextStyle(color: context.colors.danger),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
