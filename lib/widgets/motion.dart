import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';

/// Length of small movements; none when the system asks for less motion.
Duration motion(BuildContext context) => MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 160);

/// Arrow of something that opens. Points up while it is open.
class TurningArrow extends StatelessWidget {
  const TurningArrow({
    super.key,
    required this.open,
    this.size = 18,
    this.color,
  });
  final bool open;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: open ? 0.5 : 0,
    duration: motion(context),
    curve: Curves.easeOut,
    child: Icon(Icons.expand_more, size: size, color: color),
  );
}

/// Button with a menu. [builder] is told whether the menu is open.
class MenuField<T> extends StatefulWidget {
  const MenuField({
    super.key,
    required this.items,
    required this.onSelected,
    required this.builder,
    this.tooltip = '',
    this.constraints,
  });
  final List<PopupMenuEntry<T>> Function() items;
  final ValueChanged<T> onSelected;
  final Widget Function(BuildContext context, bool open) builder;
  final String tooltip;
  final BoxConstraints? constraints;

  @override
  State<MenuField<T>> createState() => _MenuFieldState<T>();
}

class _MenuFieldState<T> extends State<MenuField<T>> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    tooltip: widget.tooltip,
    position: PopupMenuPosition.under,
    constraints: widget.constraints,
    // Keeps the tap effect inside the rounded field.
    borderRadius: BorderRadius.circular(AppTheme.radius),
    onOpened: () => setState(() => _open = true),
    onCanceled: () => setState(() => _open = false),
    onSelected: (value) {
      setState(() => _open = false);
      widget.onSelected(value);
    },
    itemBuilder: (_) => widget.items(),
    child: widget.builder(context, _open),
  );
}

/// Unfolds [child] while [open]. A closed child is not built.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.open, required this.child});
  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: motion(context),
    curve: Curves.easeOut,
    alignment: Alignment.topCenter,
    child: open ? child : const SizedBox(width: double.infinity),
  );
}

/// Bar that moves to a new [value] instead of jumping there.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, this.height = 6, this.label});
  final double value;
  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value),
    duration: motion(context) * 2,
    curve: Curves.easeOut,
    builder: (context, shown, _) => LinearProgressIndicator(
      value: shown,
      minHeight: height,
      borderRadius: BorderRadius.circular(height / 2),
      color: context.colors.success,
      backgroundColor: context.colors.border,
      semanticsLabel: label,
      semanticsValue: '${(value * 100).round()}%',
    ),
  );
}
