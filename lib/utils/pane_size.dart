import 'dart:math' as math;

/// How far a part of the window can be resized, as shares of the room it is
/// in: 0.5 is half of it.
enum PaneSize {
  sidebar(min: 0.12, max: 0.35, floor: 160),
  taskPanel(min: 0.30, max: 0.85, floor: 360),
  boardColumn(min: 0.15, max: 0.80, floor: 200),
  sectionList(min: 0.15, max: 0.40, floor: 160);

  const PaneSize({required this.min, required this.max, required this.floor});

  final double min;
  final double max;

  /// Pixels the content needs, for windows where [min] would be too little.
  final double floor;

  /// Name of the pane in the pane bloc, with [id] when there are several.
  String key([int? id]) => id == null ? name : '$name $id';

  /// [asked] kept within the limits of a [room]. The width a pane has by
  /// itself, [normal], is always allowed.
  double limit(double asked, {required double room, required double normal}) =>
      asked.clamp(
        math.min(normal, math.max(min * room, floor)),
        math.max(normal, max * room),
      );

  /// Width for a [share] of the [room]; [normal] when it was never resized.
  double width(double? share, {required double room, required double normal}) =>
      share == null ? normal : limit(share * room, room: room, normal: normal);
}
