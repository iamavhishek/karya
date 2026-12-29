import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/breakpoints.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/motion.dart';

/// The first steps, in order.
enum OnboardingStep {
  welcome('Welcome', Icons.waving_hand_outlined),
  profile('Your profile', Icons.account_circle_outlined),
  look('Appearance', Icons.palette_outlined),
  project('First project', Icons.view_kanban_outlined);

  const OnboardingStep(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Page around one step. Desktops list the steps in a sidebar like the one of
/// the app; smaller windows show the progress above and keep the buttons at
/// the bottom. Where the height is short, as on a phone on its side or with
/// the keyboard open, all of it scrolls.
class OnboardingFrame extends StatelessWidget {
  const OnboardingFrame({
    super.key,
    required this.step,
    required this.title,
    required this.note,
    required this.child,
    required this.actions,
    this.error,
    this.onStep,
    this.onBack,
  });

  static const double _width = 640;

  /// Less height than this has no room for fixed parts.
  static const double _short = 440;

  final OnboardingStep step;
  final String title;
  final String note;
  final Widget child;

  /// Buttons to go on, the main one last.
  final List<Widget> actions;
  final String? error;

  /// Goes back to a step that was already there.
  final ValueChanged<OnboardingStep>? onStep;
  final VoidCallback? onBack;

  Widget _column(Widget child) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _width),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, box) => _page(context, box.maxHeight),
    ),
  );

  Widget _page(BuildContext context, double height) {
    final AppColors c = context.colors;
    final bool wide =
        WindowSize.of(MediaQuery.sizeOf(context).width) == WindowSize.expanded;
    final bool fixed = !wide && height >= _short;
    final buttons = Row(
      children: [
        if (step != OnboardingStep.welcome)
          OutlinedButton(onPressed: onBack, child: const Text('Back')),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: actions,
          ),
        ),
      ],
    );
    final page = SingleChildScrollView(
      // Every step starts at its top, and keeps what is being typed when the
      // window changes.
      key: GlobalObjectKey(step),
      padding: EdgeInsets.fromLTRB(20, wide ? 72 : 24, 20, 32),
      child: _column(
        _FadeIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide && !fixed) ...[
                _Progress(step),
                const SizedBox(height: 16),
              ],
              Semantics(
                header: true,
                child: Text(title, style: context.text.headlineSmall),
              ),
              const SizedBox(height: 4),
              Text(
                note,
                style: context.text.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 24),
              // The key finds it again when the parts around it move.
              KeyedSubtree(key: const ValueKey('content'), child: child),
              if (error case final error?) ...[
                const SizedBox(height: 12),
                Text(error, style: TextStyle(color: c.danger)),
              ],
              if (!fixed) ...[const SizedBox(height: 32), buttons],
            ],
          ),
        ),
      ),
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(step, onStep: onStep),
          const VerticalDivider(width: 1),
          Expanded(child: SafeArea(left: false, child: page)),
        ],
      );
    }
    if (!fixed) return SafeArea(child: page);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _column(_Progress(step)),
          ),
          Expanded(child: page),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: _column(buttons),
          ),
        ],
      ),
    );
  }
}

class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: motion(context) * 1.5,
    curve: Curves.easeOut,
    builder: (_, value, child) => Opacity(opacity: value, child: child),
    child: child,
  );
}

/// Where you are, on phones and tablets.
class _Progress extends StatelessWidget {
  const _Progress(this.step);
  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final s in OnboardingStep.values) ...[
              if (s.index > 0) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: motion(context),
                  height: 4,
                  decoration: BoxDecoration(
                    color: s.index <= step.index ? c.accent : c.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Step ${step.index + 1} of ${OnboardingStep.values.length}',
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

/// The steps on a desktop. Earlier ones can be opened again.
class _Sidebar extends StatelessWidget {
  const _Sidebar(this.step, {required this.onStep});
  final OnboardingStep step;
  final ValueChanged<OnboardingStep>? onStep;

  Widget _item(BuildContext context, OnboardingStep s) {
    final AppColors c = context.colors;
    final bool here = s == step;
    final bool done = s.index < step.index;
    final Color color = here ? c.accent : (done ? c.text : c.muted);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: here,
        child: Material(
          color: here ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: done && onStep != null ? () => onStep!(s) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Icon(s.icon, size: 20, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.label,
                      style: context.text.labelLarge?.copyWith(color: color),
                    ),
                  ),
                  if (done)
                    Icon(
                      Icons.check,
                      size: 18,
                      color: c.success,
                      semanticLabel: 'Done',
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    width: 260,
    color: context.colors.sunken,
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Karya', style: context.text.headlineSmall),
            ),
            const SizedBox(height: 24),
            for (final s in OnboardingStep.values) _item(context, s),
          ],
        ),
      ),
    ),
  );
}
