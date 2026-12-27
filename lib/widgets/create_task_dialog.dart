import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart' show QuillController;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/rich_text/rich_text_codec.dart';
import 'package:task_manager/widgets/rich_text/rich_text_editor.dart';
import 'package:task_manager/widgets/task_fields.dart';

/// Creates a task in the open project. From the board it goes into the
/// active sprint, so it shows up there.
Future<void> showCreateTaskDialog(BuildContext context) async {
  final int? projectId = context.read<ProjectBloc>().state.selectedId;
  if (projectId == null) return;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final ProjectView? view = RouteLocation(GoRouter.of(context).state.uri).view;
  final int? sprintId = view == ProjectView.board
      ? context.read<SprintBloc>().state.active?.id
      : null;
  final int? id = await showDialog<int>(
    context: context,
    builder: (_) => _CreateTaskDialog(projectId, sprintId),
  );
  if (id == null || !context.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Text('Task created'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: () {
            if (context.mounted) unawaited(context.openTask(projectId, id));
          },
        ),
      ),
    );
}

class _CreateTaskDialog extends StatefulWidget {
  const _CreateTaskDialog(this.projectId, this.sprintId);
  final int projectId;
  final int? sprintId;

  @override
  State<_CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<_CreateTaskDialog> {
  final _title = TextEditingController();
  final _description = QuillController.basic();
  late TaskDraft _draft = TaskDraft(
    type: TaskType.task,
    title: '',
    sprintId: widget.sprintId,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    // Lets a field that is still being typed in report its value.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final RichTextValue text = encodeRichText(_description.document);
    final TaskDraft draft = _draft.copyWith(
      title: _title.text,
      description: text.plain.isEmpty ? null : text.json,
      descriptionText: text.plain,
    );
    final MutationResult result = await sendMutation<TaskEvent, TaskState>(
      context.read<TaskBloc>(),
      (r) => TaskCreated(r, widget.projectId, draft),
    );
    if (!mounted) return;
    if (result.ok) return Navigator.of(context).pop(result.id);
    setState(() {
      _saving = false;
      _error = result.error;
    });
  }

  Future<void> _close() async {
    final bool empty =
        _title.text.trim().isEmpty &&
        encodeRichText(_description.document).plain.isEmpty;
    final bool leave =
        empty ||
        await confirm(
          context,
          title: 'Discard this task?',
          message: 'It has not been created yet.',
          action: 'Discard',
          danger: true,
        );
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope<int>(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_close());
    },
    child: SubmitShortcut(
      onSubmit: _save,
      child: AppDialog(
        title: 'Create task',
        width: 640,
        fullScreenOnCompact: true,
        actions: [
          TextButton(onPressed: _close, child: const Text('Cancel')),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Create task'),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            TextField(
              controller: _title,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Title',
                errorText: _error,
                errorMaxLines: 3,
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            // What the task is comes first; the details have good defaults.
            RichTextEditor(
              controller: _description,
              placeholder: 'Add a description',
              minHeight: 88,
            ),
            const SizedBox(height: 24),
            TaskFields(
              draft: _draft,
              onChanged: (change) => setState(() => _draft = change(_draft)),
            ),
          ],
        ),
      ),
    ),
  );
}
