import 'package:movies/data/model/movie_model.dart';

enum SearchStatus { initial, loading, success, empty, error }

class SearchState {
  final SearchStatus status;
  final List<MovieModel> movies;
  final String query;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.movies = const [],
    this.query = '',
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    List<MovieModel>? movies,
    String? query,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      query: query ?? this.query,
      errorMessage: errorMessage,
    );
  }
}