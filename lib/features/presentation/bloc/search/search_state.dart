part of 'search_bloc.dart';

enum SearchStatus { idle, loading, success, failure }

final class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.status = SearchStatus.idle,
    this.results = const [],
    this.errorMessage,
  });

  final String query;
  final SearchStatus status;
  final List<ProductEntity> results;
  final String? errorMessage;

  SearchState copyWith({
    String? query,
    SearchStatus? status,
    List<ProductEntity>? results,
    String? errorMessage,
  }) {
    return SearchState(
      query: query ?? this.query,
      status: status ?? this.status,
      results: results ?? this.results,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [query, status, results, errorMessage];
}
