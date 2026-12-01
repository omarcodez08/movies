import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/UI/main_layout/home/movie_details/cubit/movie_details_cubit.dart';
import 'package:movies/UI/main_layout/home/movie_details/cubit/movie_details_state.dart';
import 'package:movies/UI/main_layout/home/movie_details/widgets/movie_details_actions_stats.dart';
import 'package:movies/UI/main_layout/home/movie_details/widgets/movie_details_cast.dart';
import 'package:movies/UI/main_layout/home/movie_details/widgets/movie_details_genres.dart';
import 'package:movies/UI/main_layout/home/movie_details/widgets/movie_details_header.dart';
import 'package:movies/UI/main_layout/home/movie_details/widgets/movie_details_screenshots.dart';
import 'package:movies/UI/main_layout/home/movie_details/widgets/movie_details_similar.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/core/resources/strings_manager.dart';
import 'package:movies/data/model/movie_model.dart';

class MovieDetails extends StatelessWidget {
  final MovieModel? movie;
  final List<MovieModel> similarMovies;
  final VoidCallback? onWatchTap;
  final VoidCallback? onPlayTap;

  const MovieDetails({
    super.key,
    this.movie,
    this.similarMovies = const [],
    this.onWatchTap,
    this.onPlayTap,
  });

  void _navigateBackToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _handleWatchTap(
      BuildContext context,
      MovieModel? currentMovie,
      ) async {
    if (onWatchTap != null) {
      onWatchTap!();
      return;
    }

    final error = await context
        .read<MovieDetailsCubit>()
        .openMovieOnWebsite(currentMovie);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: ColorsManager.errorRed,
        ),
      );
    }
  }

  String _resolveHeroImage(MovieModel? movie) {
    if (movie == null) return '';
    if (movie.largeCoverImage.isNotEmpty) return movie.largeCoverImage;
    if (movie.backgroundImageOriginal.isNotEmpty) {
      return movie.backgroundImageOriginal;
    }
    if (movie.backgroundImage.isNotEmpty) return movie.backgroundImage;
    if (movie.mediumCoverImage.isNotEmpty) return movie.mediumCoverImage;
    return movie.smallCoverImage;
  }

  List<String> _resolveScreenshots(MovieModel? movie) {
    if (movie == null) return const [];
    final pairs = [
      (movie.largeScreenshotImage1, movie.mediumScreenshotImage1),
      (movie.largeScreenshotImage2, movie.mediumScreenshotImage2),
      (movie.largeScreenshotImage3, movie.mediumScreenshotImage3),
    ];
    final result = <String>[];
    for (final (large, medium) in pairs) {
      final url = large.isNotEmpty ? large : medium;
      if (url.isNotEmpty) result.add(url);
    }
    return result;
  }

  String _resolveSummary(MovieModel? movie) {
    if (movie == null) return '';
    if (movie.summary.trim().isNotEmpty) return movie.summary.trim();
    if (movie.descriptionFull.trim().isNotEmpty) {
      return movie.descriptionFull.trim();
    }
    if (movie.synopsis.trim().isNotEmpty) return movie.synopsis.trim();
    return movie.descriptionIntro.trim();
  }

  String _resolvePoster(MovieModel movie) {
    if (movie.mediumCoverImage.isNotEmpty) return movie.mediumCoverImage;
    if (movie.largeCoverImage.isNotEmpty) return movie.largeCoverImage;
    if (movie.smallCoverImage.isNotEmpty) return movie.smallCoverImage;
    return movie.backgroundImage;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MovieDetailsCubit(
        initialMovie: movie,
        initialSimilar: similarMovies,
      )..init(movie),
      child: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
        builder: (context, state) {
          final currentMovie = state.movie ?? movie;
          final title = currentMovie?.title.isNotEmpty == true
              ? currentMovie!.title
              : (currentMovie?.titleEnglish.isNotEmpty == true
              ? currentMovie!.titleEnglish
              : 'Movie Details');
          final yearText = (currentMovie != null && currentMovie.year > 0)
              ? '${currentMovie.year}'
              : '';
          final heroUrl = _resolveHeroImage(currentMovie);
          final screenshots = _resolveScreenshots(currentMovie);
          final summaryText = _resolveSummary(currentMovie);
          final castList = currentMovie?.cast ?? const <CastModel>[];
          final genresList = currentMovie?.genres ?? const <String>[];

          return Scaffold(
            backgroundColor: ColorsManager.primaryDark,
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 32.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MovieDetailsHeader(
                    title: title,
                    yearText: yearText,
                    heroUrl: heroUrl,
                    isBookmarked: state.isBookmarked,
                    onBackTap: () => _navigateBackToHome(context),
                    onBookmarkTap: () {
                      context.read<MovieDetailsCubit>().toggleBookmark();
                    },
                    onPlayTap: onPlayTap ?? () => _handleWatchTap(context, currentMovie),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MovieDetailsActionsStats(
                          movie: currentMovie,
                          onWatchTap: () => _handleWatchTap(context, currentMovie),
                        ),
                        if (state.isLoadingDetails &&
                            screenshots.isEmpty &&
                            castList.isEmpty) ...[
                          SizedBox(height: 24.h),
                          const Center(
                            child: CircularProgressIndicator(
                              color: ColorsManager.accentYellow,
                            ),
                          ),
                        ],
                        MovieDetailsScreenshots(screenshots: screenshots),
                        MovieDetailsSimilar(
                          similarMovies: state.similarMovies,
                          resolvePoster: _resolvePoster,
                          onMovieTap: (sim) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MovieDetails(
                                  movie: sim,
                                  similarMovies: state.similarMovies,
                                ),
                              ),
                            );
                          },
                        ),
                        if (summaryText.isNotEmpty) ...[
                          SizedBox(height: 18.h),
                          Text(
                            StringsManager.summary,
                            style: TextStyle(
                              color: ColorsManager.white,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            summaryText,
                            style: TextStyle(
                              color:
                              ColorsManager.white.withValues(alpha: 0.88),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              height: 1.45,
                            ),
                          ),
                        ],
                        MovieDetailsCast(castList: castList),
                        MovieDetailsGenres(genresList: genresList),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}