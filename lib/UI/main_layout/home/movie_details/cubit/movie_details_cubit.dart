import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/UI/main_layout/home/movie_details/cubit/movie_details_state.dart';
import 'package:movies/UI/main_layout/home/movie_details/movie_details_api.dart';
import 'package:movies/core/remote/network/firestore_manager.dart';
import 'package:movies/data/model/movie_model.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final MovieDetailsApi _api;

  MovieDetailsCubit({
    MovieDetailsApi? api,
    MovieModel? initialMovie,
    List<MovieModel> initialSimilar = const [],
  })  : _api = api ?? MovieDetailsApi(),
        super(
        MovieDetailsState(
          movie: initialMovie,
          similarMovies: initialSimilar,
        ),
      );

  Future<void> toggleBookmark() async {
    final movie = state.movie;
    if (movie == null || movie.id <= 0) return;

    final nextState = !state.isBookmarked;
    emit(state.copyWith(isBookmarked: nextState));

    if (nextState) {
      await FirestoreManager.addToWatchlist(movie);
    } else {
      await FirestoreManager.removeFromWatchlist(movie.id);
    }
  }

  Future<void> init(MovieModel? initialMovie) async {
    final movie = initialMovie ?? state.movie;
    final movieId = movie?.id ?? 0;
    if (movie == null || movieId <= 0) return;
    await Future.wait([
      FirestoreManager.addToHistory(movie),
      _checkWatchlistStatus(movieId),
      _loadFullDetails(movieId),
      _loadSimilarMovies(movieId),
    ]);
  }

  Future<void> _checkWatchlistStatus(int movieId) async {
    final saved = await FirestoreManager.isInWatchlist(movieId);
    if (!isClosed) {
      emit(state.copyWith(isBookmarked: saved));
    }
  }

  Future<String?> openMovieOnWebsite(MovieModel? movie) async {
    final targetUrl = _resolveMovieUrl(movie);
    if (targetUrl.isEmpty) {
      return 'Movie link is not available';
    }

    final uri = Uri.tryParse(targetUrl);
    if (uri == null) {
      return 'Invalid movie link';
    }

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      return 'Could not open the website';
    }
    return null;
  }

  String _resolveMovieUrl(MovieModel? movie) {
    if (movie == null) return '';
    if (movie.url.trim().isNotEmpty) {
      return movie.url.trim();
    }
    if (movie.ytTrailerCode.trim().isNotEmpty) {
      return 'https://www.youtube.com/watch?v=${movie.ytTrailerCode.trim()}';
    }
    if (movie.slug.trim().isNotEmpty) {
      return 'https://yts.lt/movies/${movie.slug.trim()}';
    }
    return '';
  }

  Future<void> _loadFullDetails(int movieId) async {
    final currentMovie = state.movie;
    final hasCast = currentMovie?.cast.isNotEmpty == true;
    final hasScreenshots = _hasScreenshots(currentMovie);
    if (hasCast && hasScreenshots) return;

    emit(state.copyWith(isLoadingDetails: true));

    final updated = await _api.fetchFullMovieDetails(movieId);
    if (updated != null) {
      final mergedMovie = _api.mergeMovieData(state.movie, updated);
      emit(
        state.copyWith(
          movie: mergedMovie,
          isLoadingDetails: false,
        ),
      );

      await FirestoreManager.addToHistory(mergedMovie);
      if (state.isBookmarked) {
        await FirestoreManager.addToWatchlist(mergedMovie);
      }
    } else {
      emit(state.copyWith(isLoadingDetails: false));
    }
  }

  Future<void> _loadSimilarMovies(int movieId) async {
    final similar = await _api.fetchSimilarMovies(movieId);
    if (similar.isNotEmpty) {
      emit(state.copyWith(similarMovies: similar));
    }
  }

  bool _hasScreenshots(MovieModel? movie) {
    if (movie == null) return false;
    return movie.largeScreenshotImage1.isNotEmpty ||
        movie.mediumScreenshotImage1.isNotEmpty ||
        movie.largeScreenshotImage2.isNotEmpty ||
        movie.mediumScreenshotImage2.isNotEmpty ||
        movie.largeScreenshotImage3.isNotEmpty ||
        movie.mediumScreenshotImage3.isNotEmpty;
  }
}