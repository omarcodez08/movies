import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/UI/main_layout/search/cubit/search_state.dart';
import 'package:movies/data/model/movie_model.dart';
import 'package:movies/data/model/movies_response_model.dart';

class SearchCubit extends Cubit<SearchState> {
  final Dio _dio;
  Timer? _debounce;

  SearchCubit({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: 'https://yts.lt/api/v2/',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ),
        super(const SearchState());

  void onQueryChanged(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      emit(const SearchState(
        status: SearchStatus.initial,
        movies: [],
        query: '',
      ));
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 450), () {
      searchMovies(trimmed);
    });
  }

  Future<void> searchMovies(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    emit(state.copyWith(
      status: SearchStatus.loading,
      query: trimmed,
      errorMessage: null,
    ));

    try {
      final response = await _dio.get(
        'list_movies.json',
        queryParameters: {
          'query_term': trimmed,
          'limit': 30,
        },
      );

      final model = MoviesResponseModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );

      if (model.movies.isEmpty) {
        emit(state.copyWith(
          status: SearchStatus.empty,
          movies: const [],
        ));
      } else {
        emit(state.copyWith(
          status: SearchStatus.success,
          movies: model.movies,
        ));
      }
    } on DioException catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.message ?? 'Network error occurred',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void clearSearch() {
    _debounce?.cancel();
    emit(const SearchState(
      status: SearchStatus.initial,
      movies: [],
      query: '',
    ));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}