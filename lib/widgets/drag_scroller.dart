import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/task/task.dart';

/// Scrolls registered areas while a dragged task is near their edge.
class DragScroller {
  final Map<ScrollController, GlobalKey> _areas = {};
  Timer? _timer;
  Offset? _pointer;
  DateTime _lastPageTurn = DateTime(0);

  static const double _edge = 48;
  static const double _speed = 12;

  void add(ScrollController controller, GlobalKey area) =>
      _areas[controller] = area;

  void remove(ScrollController controller) => _areas.remove(controller);

  void update(Offset pointer) {
    _pointer = pointer;
    _timer ??= Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    final Offset? pointer = _pointer;
    if (pointer == null) return;
    for (final MapEntry(key: controller, value: area) in _areas.entries) {
      final RenderObject? box = area.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !controller.hasClients) {
        continue;
      }
      final Rect rect = box.localToGlobal(Offset.zero) & box.size;
      if (!rect.contains(pointer)) continue;
      final ScrollPosition position = controller.position;
      final horizontal = position.axis == Axis.horizontal;
      final (double at, double start, double end) = horizontal
          ? (pointer.dx, rect.left, rect.right)
          : (pointer.dy, rect.top, rect.bottom);
      final direction = at < start + _edge
          ? -1
          : at > end - _edge
          ? 1
          : 0;
      if (direction == 0) continue;
      if (controller is PageController) {
        _turnPage(controller, direction);
      } else {
        final double target = (position.pixels + direction * _speed).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        );
        if (target != position.pixels) controller.jumpTo(target);
      }
    }
  }

  void _turnPage(PageController controller, int direction) {
    final now = DateTime.now();
    if (now.difference(_lastPageTurn) < const Duration(milliseconds: 700)) {
      return;
    }
    _lastPageTurn = now;
    controller.animateToPage(
      (controller.page ?? 0).round() + direction,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }
}

/// Makes [child] draggable: at once with a mouse platform, after a long
/// press on phones and tablets so scrolling still works.
class TaskDraggable extends StatelessWidget {
  const TaskDraggable({
    super.key,
    required this.task,
    required this.scroller,
    required this.feedback,
    required this.child,
  });

  final Task task;
  final DragScroller scroller;
  final Widget feedback;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool touch =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    // The pointer is the drag position; the picture hangs just beside it.
    final picture = Transform.translate(
      offset: const Offset(-24, -20),
      child: Transform.rotate(
        angle: 0.02,
        child: Material(color: Colors.transparent, child: feedback),
      ),
    );
    final faded = Opacity(opacity: 0.35, child: child);
    void update(DragUpdateDetails d) => scroller.update(d.globalPosition);
    if (touch) {
      return LongPressDraggable<Task>(
        data: task,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: picture,
        childWhenDragging: faded,
        onDragUpdate: update,
        onDragEnd: (_) => scroller.stop(),
        onDraggableCanceled: (_, _) => scroller.stop(),
        onDragCompleted: scroller.stop,
        child: child,
      );
    }
    return Draggable<Task>(
      data: task,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: picture,
      childWhenDragging: faded,
      onDragUpdate: update,
      onDragEnd: (_) => scroller.stop(),
      onDraggableCanceled: (_, _) => scroller.stop(),
      onDragCompleted: scroller.stop,
      child: child,
    );
  }
}

/// Accepts tasks dropped before or after [child], with a line that shows
/// where the task will land.
class TaskDropSlot extends StatefulWidget {
  const TaskDropSlot({
    super.key,
    required this.onDrop,
    required this.child,
    this.accepts,
  });

  /// [after] is true for the lower half.
  final void Function(Task task, {required bool after}) onDrop;
  final bool Function(Task task)? accepts;
  final Widget child;

  @override
  State<TaskDropSlot> createState() => _TaskDropSlotState();
}

class _TaskDropSlotState extends State<TaskDropSlot> {
  bool? _after;

  bool _isAfter(Offset global) {
    final box = context.findRenderObject()! as RenderBox;
    return box.globalToLocal(global).dy > box.size.height / 2;
  }

  @override
  Widget build(BuildContext context) => DragTarget<Task>(
    onWillAcceptWithDetails: (d) => widget.accepts?.call(d.data) ?? true,
    onMove: (d) {
      if (!(widget.accepts?.call(d.data) ?? true)) return;
      final bool after = _isAfter(d.offset);
      if (after != _after) setState(() => _after = after);
    },
    onLeave: (_) => setState(() => _after = null),
    onAcceptWithDetails: (d) {
      final bool after = _isAfter(d.offset);
      setState(() => _after = null);
      widget.onDrop(d.data, after: after);
    },
    builder: (context, _, _) => Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (_after case final after?)
          Positioned(
            left: 0,
            right: 0,
            top: after ? null : -1,
            bottom: after ? -1 : null,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    ),
  );
}
