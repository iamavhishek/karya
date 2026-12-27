import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/blocs/task_detail/task_detail_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/screens/task_detail/widgets/activity_section.dart';
import 'package:task_manager/screens/task_detail/widgets/checklist_section.dart';
import 'package:task_manager/screens/task_detail/widgets/children_section.dart';
import 'package:task_manager/screens/task_detail/widgets/links_section.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/commit_text_field.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/rich_text/rich_text_editor.dart';
import 'package:task_manager/widgets/rich_text/rich_text_form.dart';
import 'package:task_manager/widgets/select_field.dart';
import 'package:task_manager/widgets/task_badges.dart';
import 'package:task_manager/widgets/task_fields.dart';
import 'package:task_manager/widgets/undo_message.dart';

/// One task with all its fields. The shell slides it over the page.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});
  final int taskId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (c) =>
        TaskDetailBloc(repo: c.read(), taskId: taskId)
          ..add(const TaskDetailRefreshed()),
    child: _Refresh(
      child: BlocConsumer<TaskDetailBloc, TaskDetailState>(
        listenWhen: (a, b) => a.task != null && b.task == null,
        listener: (context, _) => context.closeTask(),
        buildWhen: (a, b) =>
            a.task != b.task || a.loaded != b.loaded || a.failed != b.failed,
        builder: (context, state) {
          if (!state.loaded) {
            return LoadingView(
              failed: state.failed,
              onRetry: () => context.read<TaskDetailBloc>().add(
                const TaskDetailRefreshed(),
              ),
            );
          }
          final Task? task = state.task;
          final int? projectId = context.select(
            (ProjectBloc b) => b.state.selectedId,
          );
          if (task == null || task.projectId != projectId) {
            return EmptyState(
              icon: Icons.search_off,
              title: 'Task not found',
              message: 'It may have been deleted.',
              action: FilledButton(
                onPressed: context.closeTask,
                child: const Text('Close'),
              ),
            );
          }
          return _TaskDetail(task);
        },
      ),
    ),
  );
}

/// Keeps the open task and the task list up to date with each other.
class _Refresh extends StatelessWidget {
  const _Refresh({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<TaskBloc, TaskState>(
        listenWhen: (a, b) => a.tasks != b.tasks || wroteData(a, b),
        listener: (context, _) =>
            context.read<TaskDetailBloc>().add(const TaskDetailRefreshed()),
      ),
      BlocListener<TaskDetailBloc, TaskDetailState>(
        listenWhen: wroteData,
        listener: (context, _) =>
            context.read<TaskBloc>().add(const TaskRefreshed()),
      ),
      // An accepted comment or proof does not change the task list.
      BlocListener<ProposalBloc, ProposalState>(
        listenWhen: wroteData,
        listener: (context, _) =>
            context.read<TaskDetailBloc>().add(const TaskDetailRefreshed()),
      ),
      BlocListener<AgentBloc, AgentState>(
        listenWhen: agentsWrote,
        listener: (context, _) =>
            context.read<TaskDetailBloc>().add(const TaskDetailRefreshed()),
      ),
    ],
    child: child,
  );
}

class _TaskDetail extends StatelessWidget {
  const _TaskDetail(this.task);
  final Task task;

  Future<bool> _edit(BuildContext context, DraftChange change) async {
    final MutationResult result = await context.send(
      context.read<TaskBloc>(),
      (r) => TaskEdited(r, task.id, change),
    );
    return result.ok;
  }

  void _copyKey(BuildContext context) {
    unawaited(Clipboard.setData(ClipboardData(text: task.key)));
    showMessage(context, '${task.key} copied');
  }

  Future<void> _delete(BuildContext context) async {
    final TaskBloc bloc = context.read<TaskBloc>();
    final bool sure = await confirm(
      context,
      title: 'Delete ${task.key}?',
      message: task.subtaskCount > 0
          ? 'Its ${plural(task.subtaskCount, 'subtask')} will be deleted '
                'too. You can undo this until you close the app.'
          : 'You can undo this until you close the app.',
      action: 'Delete',
      danger: true,
    );
    if (sure && context.mounted) {
      // Kept, because this panel closes when its task is gone.
      final BuildContext page = Navigator.of(
        context,
        rootNavigator: true,
      ).context;
      final MutationResult result = await context.send(
        bloc,
        (r) => TaskDeleted(r, task.id),
      );
      if (result.ok && page.mounted) page.showUndo('${task.key} deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 24);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
          child: Row(
            children: [
              TypeIcon(task.type),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  task.key,
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ),
              // Deleting is rare and final, so it is not next to Close.
              MoreMenu(
                tooltip: 'More actions',
                items: () => [
                  PopupMenuItem(
                    value: () => _copyKey(context),
                    child: const _MenuRow(Icons.copy, 'Copy key'),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: () => _delete(context),
                    child: const _MenuRow(
                      Icons.delete_outline,
                      'Delete task',
                      danger: true,
                    ),
                  ),
                ],
              ),
              IconButton(
                tooltip: 'Close task',
                icon: const Icon(Icons.close, size: 20),
                onPressed: context.closeTask,
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CommitTextField(
                  value: task.title,
                  allowEmpty: false,
                  maxLines: null,
                  style: context.text.titleLarge,
                  inputFormatters: [
                    FilteringTextInputFormatter.singleLineFormatter,
                    LengthLimitingTextInputFormatter(255),
                  ],
                  decoration: quietInput(hint: 'Title'),
                  onCommit: (v) => _edit(context, (d) => d.copyWith(title: v)),
                ),
                const SizedBox(height: 8),
                InlineFields(
                  child: TaskFields(
                    taskId: task.id,
                    draft: task.toDraft(),
                    onChanged: (change) => _edit(context, change),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 12, 0, 16),
                  child: Divider(),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Description(
                        task: task,
                        onSave: (json, plain) => _edit(
                          context,
                          (d) => d.copyWith(
                            description: json,
                            descriptionText: plain,
                          ),
                        ),
                      ),
                      gap,
                      ChecklistSection(task),
                      if (task.type != TaskType.subtask) ...[
                        gap,
                        ChildrenSection(task),
                      ],
                      gap,
                      LinksSection(task),
                      gap,
                      const ActivitySection(),
                      gap,
                      Text(
                        'Created ${formatDateTime(task.createdAt)}\n'
                        'Updated ${formatDateTime(task.updatedAt)}',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, {this.danger = false});
  final IconData icon;
  final String label;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color? color = danger ? context.colors.danger : null;
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}

class _Description extends StatefulWidget {
  const _Description({required this.task, required this.onSave});
  final Task task;
  final Future<bool> Function(String? json, String plain) onSave;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final String? json = widget.task.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Description', style: context.text.titleSmall),
            ),
            if (!_editing && json != null)
              TextButton(
                onPressed: () => setState(() => _editing = true),
                child: const Text('Edit'),
              ),
          ],
        ),
        if (_editing)
          RichTextForm(
            initialJson: json,
            allowEmpty: true,
            onSave: (v) =>
                widget.onSave(v.plain.isEmpty ? null : v.json, v.plain),
            onClose: () => setState(() => _editing = false),
          )
        else if (json != null)
          RichTextView(json)
        else ...[
          const SizedBox(height: 8),
          // As large as the text area it turns into.
          Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              onTap: () => setState(() => _editing = true),
              child: Container(
                height: 88,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: context.colors.border),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Text(
                  'Add a description',
                  style: TextStyle(color: context.colors.muted),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
