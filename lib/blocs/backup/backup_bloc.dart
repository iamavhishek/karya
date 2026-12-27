import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/repositories/backup/backup_repo.dart';
import 'package:task_manager/services/file/file_service.dart';
import 'package:task_manager/utils/mutation.dart';

part 'backup_event.dart';
part 'backup_state.dart';

/// Backup export and import.
class BackupBloc extends Bloc<BackupEvent, BackupState> {
  BackupBloc({required this._repo, required this._files})
    : super(const BackupState()) {
    on<BackupExported>(
      (e, emit) => _run(e, emit, () async {
        final String day = DateTime.now().toIso8601String().substring(0, 10);
        final bool saved = await _files.saveText(
          'task-manager-$day.json',
          await _repo.export(),
        );
        return saved ? 1 : null;
      }),
    );
    on<BackupImported>(
      (e, emit) => _run(e, emit, () async {
        await _repo.import(e.json);
        return null;
      }),
    );
  }

  final BackupRepo _repo;
  final FileService _files;

  Future<void> _run(
    BackupEvent e,
    Emitter<BackupState> emit,
    Future<int?> Function() write,
  ) async {
    emit(const BackupState(busy: true));
    final MutationResult result = await runMutation(
      e.requestId,
      write,
      onUnexpected: addError,
    );
    emit(BackupState(result: result));
  }
}
