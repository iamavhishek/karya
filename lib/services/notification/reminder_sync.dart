import 'package:flutter/foundation.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/repositories/task/task_repo.dart';
import 'package:task_manager/services/notification/notification_service.dart';

/// Keeps scheduled notifications equal to the stored reminders, after edits,
/// done, delete, archive or import.
class ReminderSync {
  ReminderSync({required this._tasks, required this._notifications});

  /// iOS keeps at most 64 pending notifications.
  static const int maxPending = 60;

  final TaskRepo _tasks;
  final NotificationService _notifications;
  final Map<int, (DateTime, String)> _scheduled = {};
  Future<void> _queue = Future<void>.value();

  void start() {
    _enqueue(_notifications.cancelScheduled);
    refresh();
  }

  /// Call after any change that can affect reminders.
  void refresh() =>
      _enqueue(() async => _apply(await _tasks.getUpcomingReminders()));

  /// One at a time; a failure is reported and does not stop later ones.
  void _enqueue(Future<void> Function() work) => _queue = _queue
      .then((_) => work())
      .catchError(
        (Object error, StackTrace stack) => FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'reminders',
          ),
        ),
      );

  Future<void> _apply(List<Task> due) async {
    final Map<int, Task> wanted = {
      for (final t in due.take(maxPending)) t.id: t,
    };
    for (final int id in _scheduled.keys.toList()) {
      if (wanted.containsKey(id)) continue;
      // A reminder that already fired stays visible until dismissed.
      final bool fired = !_scheduled.remove(id)!.$1.isAfter(DateTime.now());
      if (!fired) await _notifications.cancel(id);
    }
    for (final Task t in wanted.values) {
      final (DateTime, String) entry = (t.reminderAt!, '${t.key} ${t.title}');
      if (_scheduled[t.id] == entry) continue;
      _scheduled[t.id] = entry;
      await _notifications.schedule(
        (projectId: t.projectId, taskId: t.id),
        title: t.key,
        body: t.title,
        at: t.reminderAt!,
      );
    }
  }
}
