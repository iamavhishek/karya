import 'package:material_ui/material_ui.dart';

import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';

/// What the app is for.
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ExcludeSemantics(child: _BoardPicture()),
      const SizedBox(height: 28),
      for (final (i, (icon, title, note)) in [
        (
          Icons.view_kanban_outlined,
          'A board for every project',
          'Move tasks from To Do to Done, with a backlog and sprints when '
              'you need them.',
        ),
        (
          Icons.lock_outline,
          'Stored on this device',
          'There is no account and no sync. Export a backup whenever you '
              'like.',
        ),
        if (AgentServer.supported)
          (
            Icons.auto_awesome_outlined,
            'Works with AI agents',
            'Claude Code, Codex and others can work on your tasks. This is '
                'off until you turn it on in App settings.',
          )
        else
          (
            Icons.checklist,
            'Nothing gets forgotten',
            'Due dates, reminders and checklists show what is left to do.',
          ),
      ].indexed) ...[
        if (i > 0) const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.colors.accentSoft,
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Icon(icon, size: 20, color: context.colors.accent),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium),
                  Text(
                    note,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ],
  );
}

/// A small board with a few cards, in the colours of the theme.
class _BoardPicture extends StatelessWidget {
  const _BoardPicture();

  Widget _bar(double widthFactor, Color color, [double height = 6]) =>
      FractionallySizedBox(
        widthFactor: widthFactor,
        alignment: Alignment.centerLeft,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      );

  Widget _card(AppColors c, Color type, int person) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: c.surface,
      border: Border.all(color: c.border),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(0.85, c.muted.withValues(alpha: 0.5)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.check_box, size: 12, color: type),
            Icon(Icons.circle, size: 12, color: AppColors.paletteAt(person)),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (color, cards)) in [
            (c.muted, [(c.danger, 3), (c.accent, 1)]),
            (c.accent, [(c.success, 1), (c.accent, 2)]),
            (c.success, [(c.accent, 3)]),
          ].indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.sunken,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _bar(0.5, color, 8),
                    const SizedBox(height: 2),
                    for (final (type, person) in cards) _card(c, type, person),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
