import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/member/member_bloc.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/member_fields.dart';
import 'package:task_manager/widgets/save_form.dart';
import 'package:task_manager/widgets/select_field.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Who uses the app: their details, or choosing who they are.
class ProfileSettings extends StatelessWidget {
  const ProfileSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final MemberState state = context.watch<MemberBloc>().state;
    if (!state.loaded) return const LoadingView(failed: false);
    final Member? me = state.me;
    final List<Member> others = [
      for (final m in state.members)
        if (m.active && m.id != me?.id) m,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileForm(me, key: ValueKey(me)),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 36),
          Text(
            me == null ? 'Already in the list?' : 'Not ${me.name}?',
            style: context.text.titleMedium,
          ),
          Text(
            'New tasks, comments and changes are recorded under the person '
            'chosen here.',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 320,
              child: SelectField<int?>(
                label: 'I am',
                value: me?.id,
                options: [
                  if (me == null)
                    (value: null, label: 'Choose a person', icon: null),
                  for (final m in [?me, ...others])
                    (
                      value: m.id,
                      label: m.name,
                      icon: MemberAvatar(m, size: 20),
                    ),
                ],
                onChanged: (id) => context.send(
                  context.read<MemberBloc>(),
                  (r) => MemberMeChosen(r, id!),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm(this.me, {super.key});
  final Member? me;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final _input = MemberInput(
    widget.me,
    color:
        context.read<MemberBloc>().state.members.length %
        AppColors.palette.length,
  );

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SaveForm(
    changed: _input.changed,
    action: widget.me == null ? 'This is me' : 'Save changes',
    saved: widget.me == null ? 'Welcome, ${_input.name.text}' : 'Profile saved',
    onSave: () => sendMutation<MemberEvent, MemberState>(
      context.read<MemberBloc>(),
      (r) => MemberSaved(
        r,
        id: widget.me?.id,
        name: _input.name.text,
        color: _input.color,
        email: _input.email.text,
        jobTitle: _input.jobTitle.text,
        me: widget.me == null,
      ),
    ),
    onReset: () => setState(_input.reset),
    child: MemberFields(input: _input, onChanged: () => setState(() {})),
  );
}
