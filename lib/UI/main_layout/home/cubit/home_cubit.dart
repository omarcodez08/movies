import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies/core/remote/network/api_manager.dart';
import 'package:movies/UI/main_layout/home/cubit/home_state.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  final ApiManager _apiManager;
  bool _hasLoaded = false;

  HomeCubit(this._apiManager) : super(const HomeState());

  Future<void> loadHomeData({bool forceRefresh = false}) async {
    if (_hasLoaded && !forceRefresh) return;

    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));

    try {
      final results = await Future.wait([
        _apiManager.getFeaturedMovies(limit: 10),
        _apiManager.getMoviesByGenre(genre: 'Action', limit: 15),
      ]);

      final featured = results[0].movies;
      final action = results[1].movies;

      if (featured.isEmpty && action.isEmpty) {
        emit(state.copyWith(
          status: HomeStatus.empty,
          featuredMovies: const [],
          actionMovies: const [],
        ));
        return;
      }

      _hasLoaded = true;
      emit(state.copyWith(
        status: HomeStatus.success,
        featuredMovies: featured,
        actionMovies: action,
      ));
    } on DioException catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.message ?? 'Network error occurred',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}