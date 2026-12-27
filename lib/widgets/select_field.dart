import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/motion.dart';

/// One choice of a [SelectField].
typedef SelectOption<T> = ({T value, String label, Widget? icon});

/// Labelled field that opens a menu of [options]. [T] may be nullable.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelShown = true,
    this.noteOf,
    this.actionLabel,
    this.onAction,
  });

  final String label;

  /// Whether [label] is on the field. Otherwise it is only its tooltip, for
  /// fields in a row that already says what they are.
  final bool labelShown;
  final T value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;

  /// Explains a choice below its name in the menu.
  final String? Function(T value)? noteOf;

  /// Extra last entry, such as "Add member".
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final SelectOption<T>? current = options
        .where((o) => o.value == value)
        .firstOrNull;
    return MenuField<(T,)?>(
      tooltip: labelShown ? '' : label,
      constraints: BoxConstraints(
        minWidth: noteOf == null ? 200 : 240,
        maxWidth: 360,
      ),
      // Values are wrapped because a menu ignores a selected null.
      onSelected: (v) {
        if (v == null) return;
        if (v.$1 != value) onChanged(v.$1);
      },
      items: () => [
        for (final o in options)
          PopupMenuItem(
            value: (o.value,),
            child: Row(
              children: [
                if (o.icon != null) ...[o.icon!, const SizedBox(width: 10)],
                Expanded(child: _Choice(o.label, noteOf?.call(o.value))),
                if (o.value == value) const Icon(Icons.check, size: 18),
              ],
            ),
          ),
        if (actionLabel case final actionLabel?) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            onTap: onAction,
            child: Row(
              children: [
                const Icon(Icons.add, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(actionLabel)),
              ],
            ),
          ),
        ],
      ],
      builder: (context, open) => FieldFrame(
        label: labelShown ? label : null,
        active: open,
        child: Row(
          children: [
            if (current?.icon != null) ...[
              current!.icon!,
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                current?.label ?? 'None',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TurningArrow(open: open, color: context.colors.muted),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, this.note);
  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) => switch (note) {
    null => Text(label),
    final String note => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          Text(note, style: context.text.bodySmall),
        ],
      ),
    ),
  };
}

/// Shows the fields below it as quiet "label  value" rows instead of boxes.
class InlineFields extends InheritedWidget {
  const InlineFields({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InlineFields>() != null;

  @override
  bool updateShouldNotify(InlineFields oldWidget) => false;
}

/// One row of [InlineFields].
class InlineRow extends StatelessWidget {
  const InlineRow({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: MediaQuery.textScalerOf(context).scale(96),
        child: Text(
          label,
          style: context.text.bodyMedium?.copyWith(color: context.colors.muted),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: child),
    ],
  );
}

/// Input-style frame with a small [label] above its [child], or an
/// [InlineRow] inside [InlineFields].
class FieldFrame extends StatelessWidget {
  const FieldFrame({
    super.key,
    required this.label,
    required this.child,
    this.onTap,
    this.trailing,
    this.icon,
    this.active = false,
  });

  final String? label;
  final Widget child;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Whether its menu is open.
  final bool active;

  /// Hints at what [onTap] opens; shown when there is no [trailing].
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final String? label = this.label;
    final Widget? end =
        trailing ??
        (icon == null
            ? null
            : Icon(icon, size: 18, color: context.colors.muted));
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        canRequestFocus: onTap != null,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: label != null && InlineFields.of(context)
            ? Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: active ? context.colors.sunken : null,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: InlineRow(
                  label: label,
                  child: Row(
                    children: [
                      Expanded(child: child),
                      ?end,
                    ],
                  ),
                ),
              )
            : InputDecorator(
                isFocused: active,
                decoration: InputDecoration(
                  labelText: label,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  suffixIcon: end == null
                      ? null
                      : Padding(
                          padding: EdgeInsets.only(
                            right: trailing == null ? 15 : 4,
                          ),
                          child: end,
                        ),
                  suffixIconConstraints: const BoxConstraints(minHeight: 32),
                ),
                child: child,
              ),
      ),
    );
  }
}
