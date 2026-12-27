part of 'backup_bloc.dart';

sealed class BackupEvent extends Equatable {
  const BackupEvent(this.requestId);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

/// Lets the user save all data to a file.
final class BackupExported extends BackupEvent {
  const BackupExported(super.requestId);
}

/// Replaces all data with [json].
final class BackupImported extends BackupEvent {
  const BackupImported(super.requestId, this.json);
  final String json;

  @override
  List<Object?> get props => [requestId, json];
}
