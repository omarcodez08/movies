import 'package:dio/dio.dart';
import 'package:movies/data/model/movie_model.dart';

class MovieDetailsApi {
  final Dio _dio;

  MovieDetailsApi({Dio? dio}) : _dio = dio ?? Dio();

  Future<MovieModel?> fetchFullMovieDetails(int movieId) async {
    if (movieId <= 0) return null;

    try {
      final response = await _dio.get(
        'https://yts.lt/api/v2/movie_details.json',
        queryParameters: {
          'movie_id': movieId,
          'with_images': true,
          'with_cast': true,
        },
      );

      final rawData = response.data;
      if (rawData is Map) {
        final dataMap = rawData['data'];
        if (dataMap is Map && dataMap['movie'] is Map) {
          return MovieModel.fromJson(
            Map<String, dynamic>.from(dataMap['movie'] as Map),
          );
        }
      }
    } catch (_) {
      // في حالة فشل الشبكة تفضل البيانات الأساسية للفيلم معروضة بدون تعطيل الشاشة
    }
    return null;
  }

  Future<List<MovieModel>> fetchSimilarMovies(int movieId) async {
    if (movieId <= 0) return const [];

    try {
      final response = await _dio.get(
        'https://yts.lt/api/v2/movie_suggestions.json',
        queryParameters: {
          'movie_id': movieId,
        },
      );

      final rawData = response.data;
      if (rawData is Map) {
        final dataMap = rawData['data'];
        final moviesRaw = dataMap is Map ? dataMap['movies'] : null;
        if (moviesRaw is List) {
          final parsed = <MovieModel>[];
          for (final item in moviesRaw) {
            if (item is Map) {
              final model = MovieModel.fromJson(
                Map<String, dynamic>.from(item),
              );
              if (model.id != movieId) {
                parsed.add(model);
              }
            }
          }
          return parsed;
        }
      }
    } catch (_) {
      // في حالة الفشل نبقي على أي قائمة ممررة مسبقاً في _similarMovies
    }
    return const [];
  }

  MovieModel mergeMovieData(MovieModel? current, MovieModel fetched) {
    if (current == null) return fetched;
    return MovieModel(
      id: fetched.id != 0 ? fetched.id : current.id,
      url: fetched.url.isNotEmpty ? fetched.url : current.url,
      imdbCode: fetched.imdbCode.isNotEmpty ? fetched.imdbCode : current.imdbCode,
      title: fetched.title.isNotEmpty ? fetched.title : current.title,
      titleEnglish: fetched.titleEnglish.isNotEmpty
          ? fetched.titleEnglish
          : current.titleEnglish,
      titleLong:
      fetched.titleLong.isNotEmpty ? fetched.titleLong : current.titleLong,
      slug: fetched.slug.isNotEmpty ? fetched.slug : current.slug,
      year: fetched.year != 0 ? fetched.year : current.year,
      rating: fetched.rating != 0.0 ? fetched.rating : current.rating,
      runtime: fetched.runtime != 0 ? fetched.runtime : current.runtime,
      genres: fetched.genres.isNotEmpty ? fetched.genres : current.genres,
      likeCount:
      fetched.likeCount != 0 ? fetched.likeCount : current.likeCount,
      summary: fetched.summary.isNotEmpty ? fetched.summary : current.summary,
      descriptionIntro: fetched.descriptionIntro.isNotEmpty
          ? fetched.descriptionIntro
          : current.descriptionIntro,
      descriptionFull: fetched.descriptionFull.isNotEmpty
          ? fetched.descriptionFull
          : current.descriptionFull,
      synopsis:
      fetched.synopsis.isNotEmpty ? fetched.synopsis : current.synopsis,
      ytTrailerCode: fetched.ytTrailerCode.isNotEmpty
          ? fetched.ytTrailerCode
          : current.ytTrailerCode,
      language:
      fetched.language.isNotEmpty ? fetched.language : current.language,
      mpaRating:
      fetched.mpaRating.isNotEmpty ? fetched.mpaRating : current.mpaRating,
      backgroundImage: fetched.backgroundImage.isNotEmpty
          ? fetched.backgroundImage
          : current.backgroundImage,
      backgroundImageOriginal: fetched.backgroundImageOriginal.isNotEmpty
          ? fetched.backgroundImageOriginal
          : current.backgroundImageOriginal,
      smallCoverImage: fetched.smallCoverImage.isNotEmpty
          ? fetched.smallCoverImage
          : current.smallCoverImage,
      mediumCoverImage: fetched.mediumCoverImage.isNotEmpty
          ? fetched.mediumCoverImage
          : current.mediumCoverImage,
      largeCoverImage: fetched.largeCoverImage.isNotEmpty
          ? fetched.largeCoverImage
          : current.largeCoverImage,
      mediumScreenshotImage1: fetched.mediumScreenshotImage1.isNotEmpty
          ? fetched.mediumScreenshotImage1
          : current.mediumScreenshotImage1,
      mediumScreenshotImage2: fetched.mediumScreenshotImage2.isNotEmpty
          ? fetched.mediumScreenshotImage2
          : current.mediumScreenshotImage2,
      mediumScreenshotImage3: fetched.mediumScreenshotImage3.isNotEmpty
          ? fetched.mediumScreenshotImage3
          : current.mediumScreenshotImage3,
      largeScreenshotImage1: fetched.largeScreenshotImage1.isNotEmpty
          ? fetched.largeScreenshotImage1
          : current.largeScreenshotImage1,
      largeScreenshotImage2: fetched.largeScreenshotImage2.isNotEmpty
          ? fetched.largeScreenshotImage2
          : current.largeScreenshotImage2,
      largeScreenshotImage3: fetched.largeScreenshotImage3.isNotEmpty
          ? fetched.largeScreenshotImage3
          : current.largeScreenshotImage3,
      cast: fetched.cast.isNotEmpty ? fetched.cast : current.cast,
      torrents:
      fetched.torrents.isNotEmpty ? fetched.torrents : current.torrents,
    );
  }
}