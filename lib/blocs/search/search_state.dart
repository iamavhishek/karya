part of 'search_bloc.dart';

enum SearchStatus { idle, loading, ready, failure }

final class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.results = const [],
  });

  final SearchStatus status;
  final String query;
  final List<Task> results;

  @override
  List<Object?> get props => [status, query, results];
}
