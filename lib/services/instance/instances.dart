import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/services/instance/instance.dart';
import 'package:task_manager/services/notification/notification_service.dart';

/// Creates the app's services. Call once at startup.
Future<Instance> makeInstance() async {
  final notifications = LocalNotificationService();
  await notifications.init();
  return Instance(
    db: AppDatabase(),
    notifications: notifications,
    files: DeviceFileService(),
  );
}
