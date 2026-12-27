import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/access_controls.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/member_dialog.dart';
import 'package:task_manager/widgets/member_fields.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Who has access to [project], and as what.
class PeopleSettings extends StatefulWidget {
  const PeopleSettings(this.project, {super.key});
  final Project project;

  @override
  State<PeopleSettings> createState() => _PeopleSettingsState();
}

class _PeopleSettingsState extends State<PeopleSettings> {
  @override
  void initState() {
    super.initState();
    // Tasks may have changed since the numbers were loaded.
    context.read<MemberBloc>().add(const MemberRefreshed());
  }

  @override
  Widget build(BuildContext context) {
    final Project project = widget.project;
    final MemberState state = context.watch<MemberBloc>().state;
    final List<(Member, MemberRole)> people = state.directory.inProject(
      project.id,
    );
    if (people.isEmpty) {
      return EmptyState(
        icon: Icons.group_add_outlined,
        title: 'Nobody here yet',
        message: 'Add the people who work in this project to give them tasks.',
        action: FilledButton(
          onPressed: () => showAddPeopleDialog(context, project),
          child: const Text('Add people'),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final bool wide = box.maxWidth >= 640;
        return RowCard(
          children: [
            for (final (m, role) in people)
              () {
                final String open = plural(
                  state.directory.openTasksOf(m.id, projectId: project.id),
                  'open task',
                );
                final menu = RoleMenu(
                  role: role,
                  tooltip: 'Role of ${m.name}',
                  onChanged: (r) => changeAccess(
                    context,
                    project: project,
                    member: m,
                    role: r,
                  ),
                );
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                  child: Row(
                    children: [
                      MemberAvatar(m, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MemberName(m, isMe: m.id == state.me?.id),
                            if (!wide) ...[
                              Text(open, style: context.text.bodySmall),
                              const SizedBox(height: 6),
                              menu,
                            ],
                          ],
                        ),
                      ),
                      if (wide)
                        SizedBox(
                          width: 130,
                          child: Text(open, style: context.text.bodySmall),
                        ),
                      const SizedBox(width: 8),
                      if (wide) menu,
                      IconButton(
                        tooltip: 'Remove ${m.name} from the project',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => changeAccess(
                          context,
                          project: project,
                          member: m,
                          role: null,
                        ),
                      ),
                    ],
                  ),
                );
              }(),
          ],
        );
      },
    );
  }
}

/// Gives people access to [project].
Future<void> showAddPeopleDialog(BuildContext context, Project project) =>
    showDialog<void>(
      context: context,
      builder: (_) => _AddPeopleDialog(project),
    );

class _AddPeopleDialog extends StatefulWidget {
  const _AddPeopleDialog(this.project);
  final Project project;

  @override
  State<_AddPeopleDialog> createState() => _AddPeopleDialogState();
}

class _AddPeopleDialogState extends State<_AddPeopleDialog> {
  final Set<int> _ids = {};
  MemberRole _role = MemberRole.member;
  String _search = '';
  String? _error;

  Future<void> _save() async {
    final MutationResult result = await sendMutation<MemberEvent, MemberState>(
      context.read<MemberBloc>(),
      (r) => MemberAccessGiven(
        r,
        projectId: widget.project.id,
        memberIds: {..._ids},
        role: _role,
      ),
    );
    if (!mounted) return;
    if (result.ok) return Navigator.pop(context);
    setState(() => _error = result.error);
  }

  @override
  Widget build(BuildContext context) {
    final MemberState state = context.watch<MemberBloc>().state;
    final Set<int> inside = {
      for (final (m, _) in state.directory.inProject(widget.project.id)) m.id,
    };
    final List<Member> others = [
      for (final m in state.members)
        if (m.active && !inside.contains(m.id)) m,
    ];
    final List<Member> shown = others
        .where((m) => matchesPerson(m, _search))
        .toList();
    return AppDialog(
      title: 'Add people to ${widget.project.name}',
      width: 500,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _ids.isEmpty ? null : _save,
          child: Text(
            _ids.isEmpty ? 'Add' : 'Add ${plural(_ids.length, 'person')}',
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (others.length > 6) ...[
            const SizedBox(height: 4),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Find by name or email',
                prefixIcon: Icon(Icons.search, size: 18),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
            const SizedBox(height: 8),
          ],
          if (others.isEmpty)
            Text(
              'Everyone already has access. Add someone new below.',
              style: context.text.bodySmall,
            ),
          for (final m in shown)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _ids.contains(m.id),
              secondary: MemberAvatar(m, size: 32),
              title: MemberName(m, isMe: m.id == state.me?.id),
              onChanged: (on) => setState(
                () => on ?? false ? _ids.add(m.id) : _ids.remove(m.id),
              ),
            ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('New person'),
              onPressed: () async {
                final int? id = await showMemberDialog(
                  context,
                  projectId: widget.project.id,
                );
                if (id != null && context.mounted) Navigator.pop(context);
              },
            ),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(child: Text('They join as')),
                RoleMenu(
                  role: _role,
                  onChanged: (r) => setState(() => _role = r!),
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
    );
  }
}
