import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:movies/data/model/movies_response_model.dart';

@lazySingleton
class ApiManager {
  final Dio _dio;

  ApiManager()
      : _dio = Dio(
    BaseOptions(
      baseUrl: 'https://yts.pw/api/v2/',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<MoviesResponseModel> getFeaturedMovies({
    int limit = 10,
    int page = 1,
    String sortBy = 'download_count',
  }) async {
    final response = await _dio.get(
      'list_movies.json',
      queryParameters: {
        'limit': limit,
        'page': page,
        'sort_by': sortBy,
        'order_by': 'desc',
      },
    );
    return MoviesResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<MoviesResponseModel> getMoviesByGenre({
    required String genre,
    int limit = 15,
    int page = 1,
  }) async {
    final response = await _dio.get(
      'list_movies.json',
      queryParameters: {
        'genre': genre,
        'limit': limit,
        'page': page,
        'sort_by': 'rating',
        'order_by': 'desc',
      },
    );
    return MoviesResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}