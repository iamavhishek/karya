part of 'backup_bloc.dart';

final class BackupState extends Equatable implements HasMutationResult {
  const BackupState({this.busy = false, this.result});

  final bool busy;

  /// After an export, `id` is 1 when a file was saved and null when the
  /// user cancelled.
  @override
  final MutationResult? result;

  @override
  List<Object?> get props => [busy, result];
}
