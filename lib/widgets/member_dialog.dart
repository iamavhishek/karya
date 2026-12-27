import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/shortcuts.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/member_fields.dart';

/// Adds a person, or edits [member]; returns their id. A new person gets
/// access to [projectId], or to the projects ticked in the dialog.
Future<int?> showMemberDialog(
  BuildContext context, {
  Member? member,
  int? projectId,
}) => showDialog<int>(
  context: context,
  builder: (_) => _MemberDialog(member, projectId),
);

class _MemberDialog extends StatefulWidget {
  const _MemberDialog(this.member, this.projectId);
  final Member? member;
  final int? projectId;

  @override
  State<_MemberDialog> createState() => _MemberDialogState();
}

class _MemberDialogState extends State<_MemberDialog> {
  late final _input = MemberInput(
    widget.member,
    color:
        context.read<MemberBloc>().state.members.length %
        AppColors.palette.length,
  );
  late final Set<int> _projects = {
    ?widget.projectId ?? context.read<ProjectBloc>().state.selected?.id,
  };
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final MutationResult result = await sendMutation<MemberEvent, MemberState>(
      context.read<MemberBloc>(),
      (r) => MemberSaved(
        r,
        id: widget.member?.id,
        name: _input.name.text,
        color: _input.color,
        email: _input.email.text,
        jobTitle: _input.jobTitle.text,
        projectIds: _projects,
      ),
    );
    if (!mounted) return;
    if (result.ok) return Navigator.pop(context, result.id);
    setState(() {
      _saving = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.member == null;
    final List<Project> projects = context.select(
      (ProjectBloc b) => b.state.active,
    );
    return SubmitShortcut(
      onSubmit: _save,
      child: AppDialog(
        title: isNew ? 'Add a person' : 'Edit ${widget.member!.name}',
        width: 560,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(isNew ? 'Add person' : 'Save'),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MemberFields(
              input: _input,
              autofocus: true,
              onChanged: () => setState(() {}),
              onSubmitted: _save,
            ),
            // Inside a project it is clear which one is meant.
            if (isNew && widget.projectId == null && projects.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Access to projects', style: context.text.titleSmall),
              Text(
                'They join as a member. You can change this any time.',
                style: context.text.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in projects)
                    FilterChip(
                      label: Text(p.name),
                      selected: _projects.contains(p.id),
                      onSelected: (on) => setState(
                        () => on ? _projects.add(p.id) : _projects.remove(p.id),
                      ),
                    ),
                ],
              ),
            ],
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: TextStyle(color: context.colors.danger)),
            ],
          ],
        ),
      ),
    );
  }
}
