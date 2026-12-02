import 'package:movies/data/model/movie_model.dart';

class MovieDetailsState {
  final MovieModel? movie;
  final List<MovieModel> similarMovies;
  final bool isLoadingDetails;
  final bool isBookmarked;

  const MovieDetailsState({
    this.movie,
    this.similarMovies = const [],
    this.isLoadingDetails = false,
    this.isBookmarked = false,
  });

  MovieDetailsState copyWith({
    MovieModel? movie,
    List<MovieModel>? similarMovies,
    bool? isLoadingDetails,
    bool? isBookmarked,
  }) {
    return MovieDetailsState(
      movie: movie ?? this.movie,
      similarMovies: similarMovies ?? this.similarMovies,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}