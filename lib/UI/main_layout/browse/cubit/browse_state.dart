import 'package:movies/data/model/movie_model.dart';

enum BrowseStatus { initial, loading, success, empty, error }

class BrowseState {
  final BrowseStatus status;
  final List<String> genres;
  final String selectedGenre;
  final List<MovieModel> movies;
  final String? errorMessage;

  const BrowseState({
    this.status = BrowseStatus.initial,
    this.genres = const [
      'Action',
      'Adventure',
      'Animation',
      'Biography',
      'Comedy',
      'Crime',
      'Documentary',
      'Drama',
      'Family',
      'Fantasy',
      'History',
      'Horror',
      'Music',
      'Mystery',
      'Romance',
      'Sci-Fi',
      'Sport',
      'Thriller',
      'War',
      'Western',
    ],
    this.selectedGenre = 'Action',
    this.movies = const [],
    this.errorMessage,
  });

  BrowseState copyWith({
    BrowseStatus? status,
    List<String>? genres,
    String? selectedGenre,
    List<MovieModel>? movies,
    String? errorMessage,
  }) {
    return BrowseState(
      status: status ?? this.status,
      genres: genres ?? this.genres,
      selectedGenre: selectedGenre ?? this.selectedGenre,
      movies: movies ?? this.movies,
      errorMessage: errorMessage,
    );
  }
}