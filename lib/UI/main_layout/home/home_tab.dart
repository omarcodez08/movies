import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/UI/main_layout/home/cubit/home_cubit.dart';
import 'package:movies/UI/main_layout/home/cubit/home_state.dart';
import 'package:movies/core/DI/di.dart';
import 'package:movies/core/resources/assets_manager.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/core/resources/strings_manager.dart';
import 'package:movies/data/model/movie_model.dart';
import 'movie_details/movie_details.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.62);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _resolvePosterUrl(MovieModel movie, {bool preferLarge = true}) {
    if (preferLarge) {
      if (movie.largeCoverImage.isNotEmpty) return movie.largeCoverImage;
      if (movie.mediumCoverImage.isNotEmpty) return movie.mediumCoverImage;
      if (movie.smallCoverImage.isNotEmpty) return movie.smallCoverImage;
      return movie.backgroundImage;
    } else {
      if (movie.mediumCoverImage.isNotEmpty) return movie.mediumCoverImage;
      if (movie.largeCoverImage.isNotEmpty) return movie.largeCoverImage;
      if (movie.smallCoverImage.isNotEmpty) return movie.smallCoverImage;
      return movie.backgroundImage;
    }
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
    return BlocProvider<HomeCubit>(
      create: (_) => getIt<HomeCubit>()..loadHomeData(),
      child: Scaffold(
        backgroundColor: ColorsManager.primaryDark,
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.status == HomeStatus.loading ||
                state.status == HomeStatus.initial) {
              return const Center(
                child: CircularProgressIndicator(
                  color: ColorsManager.accentYellow,
                ),
              );
            }

            if (state.status == HomeStatus.error) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.errorMessage ?? 'Failed to load movies',
                        style: TextStyle(
                          color: ColorsManager.white,
                          fontSize: 14.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12.h),
                      ElevatedButton(
                        onPressed: () => context
                            .read<HomeCubit>()
                            .loadHomeData(forceRefresh: true),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(140.w, 42.h),
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state.status == HomeStatus.empty) {
              return Center(
                child: Text(
                  'No movies available',
                  style: TextStyle(
                    color: ColorsManager.white,
                    fontSize: 15.sp,
                  ),
                ),
              );
            }

            final featuredMovies = state.featuredMovies;
            final actionMovies = state.actionMovies;
            final safeIndex = _selectedIndex < featuredMovies.length
                ? _selectedIndex
                : 0;
            final activeMovie =
            featuredMovies.isNotEmpty ? featuredMovies[safeIndex] : null;
            final activeBgUrl =
            activeMovie != null ? _resolvePosterUrl(activeMovie) : '';

            return Stack(
              children: [
                if (activeBgUrl.isNotEmpty)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 0.64.sh,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: SizedBox.expand(
                        key: ValueKey(activeBgUrl),
                        child: CachedNetworkImage(
                          imageUrl: activeBgUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 0.64.sh,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          ColorsManager.primaryDark.withValues(alpha: 0.80),
                          ColorsManager.primaryDark.withValues(alpha: 0.80),
                          ColorsManager.primaryDark,
                        ],
                        stops: const [0.0, 0.58, 1.0],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      SizedBox(height: 6.h),
                      Image.asset(
                        AssetsManager.Available_now,
                        width: 297.w,
                        height: 93.h,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 21.h),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 104.h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (featuredMovies.isNotEmpty)
                                SizedBox(
                                  height: 351.h,
                                  child: PageView.builder(
                                    controller: _pageController,
                                    itemCount: featuredMovies.length,
                                    onPageChanged: (index) {
                                      setState(() => _selectedIndex = index);
                                    },
                                    itemBuilder: (context, index) {
                                      final movie = featuredMovies[index];
                                      final isCenter = index == safeIndex;
                                      final posterUrl = _resolvePosterUrl(
                                        movie,
                                        preferLarge: true,
                                      );

                                      return Center(
                                        child: AnimatedScale(
                                          scale: isCenter ? 1.0 : 0.84,
                                          duration: const Duration(
                                            milliseconds: 220,
                                          ),
                                          curve: Curves.easeOutCubic,
                                          child: AnimatedOpacity(
                                            opacity: isCenter ? 1.0 : 0.88,
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            child: SizedBox(
                                              width: 234.w,
                                              height: 351.h,
                                              child: _MoviePosterCard(
                                                imageUrl: posterUrl,
                                                rating: movie.rating,
                                                title: movie.title,
                                                isFeatured: isCenter,
                                                onTap: () =>
                                                    _openMovieDetails(
                                                      context,
                                                      movie,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              SizedBox(height: 10.h),
                              GestureDetector(
                                onTap: () {},
                                child: Image.asset(
                                  AssetsManager.watch_now,
                                  width: 330.w,
                                  height: 125.h,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              SizedBox(height: 15.h),
                              if (actionMovies.isNotEmpty)
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Action',
                                            style: TextStyle(
                                              color: ColorsManager.white,
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {},
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  StringsManager.seeMore,
                                                  style: TextStyle(
                                                    color: ColorsManager
                                                        .accentYellow,
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                SizedBox(width: 4.w),
                                                Icon(
                                                  Icons.arrow_forward,
                                                  color:
                                                  ColorsManager.accentYellow,
                                                  size: 15.sp,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    SizedBox(
                                      height: 220.h,
                                      child: ListView.separated(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                        ),
                                        scrollDirection: Axis.horizontal,
                                        itemCount: actionMovies.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: 12.w),
                                        itemBuilder: (context, index) {
                                          final movie = actionMovies[index];
                                          final posterUrl = _resolvePosterUrl(
                                            movie,
                                            preferLarge: false,
                                          );

                                          return AspectRatio(
                                            aspectRatio: 2 / 3,
                                            child: _MoviePosterCard(
                                              imageUrl: posterUrl,
                                              rating: movie.rating,
                                              title: movie.title,
                                              compact: true,
                                              onTap: () => _openMovieDetails(
                                                context,
                                                movie,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MoviePosterCard extends StatelessWidget {
  final String imageUrl;
  final double rating;
  final String title;
  final bool compact;
  final bool isFeatured;
  final VoidCallback? onTap;

  const _MoviePosterCard({
    required this.imageUrl,
    required this.rating,
    required this.title,
    this.compact = false,
    this.isFeatured = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: isFeatured
              ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 18.r,
              offset: Offset(0, 8.h),
            ),
          ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: ColorsManager.darkGrey,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorsManager.accentYellow,
                    ),
                  ),
                  errorWidget: (_, __, ___) => _FallbackPoster(title: title),
                )
              else
                _FallbackPoster(title: title),
              Positioned(
                top: compact ? 8.h : 10.h,
                left: compact ? 8.w : 10.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 7.w : 9.w,
                    vertical: compact ? 3.h : 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: ColorsManager.primaryDark.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        rating.toStringAsFixed(1),
                        style: TextStyle(
                          color: ColorsManager.white,
                          fontSize: compact ? 11.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Icon(
                        Icons.star_rounded,
                        color: ColorsManager.accentYellow,
                        size: compact ? 13.sp : 15.sp,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FallbackPoster extends StatelessWidget {
  final String title;

  const _FallbackPoster({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorsManager.darkGrey,
      padding: EdgeInsets.all(8.w),
      alignment: Alignment.center,
      child: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: ColorsManager.white,
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}