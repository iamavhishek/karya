import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_manager/services/db/db_exceptions.dart';

/// Outcome of one write event, matched to its sender by [requestId].
class MutationResult extends Equatable {
  const MutationResult(this.requestId, {this.id, this.error, this.message});

  final int requestId;

  /// Id of a created row.
  final int? id;

  /// Message for the user; null on success.
  final String? error;

  /// Something worth telling the user after a success.
  final String? message;

  bool get ok => error == null;

  @override
  List<Object?> get props => [requestId, id, error, message];
}

/// A bloc state that reports write outcomes.
abstract interface class HasMutationResult {
  MutationResult? get result;
}

/// Whether a write succeeded between two states of a bloc. Used by listeners
/// that refresh other blocs.
bool wroteData(HasMutationResult before, HasMutationResult after) =>
    before.result != after.result && (after.result?.ok ?? false);

int _lastRequestId = 0;

/// Adds the event built by [make] and waits for its outcome.
Future<MutationResult> sendMutation<E, S extends HasMutationResult>(
  Bloc<E, S> bloc,
  E Function(int requestId) make,
) {
  final int id = ++_lastRequestId;
  final Future<MutationResult?> outcome = bloc.stream
      .map((s) => s.result)
      .firstWhere(
        (r) => r?.requestId == id,
        orElse: () => MutationResult(id, error: 'The app is closing'),
      );
  bloc.add(make(id));
  return outcome.then((r) => r!);
}

/// Runs [write] and turns failures into a readable [MutationResult].
Future<MutationResult> runMutation(
  int requestId,
  Future<int?> Function() write, {
  required void Function(Object error, StackTrace stack) onUnexpected,
}) async {
  try {
    return MutationResult(requestId, id: await write());
  } on DbException catch (e) {
    return MutationResult(requestId, error: describeDbException(e));
  } catch (e, s) {
    onUnexpected(e, s);
    return MutationResult(requestId, error: 'Something went wrong. Try again.');
  }
}
