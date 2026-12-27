import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/blocs/task_detail/task_detail_bloc.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/agent_name.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/link_text.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/prompt_dialog.dart';

/// What must be true before the task is done, with the proof for it.
class ChecklistSection extends StatefulWidget {
  const ChecklistSection(this.task, {super.key});
  final Task task;

  @override
  State<ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends State<ChecklistSection> {
  final _title = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final String title = _title.text.trim();
    if (title.isEmpty) return;
    final MutationResult result = await context.send(
      context.read<TaskDetailBloc>(),
      (r) => TaskChecklistItemAdded(r, title),
    );
    if (!mounted || !result.ok) return;
    _title.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final List<ChecklistItem> items = context.select(
      (TaskDetailBloc b) => b.state.checklist,
    );
    final int done = items.where((i) => i.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Done when', style: context.text.titleSmall)),
            if (items.isNotEmpty)
              Text(
                '$done of ${items.length} done',
                style: context.text.bodySmall,
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (final item in items) _Item(item, key: ValueKey(item.id)),
        const SizedBox(height: 4),
        TextField(
          controller: _title,
          focusNode: _focus,
          decoration: InputDecoration(
            hintText: 'What must be true, like "Tests pass"',
            suffixIcon: IconButton(
              tooltip: 'Add to checklist',
              icon: const Icon(Icons.add, size: 20),
              onPressed: _add,
            ),
          ),
          onSubmitted: (_) => _add(),
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.item, {super.key});
  final ChecklistItem item;

  Future<void> _editText(BuildContext context, {required bool proof}) {
    final TaskDetailBloc bloc = context.read<TaskDetailBloc>();
    return showPromptDialog(
      context,
      title: proof ? 'Proof for "${item.title}"' : 'Rename',
      label: proof ? 'Result, note or link' : 'What must be true',
      initial: proof ? item.evidence : item.title,
      lines: proof ? 4 : 1,
      onSave: (text) => sendMutation<TaskDetailEvent, TaskDetailState>(
        bloc,
        (r) => proof
            ? TaskChecklistItemEdited(r, item.id, evidence: text)
            : TaskChecklistItemEdited(r, item.id, title: text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TaskDetailBloc bloc = context.read<TaskDetailBloc>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: item.done,
          semanticLabel: item.title,
          onChanged: (v) => context.send(
            bloc,
            (r) => TaskChecklistItemEdited(r, item.id, done: v ?? false),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title),
                if (item.evidence.isNotEmpty) _Proof(item),
              ],
            ),
          ),
        ),
        MoreMenu(
          tooltip: 'Options for "${item.title}"',
          items: () => [
            PopupMenuItem(
              value: () => _editText(context, proof: true),
              child: Text(item.evidence.isEmpty ? 'Add proof' : 'Edit proof'),
            ),
            PopupMenuItem(
              value: () => _editText(context, proof: false),
              child: const Text('Rename'),
            ),
            PopupMenuItem(
              value: () => context.send(
                bloc,
                (r) => TaskChecklistItemRemoved(r, item.id),
              ),
              child: Text(
                'Remove',
                style: TextStyle(color: context.colors.danger),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The proof, and who supplied it. A link can be opened.
class _Proof extends StatelessWidget {
  const _Proof(this.item);
  final ChecklistItem item;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 2),
      LinkText(item.evidence),
      if (item.evidenceBy case final agent?) AgentName(agent),
    ],
  );
}
