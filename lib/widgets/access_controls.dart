import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/select_field.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Changes a role in place. With [allowNone] "No access" can be chosen.
class RoleMenu extends StatelessWidget {
  const RoleMenu({
    super.key,
    required this.role,
    required this.onChanged,
    this.allowNone = false,
    this.tooltip = 'Change role',
  });

  final MemberRole? role;
  final ValueChanged<MemberRole?> onChanged;
  final bool allowNone;
  final String tooltip;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 136,
    child: SelectField<MemberRole?>(
      label: tooltip,
      labelShown: false,
      value: role,
      options: [
        for (final r in [...MemberRole.values, if (allowNone) null])
          (value: r, label: r?.displayName ?? 'No access', icon: null),
      ],
      noteOf: (r) => r?.meaning,
      onChanged: onChanged,
    ),
  );
}

/// Gives [member] the role [role] in [project], or takes access away when
/// null. Asks who gets their unfinished tasks.
Future<void> changeAccess(
  BuildContext context, {
  required Project project,
  required Member member,
  required MemberRole? role,
}) async {
  final MemberBloc bloc = context.read<MemberBloc>();
  if (role != null) {
    await context.send(
      bloc,
      (r) => MemberAccessGiven(
        r,
        projectId: project.id,
        memberIds: {member.id},
        role: role,
      ),
    );
    return;
  }
  final ({int? assignTo})? choice = await showDialog<({int? assignTo})>(
    context: context,
    builder: (_) => _RemoveAccessDialog(project, member),
  );
  if (choice == null || !context.mounted) return;
  await context.send(
    bloc,
    (r) => MemberAccessRemoved(
      r,
      projectId: project.id,
      memberId: member.id,
      assignTo: choice.assignTo,
    ),
    success: '${member.name} no longer has access to ${project.name}',
  );
}

class _RemoveAccessDialog extends StatefulWidget {
  const _RemoveAccessDialog(this.project, this.member);
  final Project project;
  final Member member;

  @override
  State<_RemoveAccessDialog> createState() => _RemoveAccessDialogState();
}

class _RemoveAccessDialogState extends State<_RemoveAccessDialog> {
  int? _assignTo;

  @override
  Widget build(BuildContext context) {
    final MemberState state = context.watch<MemberBloc>().state;
    final int open = state.directory.openTasksOf(
      widget.member.id,
      projectId: widget.project.id,
    );
    return AppDialog(
      title: 'Remove ${widget.member.name}?',
      width: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: dangerButtonStyle(context),
          onPressed: () => Navigator.pop(context, (assignTo: _assignTo)),
          child: const Text('Remove from project'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'They lose access to ${widget.project.name}. Finished tasks and '
            'comments keep their name.',
          ),
          if (open > 0) ...[
            const SizedBox(height: 16),
            SelectField<int?>(
              label: 'Give their ${plural(open, 'open task')} to',
              value: _assignTo,
              options: [
                (
                  value: null,
                  label: 'Nobody for now',
                  icon: const MemberAvatar(null, size: 20),
                ),
                for (final m in state.directory.assignable(widget.project.id))
                  if (m.id != widget.member.id)
                    (
                      value: m.id,
                      label: m.name,
                      icon: MemberAvatar(m, size: 20),
                    ),
              ],
              onChanged: (id) => setState(() => _assignTo = id),
            ),
          ],
        ],
      ),
    );
  }
}
