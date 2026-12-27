import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Task a notification points to.
typedef TaskRef = ({int projectId, int taskId});

/// Task reminder notifications.
abstract interface class NotificationService {
  /// Sets up the plugin. Never throws.
  Future<void> init();

  /// Tasks whose notification was tapped, including the one that launched
  /// the app.
  Stream<TaskRef> get opened;

  /// Asks for permission when needed. True if reminders can be shown.
  Future<bool> requestPermission();

  /// Removes everything scheduled in earlier runs.
  Future<void> cancelScheduled();

  Future<void> schedule(
    TaskRef task, {
    required String title,
    required String body,
    required DateTime at,
  });

  Future<void> cancel(int taskId);
}

/// [NotificationService] backed by flutter_local_notifications.
///
/// Browsers and Linux cannot schedule notifications, so there a timer
/// shows them while the app is open.
class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<TaskRef> _opened = StreamController<TaskRef>();
  final Map<int, Timer> _timers = {};
  bool _ready = false;

  /// Whether reminders only fire while the app is open.
  static bool get onlyWhileOpen =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.linux;

  /// Longest single timer; browsers overflow above about 24 days.
  static const Duration _maxTimer = Duration(days: 20);

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_reminders',
      'Task reminders',
      channelDescription: 'Reminders you set on tasks',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    linux: LinuxNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  @override
  Stream<TaskRef> get opened => _opened.stream;

  @override
  Future<void> init() => _guard(() async {
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_task'),
        iOS: darwin,
        macOS: darwin,
        linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        windows: WindowsInitializationSettings(
          appName: 'Task Manager',
          appUserModelId: 'TaskManager.TaskManager.Desktop',
          guid: '6f0c2f0e-51b5-4c0e-9a35-5b0f4f3f8a27',
        ),
      ),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );
    _ready = true;
    if (onlyWhileOpen) return;
    final NotificationAppLaunchDetails? launch = await _plugin
        .getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _open(launch?.notificationResponse?.payload);
    }
  });

  void _open(String? payload) {
    final List<int?>? ids = payload?.split('/').map(int.tryParse).toList();
    if (ids case [final int projectId, final int taskId]) {
      _opened.add((projectId: projectId, taskId: taskId));
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    var granted = false;
    await _guard(() async {
      if (kIsWeb) {
        granted =
            await _plugin
                .resolvePlatformSpecificImplementation<
                  WebFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
        return;
      }
      granted = switch (defaultTargetPlatform) {
        TargetPlatform.android =>
          await _plugin
                  .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin
                  >()
                  ?.requestNotificationsPermission() ??
              false,
        TargetPlatform.iOS =>
          await _plugin
                  .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin
                  >()
                  ?.requestPermissions(alert: true, sound: true) ??
              false,
        TargetPlatform.macOS =>
          await _plugin
                  .resolvePlatformSpecificImplementation<
                    MacOSFlutterLocalNotificationsPlugin
                  >()
                  ?.requestPermissions(alert: true, sound: true) ??
              false,
        _ => true,
      };
    });
    return granted;
  }

  @override
  Future<void> cancelScheduled() async {
    if (!_ready || onlyWhileOpen) return;
    await _guard(_plugin.cancelAllPendingNotifications);
  }

  @override
  Future<void> schedule(
    TaskRef task, {
    required String title,
    required String body,
    required DateTime at,
  }) async {
    if (!_ready) return;
    final payload = '${task.projectId}/${task.taskId}';
    if (onlyWhileOpen) {
      _startTimer(task.taskId, at, () {
        unawaited(
          _guard(
            () => _plugin.show(
              id: task.taskId,
              title: title,
              body: body,
              notificationDetails: _details,
              payload: payload,
            ),
          ),
        );
      });
      return;
    }
    await _guard(
      () => _plugin.zonedSchedule(
        id: task.taskId,
        title: title,
        body: body,
        // A single moment in time, so UTC is exact in every time zone.
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      ),
    );
  }

  void _startTimer(int id, DateTime at, void Function() show) {
    _timers.remove(id)?.cancel();
    final Duration left = at.difference(DateTime.now());
    _timers[id] = left > _maxTimer
        ? Timer(_maxTimer, () => _startTimer(id, at, show))
        : Timer(left.isNegative ? Duration.zero : left, () {
            _timers.remove(id);
            show();
          });
  }

  @override
  Future<void> cancel(int taskId) async {
    _timers.remove(taskId)?.cancel();
    if (!_ready || onlyWhileOpen) return;
    await _guard(() => _plugin.cancel(id: taskId));
  }

  /// Reminders are an extra: a plugin failure must not break the app.
  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } catch (e, s) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: e,
          stack: s,
          library: 'notifications',
          silent: true,
        ),
      );
    }
  }
}
