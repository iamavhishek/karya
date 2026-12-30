import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/motion.dart';

/// Edge of a pane that is dragged to resize it. Fills the box it is given and
/// shows a line in its middle while it is pointed at. A double click resets.
class ResizeHandle extends StatefulWidget {
  const ResizeHandle({
    super.key,
    required this.width,
    required this.onResize,
    required this.onReset,
    this.leftEdge = false,
  });

  /// Width of the pane as it is shown now.
  final double width;

  /// Told the width the pointer asks for, which may be too small or large.
  final ValueChanged<double> onResize;
  final VoidCallback onReset;

  /// Whether this is the left edge of the pane instead of the right one.
  final bool leftEdge;

  @override
  State<ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<ResizeHandle> {
  bool _hovered = false;

  /// Width asked for by the current drag; null while there is none.
  double? _asked;

  void _endDrag() => setState(() => _asked = null);

  @override
  Widget build(BuildContext context) {
    final Color accent = context.colors.accent;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        // The edge stays under the pointer from the first pixel on.
        dragStartBehavior: DragStartBehavior.down,
        onDoubleTap: widget.onReset,
        onHorizontalDragStart: (_) => setState(() => _asked = widget.width),
        onHorizontalDragUpdate: (d) {
          final double by = widget.leftEdge ? -d.delta.dx : d.delta.dx;
          final double asked = (_asked ?? widget.width) + by;
          _asked = asked;
          widget.onResize(asked);
        },
        onHorizontalDragEnd: (_) => _endDrag(),
        onHorizontalDragCancel: _endDrag,
        child: Center(
          child: AnimatedContainer(
            duration: motion(context),
            width: 2,
            color: _hovered || _asked != null
                ? accent
                : accent.withValues(alpha: 0),
          ),
        ),
      ),
    );
  }
}
