import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/UI/main_layout/browse/cubit/browse_state.dart';
import 'package:movies/data/model/movie_model.dart';
import 'package:movies/data/model/movies_response_model.dart';

class BrowseCubit extends Cubit<BrowseState> {
  final Dio _dio;
  final Map<String, List<MovieModel>> _genreCache = {};

  BrowseCubit({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: 'https://yts.lt/api/v2/',
          connectTimeout:  Duration(seconds: 15),
          receiveTimeout: Duration(seconds: 15),
        ),
      ),
        super(BrowseState());

  Future<void> selectGenre(String genre, {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        state.selectedGenre == genre &&
        state.status == BrowseStatus.success) {
      return;
    }

    if (!forceRefresh && _genreCache.containsKey(genre)) {
      final cached = _genreCache[genre]!;
      emit(state.copyWith(
        selectedGenre: genre,
        status: cached.isEmpty ? BrowseStatus.empty : BrowseStatus.success,
        movies: cached,
        errorMessage: null,
      ));
      return;
    }

    emit(state.copyWith(
      selectedGenre: genre,
      status: BrowseStatus.loading,
      errorMessage: null,
    ));

    try {
      final response = await _dio.get(
        'list_movies.json',
        queryParameters: {
          'genre': genre,
          'limit': 30,
          'sort_by': 'rating',
        },
      );

      final model = MoviesResponseModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );

      _genreCache[genre] = model.movies;

      if (model.movies.isEmpty) {
        emit(state.copyWith(
          status: BrowseStatus.empty,
          movies: const [],
        ));
      } else {
        emit(state.copyWith(
          status: BrowseStatus.success,
          movies: model.movies,
        ));
      }
    } on DioException catch (e) {
      emit(state.copyWith(
        status: BrowseStatus.error,
        errorMessage: e.message ?? 'Network error occurred',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BrowseStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}