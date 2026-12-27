import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/color_picker.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// What is being typed about a person.
class MemberInput {
  MemberInput(this.member, {int color = 0}) : color = member?.color ?? color {
    reset();
  }

  final Member? member;
  final name = TextEditingController();
  final email = TextEditingController();
  final jobTitle = TextEditingController();
  int color;

  void reset() {
    name.text = member?.name ?? '';
    email.text = member?.email ?? '';
    jobTitle.text = member?.jobTitle ?? '';
    color = member?.color ?? color;
  }

  bool get changed =>
      name.text.trim() != (member?.name ?? '') ||
      email.text.trim() != (member?.email ?? '') ||
      jobTitle.text.trim() != (member?.jobTitle ?? '') ||
      (member != null && color != member!.color);

  void dispose() {
    name.dispose();
    email.dispose();
    jobTitle.dispose();
  }
}

/// Name, email, job title and colour of a person.
class MemberFields extends StatelessWidget {
  const MemberFields({
    super.key,
    required this.input,
    required this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final MemberInput input;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final String name = input.name.text.trim();
    Widget field(
      TextEditingController controller,
      String label, {
      TextInputType? keyboard,
      bool focus = false,
    }) => TextField(
      controller: controller,
      autofocus: focus,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted?.call(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        Row(
          children: [
            // Shows what the initials and colour will look like.
            MemberAvatar(
              Member(
                id: 0,
                name: name.isEmpty ? '?' : name,
                color: input.color,
              ),
              size: 48,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ColorPicker(
                value: input.color,
                onChanged: (c) {
                  input.color = c;
                  onChanged();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        field(input.name, 'Name', focus: autofocus),
        const SizedBox(height: 16),
        FieldRow(
          children: [
            field(
              input.email,
              'Email (optional)',
              keyboard: TextInputType.emailAddress,
            ),
            field(input.jobTitle, 'Job title (optional)'),
          ],
        ),
      ],
    );
  }
}

/// Name with what is worth knowing about the person, and the email below.
class MemberName extends StatelessWidget {
  const MemberName(this.member, {super.key, this.isMe = false});
  final Member member;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final String about = [
      if (member.email.isNotEmpty) member.email,
      if (member.jobTitle.isNotEmpty) member.jobTitle,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                member.name,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelLarge?.copyWith(
                  color: member.active ? null : context.colors.muted,
                ),
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 8),
              const Pill(child: Text('You')),
            ],
            if (!member.active) ...[
              const SizedBox(width: 8),
              const Pill(child: Text('Deactivated')),
            ],
          ],
        ),
        if (about.isNotEmpty)
          Text(
            about,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall,
          ),
      ],
    );
  }
}

/// Whether the person is found by [search].
bool matchesPerson(Member m, String search) =>
    '${m.name} ${m.email} ${m.jobTitle}'.toLowerCase().contains(
      search.trim().toLowerCase(),
    );
