import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/member/member_directory.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/screens/shell/widgets/shell_nav.dart'
    show ProjectBadge;
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/access_controls.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/member_dialog.dart';
import 'package:task_manager/widgets/member_fields.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Everyone, in every project.
class PeopleDirectory extends StatefulWidget {
  const PeopleDirectory({super.key});

  @override
  State<PeopleDirectory> createState() => _PeopleDirectoryState();
}

class _PeopleDirectoryState extends State<PeopleDirectory> {
  String _search = '';
  bool _showLeft = false;

  @override
  void initState() {
    super.initState();
    // Tasks may have changed since the numbers were loaded.
    context.read<MemberBloc>().add(const MemberRefreshed());
  }

  Future<void> _delete(Member m, int open) async {
    final MemberBloc bloc = context.read<MemberBloc>();
    final bool sure = await confirm(
      context,
      title: 'Delete ${m.name}?',
      message:
          '${open == 0 ? '' : '${plural(open, 'open task')} will be '
                    'unassigned. '}'
          'Their name disappears from old tasks and comments too. If they '
          'only left, deactivate them instead: then their work keeps their '
          'name.',
      action: 'Delete for good',
      danger: true,
    );
    if (sure && mounted) {
      await context.send(
        bloc,
        (r) => MemberDeleted(r, m.id),
        success: '${m.name} deleted',
      );
    }
  }

  List<PopupMenuEntry<VoidCallback>> _menu(Member m, bool isMe, int open) => [
    PopupMenuItem(
      value: () => showMemberDialog(context, member: m),
      child: const Text('Edit'),
    ),
    PopupMenuItem(
      value: () => _showAccessDialog(context, m),
      child: const Text('Access to projects'),
    ),
    // Nobody can lock themselves out.
    if (!isMe) ...[
      const PopupMenuDivider(),
      PopupMenuItem(
        value: () => context.send(
          context.read<MemberBloc>(),
          (r) => MemberActivated(r, m.id, active: !m.active),
          success: m.active
              ? '${m.name} deactivated. They get no new tasks'
              : '${m.name} is back',
        ),
        child: Text(m.active ? 'Deactivate' : 'Reactivate'),
      ),
      PopupMenuItem(
        value: () => _delete(m, open),
        child: Text('Delete', style: TextStyle(color: context.colors.danger)),
      ),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final MemberDirectory people = context.select(
      (MemberBloc b) => b.state.directory,
    );
    final List<Project> projects = context.select(
      (ProjectBloc b) => b.state.active,
    );
    if (people.members.isEmpty) {
      return const EmptyState(
        icon: Icons.group_outlined,
        title: 'Nobody here yet',
        message:
            'Start with your own profile, then add the people you work with.',
      );
    }
    final int left = people.members.where((m) => !m.active).length;
    final List<Member> shown = [
      for (final m in people.members)
        if ((m.active || _showLeft) && matchesPerson(m, _search)) m,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Find by name, email or job title',
                  prefixIcon: Icon(Icons.search, size: 18),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            if (left > 0) ...[
              const SizedBox(width: 12),
              FilterChip(
                label: Text('Deactivated ($left)'),
                selected: _showLeft,
                onSelected: (on) => setState(() => _showLeft = on),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              _search.isEmpty
                  ? 'Everyone is deactivated.'
                  : 'Nobody matches "$_search".',
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) => RowCard(
              children: [
                for (final m in shown)
                  _row(m, people, projects, wide: box.maxWidth >= 640),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(
    Member m,
    MemberDirectory people,
    List<Project> projects, {
    required bool wide,
  }) {
    final Set<int> reach = {
      for (final a in people.access)
        if (a.memberId == m.id) a.projectId,
    };
    final List<Project> mine = projects
        .where((p) => reach.contains(p.id))
        .toList();
    final int open = people.openTasksOf(m.id);
    final String access = mine.isEmpty
        ? 'No projects'
        : mine.length <= 2
        ? mine.map((p) => p.name).join(', ')
        : plural(mine.length, 'project');
    final isMe = m.id == people.meId;
    return InkWell(
      onTap: () => showMemberDialog(context, member: m),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            MemberAvatar(m, size: 36),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MemberName(m, isMe: isMe),
                  if (!wide)
                    Text(
                      '$access · ${plural(open, 'open task')}',
                      style: context.text.bodySmall,
                    ),
                ],
              ),
            ),
            if (wide) ...[
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => _showAccessDialog(context, m),
                    child: Text(access, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ),
              SizedBox(
                width: 110,
                child: Text(
                  plural(open, 'open task'),
                  style: context.text.bodySmall,
                ),
              ),
            ],
            MoreMenu(
              tooltip: 'Options for ${m.name}',
              items: () => _menu(m, isMe, open),
            ),
          ],
        ),
      ),
    );
  }
}

/// Role of [member] in every project. Changes apply at once.
Future<void> _showAccessDialog(BuildContext context, Member member) =>
    showDialog<void>(context: context, builder: (_) => _AccessDialog(member));

class _AccessDialog extends StatelessWidget {
  const _AccessDialog(this.member);
  final Member member;

  @override
  Widget build(BuildContext context) {
    final MemberDirectory people = context.select(
      (MemberBloc b) => b.state.directory,
    );
    final List<Project> projects = context.select(
      (ProjectBloc b) => b.state.active,
    );
    return AppDialog(
      title: 'What ${member.name} can reach',
      width: 480,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (projects.isEmpty)
            Text('There are no projects yet.', style: context.text.bodySmall),
          for (final p in projects)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  ProjectBadge(p),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(p.name, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 12),
                  RoleMenu(
                    allowNone: true,
                    tooltip: 'Role in ${p.name}',
                    role: people.access
                        .where(
                          (a) => a.projectId == p.id && a.memberId == member.id,
                        )
                        .firstOrNull
                        ?.role,
                    onChanged: (r) => changeAccess(
                      context,
                      project: p,
                      member: member,
                      role: r,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
