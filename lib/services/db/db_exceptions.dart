/// Rule violations raised by the database layer. Blocs map these to the
/// error states shown in the UI.
sealed class DbException implements Exception {
  const DbException();
}

/// A project key, project name, column, label, sprint or member already
/// uses this name (case-insensitive where the domain says so).
final class DuplicateNameException extends DbException {
  const DuplicateNameException(this.name);
  final String name;

  @override
  String toString() => 'DuplicateNameException(name: "$name")';
}

/// Input breaks a domain rule (empty title, invalid key, incompatible
/// parent/type, cross-project reference, sprint date order...).
final class InvalidInputException extends DbException {
  const InvalidInputException(this.message);
  final String message;

  @override
  String toString() => 'InvalidInputException($message)';
}

/// No row with this id.
final class NotFoundException extends DbException {
  const NotFoundException(this.entity, this.id);
  final String entity;
  final int id;

  @override
  String toString() => 'NotFoundException($entity #$id)';
}

/// A column with tasks can't be deleted without a target column.
final class ColumnNotEmptyException extends DbException {
  const ColumnNotEmptyException([this.columnId]);
  final int? columnId;

  @override
  String toString() => 'ColumnNotEmptyException(columnId: $columnId)';
}

/// A sprint lifecycle rule was broken (start/complete/delete in the wrong
/// state, or a second active sprint).
final class SprintStateException extends DbException {
  const SprintStateException(this.message);
  final String message;

  @override
  String toString() => 'SprintStateException($message)';
}

/// Message for the user.
String describeDbException(DbException e) => switch (e) {
  DuplicateNameException(:final name) => '"$name" is already used',
  InvalidInputException(:final message) => message,
  NotFoundException(:final entity) => '$entity no longer exists',
  ColumnNotEmptyException() => 'Choose where to move the tasks first',
  SprintStateException(:final message) => message,
};
