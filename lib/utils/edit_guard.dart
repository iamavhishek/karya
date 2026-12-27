/// Asks before unsaved text is thrown away. Open editors register
/// themselves; navigation calls [canLeave] first.
class EditGuard {
  final Set<Future<bool> Function()> _editors = {};

  /// [confirm] returns true when it is fine to leave.
  void register(Future<bool> Function() confirm) => _editors.add(confirm);

  void unregister(Future<bool> Function() confirm) => _editors.remove(confirm);

  Future<bool> canLeave() async {
    for (final Future<bool> Function() confirm in _editors.toList()) {
      if (!await confirm()) return false;
    }
    return true;
  }
}
