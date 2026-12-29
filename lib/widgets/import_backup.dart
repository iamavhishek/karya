import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/backup/backup_bloc.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/utils/mutation.dart';
import 'package:task_manager/widgets/app_dialog.dart';

/// Lets the user choose a backup and replaces all data with it. Asks before
/// that, unless there is nothing to lose ([ask] is false). Whether it was
/// restored.
Future<bool> importBackup(BuildContext context, {bool ask = true}) async {
  final BackupBloc bloc = context.read<BackupBloc>();
  final String? json;
  try {
    json = await context.read<FileService>().pickText();
  } catch (_) {
    if (context.mounted) showMessage(context, 'The file could not be read');
    return false;
  }
  if (json == null || !context.mounted) return false;
  if (ask) {
    final bool sure = await confirm(
      context,
      title: 'Replace all data?',
      message:
          'Everything in the app is replaced by the backup. '
          'Export your current data first if you may need it.',
      action: 'Replace all data',
      danger: true,
    );
    if (!sure || !context.mounted) return false;
  }
  final String data = json;
  final MutationResult result = await context.send(
    bloc,
    (r) => BackupImported(r, data),
    success: 'Backup restored',
  );
  return result.ok;
}
