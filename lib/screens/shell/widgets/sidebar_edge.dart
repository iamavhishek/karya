import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/resize_handle.dart';

/// Right edge of the sidebar: drag it to resize, or use the round button that
/// sticks out of it to collapse and expand. Its middle lies on the edge.
class SidebarEdge extends StatelessWidget {
  const SidebarEdge({
    super.key,
    required this.open,
    required this.sidebarWidth,
    required this.onToggle,
    required this.onResize,
    required this.onReset,
  });

  /// Whether the sidebar is wide.
  final bool open;

  /// Width of the sidebar as it is shown now.
  final double sidebarWidth;
  final VoidCallback onToggle;
  final ValueChanged<double> onResize;
  final VoidCallback onReset;

  static const double width = 32;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: width / 2 - 4,
          width: 8,
          child: ResizeHandle(
            width: sidebarWidth,
            onResize: onResize,
            onReset: onReset,
          ),
        ),
        // Where the line below the top bar meets the edge, clear of the title.
        Positioned(
          top: 56 - width / 2,
          width: width,
          height: width,
          child: Tooltip(
            message: open ? 'Collapse sidebar' : 'Expand sidebar',
            child: Semantics(
              button: true,
              child: InkResponse(
                onTap: onToggle,
                radius: width / 2,
                child: Center(
                  child: Material(
                    color: c.surface,
                    elevation: 2,
                    shadowColor: Colors.black54,
                    shape: CircleBorder(side: BorderSide(color: c.border)),
                    child: SizedBox.square(
                      dimension: 24,
                      child: Icon(
                        open ? Icons.chevron_left : Icons.chevron_right,
                        size: 18,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
