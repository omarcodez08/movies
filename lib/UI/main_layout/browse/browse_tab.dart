import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/UI/main_layout/browse/cubit/browse_cubit.dart';
import 'package:movies/UI/main_layout/browse/cubit/browse_state.dart';
import 'package:movies/UI/main_layout/home/movie_details/movie_details.dart';
import 'package:movies/core/resources/assets_manager.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/data/model/movie_model.dart';

class BrowseTab extends StatelessWidget {
  final String? initialGenre;

  const BrowseTab({super.key, this.initialGenre});

  String _resolvePosterUrl(MovieModel movie) {
    if (movie.mediumCoverImage.isNotEmpty) return movie.mediumCoverImage;
    if (movie.largeCoverImage.isNotEmpty) return movie.largeCoverImage;
    if (movie.smallCoverImage.isNotEmpty) return movie.smallCoverImage;
    return movie.backgroundImage;
  }

  void _openMovieDetails(BuildContext context, MovieModel movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovieDetails(movie: movie),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startGenre = initialGenre ?? 'Action';

    return BlocProvider(
      create: (_) => BrowseCubit()..selectGenre(startGenre),
      child: Scaffold(
        backgroundColor: ColorsManager.primaryDark,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<BrowseCubit, BrowseState>(
            builder: (context, state) {
              return Column(
                children: [
                  SizedBox(height: 14.h),
                  SizedBox(
                    height: 48.h,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.genres.length,
                      separatorBuilder: (_, __) => SizedBox(width: 10.w),
                      itemBuilder: (context, index) {
                        final genre = state.genres[index];
                        final isSelected = genre == state.selectedGenre;

                        return GestureDetector(
                          onTap: () =>
                              context.read<BrowseCubit>().selectGenre(genre),
                          child: AnimatedContainer(
                            duration:  Duration(milliseconds: 200),
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? ColorsManager.accentYellow
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: ColorsManager.accentYellow,
                                width: 2.w,
                              ),
                            ),
                            child: Text(
                              genre,
                              style: TextStyle(
                                color: isSelected
                                    ? ColorsManager.primaryDark
                                    : ColorsManager.accentYellow,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: _buildBody(context, state),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
  Widget _buildBody(BuildContext context, BrowseState state) {
    if (state.status == BrowseStatus.loading ||
        state.status == BrowseStatus.initial) {
      return  Center(
        child: CircularProgressIndicator(
          color: ColorsManager.accentYellow,
        ),
      );
    }
    if (state.status == BrowseStatus.error) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.errorMessage ?? 'Failed to load movies',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ColorsManager.white,
                  fontSize: 15.sp,
                ),
              ),
              SizedBox(height: 12.h),
              ElevatedButton(
                onPressed: () => context
                    .read<BrowseCubit>()
                    .selectGenre(state.selectedGenre, forceRefresh: true),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(140.w, 44.h),
                ),
                child:  Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.status == BrowseStatus.empty) {
      return Center(
        child: Image.asset(
          AssetsManager.emptyMovies,
          width: 130.w,
          height: 130.w,
          fit: BoxFit.contain,
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        bottom: 100.h,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.67,
      ),
      itemCount: state.movies.length,
      itemBuilder: (context, index) {
        final MovieModel movie = state.movies[index];
        final String posterUrl = _resolvePosterUrl(movie);

        return GestureDetector(
          onTap: () => _openMovieDetails(context, movie),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (posterUrl.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: posterUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: ColorsManager.darkGrey,
                      child:  Center(
                        child: CircularProgressIndicator(
                          color: ColorsManager.accentYellow,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                    errorWidget: (_, __, ___) =>
                        _FallbackPoster(title: movie.title),
                  )
                else
                  _FallbackPoster(title: movie.title),
                Positioned(
                  top: 10.h,
                  left: 10.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.primaryDark.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          movie.rating.toStringAsFixed(1),
                          style: TextStyle(
                            color: ColorsManager.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.star_rounded,
                          color: ColorsManager.accentYellow,
                          size: 15.sp,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FallbackPoster extends StatelessWidget {
  final String title;

   _FallbackPoster({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorsManager.darkGrey,
      padding: EdgeInsets.all(10.w),
      alignment: Alignment.center,
      child: Text(
        title,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: ColorsManager.white,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}