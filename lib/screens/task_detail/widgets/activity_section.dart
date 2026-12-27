import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/task_detail/task_detail_bloc.dart';
import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/task_comment/task_comment.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/agent_name.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/rich_text/rich_text_editor.dart';
import 'package:task_manager/widgets/rich_text/rich_text_form.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// "changed Status from To Do to Done".
String describeActivity(ActivityEntry e) => switch (e.field) {
  ActivityField.created => 'Task created',
  ActivityField.description => 'Description changed',
  ActivityField.checklist => 'Checklist: ${e.newValue}',
  _ => '${e.field.displayName}: ${e.oldValue} → ${e.newValue}',
};

/// Comments and history. Both stay mounted, so switching tabs keeps text
/// being written.
class ActivitySection extends StatefulWidget {
  const ActivitySection({super.key});

  @override
  State<ActivitySection> createState() => _ActivitySectionState();
}

class _ActivitySectionState extends State<ActivitySection> {
  bool _history = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Comments')),
            ButtonSegment(value: true, label: Text('History')),
          ],
          selected: {_history},
          onSelectionChanged: (v) => setState(() => _history = v.first),
        ),
      ),
      const SizedBox(height: 12),
      Offstage(offstage: _history, child: const _Comments()),
      if (_history) const _History(),
    ],
  );
}

class _History extends StatelessWidget {
  const _History();

  @override
  Widget build(BuildContext context) {
    final List<ActivityEntry> entries = context.select(
      (TaskDetailBloc b) => b.state.activity,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Who(person: e.member, agent: e.actor, at: e.createdAt),
                Text(describeActivity(e)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Who did something, and when.
class _Who extends StatelessWidget {
  const _Who({
    required this.person,
    required this.agent,
    required this.at,
    this.edited = false,
  });

  /// Null for older entries, from before the app knew who uses it.
  final Member? person;
  final String? agent;
  final DateTime at;
  final bool edited;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      if (person case final person?) ...[
        MemberAvatar(person, size: 22),
        Text(person.name, style: context.text.labelMedium),
      ] else if (agent case final agent?)
        AgentName(agent),
      Text(
        '${formatDateTime(at)}${edited ? ' (edited)' : ''}',
        style: context.text.bodySmall,
      ),
    ],
  );
}

class _Comments extends StatefulWidget {
  const _Comments();

  @override
  State<_Comments> createState() => _CommentsState();
}

class _CommentsState extends State<_Comments> {
  bool _writing = false;
  final Set<int> _editing = {};

  Widget _form({TaskComment? comment, required VoidCallback onClose}) =>
      RichTextForm(
        initialJson: comment?.body,
        placeholder: 'Write a comment',
        saveLabel: comment == null ? 'Add comment' : 'Save',
        onSave: (v) async {
          final MutationResult result = await context.send(
            context.read<TaskDetailBloc>(),
            (r) => TaskCommentSaved(
              r,
              id: comment?.id,
              body: v.json,
              bodyText: v.plain,
            ),
          );
          return result.ok;
        },
        onClose: onClose,
      );

  Future<void> _delete(TaskComment comment) async {
    final TaskDetailBloc bloc = context.read<TaskDetailBloc>();
    final bool sure = await confirm(
      context,
      title: 'Delete this comment?',
      message: 'This cannot be undone.',
      action: 'Delete',
      danger: true,
    );
    if (sure && mounted) {
      await context.send(bloc, (r) => TaskCommentDeleted(r, comment.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<TaskComment> comments = context.select(
      (TaskDetailBloc b) => b.state.comments,
    );
    final int? me = context.select((MemberBloc b) => b.state.directory.meId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in comments)
          Padding(
            key: ValueKey(c.id),
            padding: const EdgeInsets.only(bottom: 16),
            child: _editing.contains(c.id)
                ? _form(
                    comment: c,
                    onClose: () => setState(() => _editing.remove(c.id)),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _Who(
                              person: c.author,
                              agent: c.agent,
                              at: c.createdAt,
                              edited: c.updatedAt != null,
                            ),
                          ),
                          // Words stay those of who wrote them.
                          if (c.agent == null &&
                              (c.author == null || c.author?.id == me))
                            IconButton(
                              tooltip: 'Edit comment',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () =>
                                  setState(() => _editing.add(c.id)),
                            ),
                          IconButton(
                            tooltip: 'Delete comment',
                            icon: const Icon(Icons.delete_outline, size: 18),
                            onPressed: () => _delete(c),
                          ),
                        ],
                      ),
                      RichTextView(c.body),
                    ],
                  ),
          ),
        if (_writing)
          _form(onClose: () => setState(() => _writing = false))
        else
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text('Add a comment'),
              onPressed: () => setState(() => _writing = true),
            ),
          ),
      ],
    );
  }
}
