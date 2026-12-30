import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/pane/pane_bloc.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/pane_size.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/resize_handle.dart';

/// A page of [SectionPage].
typedef SectionLink = ({
  String label,
  IconData icon,
  String path,
  bool selected,
});

/// Settings-like page: its sections beside it, or above it when there is
/// less room, and the open one as [child].
class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    required this.links,
    required this.title,
    this.note,
    this.action,
    required this.child,
  });

  final List<SectionLink> links;
  final String title;
  final String? note;

  /// Main thing to do here, beside the title.
  final Widget? action;
  final Widget child;

  Widget _link(BuildContext context, SectionLink link) {
    final AppColors c = context.colors;
    final Color color = link.selected ? c.accent : c.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        selected: link.selected,
        button: true,
        child: Material(
          color: link.selected ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: () => context.goGuarded(link.path),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Icon(link.icon, size: 18, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      link.label,
                      style: context.text.labelLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, {required bool beside}) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.text.headlineSmall),
        ),
        if (note case final note?) ...[
          const SizedBox(height: 2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              note,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
        ],
      ],
    );
    final Widget? action = this.action;
    if (action == null) return text;
    if (beside) {
      return Row(
        children: [
          Expanded(child: text),
          const SizedBox(width: 16),
          action,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [text, const SizedBox(height: 12), action],
    );
  }

  @override
  Widget build(BuildContext context) => _layout(
    context.select((PaneBloc b) => b.state.shares[PaneSize.sectionList.key()]),
  );

  /// [share] is the part of the page the user gave to the list of sections.
  Widget _layout(double? share) => LayoutBuilder(
    builder: (context, box) {
      final bool wide = box.maxWidth >= 860;
      final content = SingleChildScrollView(
        key: ValueKey(title),
        padding: EdgeInsets.fromLTRB(wide ? 32 : 16, 24, wide ? 32 : 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, beside: box.maxWidth >= 600),
            const SizedBox(height: 20),
            child,
          ],
        ),
      );
      if (wide) {
        const PaneSize pane = PaneSize.sectionList;
        const normal = 220.0;
        final double room = box.maxWidth;
        final double width = pane.width(share, room: room, normal: normal);
        return Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: width,
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: context.colors.border),
                    ),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                    children: [for (final l in links) _link(context, l)],
                  ),
                ),
                Expanded(child: content),
              ],
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: width - 4,
              width: 8,
              child: ResizeHandle(
                width: width,
                onResize: (asked) => context.read<PaneBloc>().add(
                  PanesResized({
                    pane.key():
                        pane.limit(asked, room: room, normal: normal) / room,
                  }),
                ),
                onReset: () =>
                    context.read<PaneBloc>().add(PanesReset({pane.key()})),
              ),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Tabs(links),
          Expanded(child: content),
        ],
      );
    },
  );
}

/// The sections in one row that scrolls; the open one is always in sight.
class _Tabs extends StatefulWidget {
  const _Tabs(this.links);
  final List<SectionLink> links;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  final GlobalKey _open = GlobalKey();

  @override
  void initState() {
    super.initState();
    _showOpen();
  }

  @override
  void didUpdateWidget(_Tabs old) {
    super.didUpdateWidget(old);
    _showOpen();
  }

  void _showOpen() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final BuildContext? open = _open.currentContext;
    if (open == null || !open.mounted) return;
    unawaited(Scrollable.ensureVisible(open, alignment: 0.5));
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Row(
      children: [
        for (final (i, l) in widget.links.indexed)
          Padding(
            key: l.selected ? _open : null,
            padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
            child: ChoiceChip(
              label: Text(l.label),
              selected: l.selected,
              onSelected: (_) => context.goGuarded(l.path),
            ),
          ),
      ],
    ),
  );
}

/// Rows in one card, divided by lines.
class RowCard extends StatelessWidget {
  const RowCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}

/// Fields next to each other where they fit, otherwise below each other.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, this.minWidth = 260, required this.children});

  /// Room that each field needs to stand beside the others.
  final double minWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final bool wide = box.maxWidth >= minWidth * children.length;
      if (!wide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              child,
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(child: child),
          ],
        ],
      );
    },
  );
}

/// What something does, with the button for it; a row of a [RowCard].
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.title,
    required this.note,
    required this.button,
  });
  final String title;
  final String note;
  final Widget button;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.labelLarge),
              Text(note, style: context.text.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 16),
        button,
      ],
    ),
  );
}
