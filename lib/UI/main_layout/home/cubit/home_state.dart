import 'package:movies/data/model/movie_model.dart';

enum HomeStatus { initial, loading, success, empty, error }

class HomeState {
  final HomeStatus status;
  final List<MovieModel> featuredMovies;
  final List<MovieModel> actionMovies;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.featuredMovies = const [],
    this.actionMovies = const [],
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<MovieModel>? featuredMovies,
    List<MovieModel>? actionMovies,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      featuredMovies: featuredMovies ?? this.featuredMovies,
      actionMovies: actionMovies ?? this.actionMovies,
      errorMessage: errorMessage,
    );
  }
}