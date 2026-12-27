import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/services/notification/notification_service.dart';

/// Services that live as long as the app.
class Instance {
  const Instance({
    required this.db,
    required this.notifications,
    required this.files,
  });

  final AppDatabase db;
  final NotificationService notifications;
  final FileService files;
}
