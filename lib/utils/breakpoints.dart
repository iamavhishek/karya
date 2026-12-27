/// Layout class of the window.
enum WindowSize {
  /// Phones: bottom bar, one column at a time, full-screen details.
  compact,

  /// Tablets and small windows: icon rail, details over the page.
  medium,

  /// Desktop: sidebar, details over the page.
  expanded;

  static WindowSize of(double width) => switch (width) {
    < 600 => compact,
    < 1100 => medium,
    _ => expanded,
  };
}
