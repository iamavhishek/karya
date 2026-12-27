import 'dart:convert';

import 'package:task_manager/repositories/backup/backup_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/backup_dao.dart';
import 'package:task_manager/services/db/db_exceptions.dart';

/// [BackupRepo] backed by the local drift database.
class BackupRepoImpl implements BackupRepo {
  BackupRepoImpl(AppDatabase db) : _dao = db.backupDao;

  static const String _app = 'task_manager';
  static const int _version = 3;

  final BackupDao _dao;

  @override
  Future<String> export() async => jsonEncode({
    'app': _app,
    'version': _version,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'data': await _dao.dump(),
  });

  @override
  Future<void> import(String json) async {
    final Object? root;
    try {
      root = jsonDecode(json);
    } on FormatException {
      throw const InvalidInputException('This file is not a backup');
    }
    if (root case {
      'app': _app,
      'version': final int version,
      'data': final Map<String, dynamic> data,
    }) {
      if (version > _version) {
        throw const InvalidInputException(
          'This backup was made by a newer version of the app',
        );
      }
      return _dao.restore(data);
    }
    throw const InvalidInputException('This file is not a backup');
  }
}
