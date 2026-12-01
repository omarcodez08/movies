import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movies/UI/main_layout/home/movie_details/movie_details.dart';
import 'package:movies/UI/main_layout/search/cubit/search_cubit.dart';
import 'package:movies/UI/main_layout/search/cubit/search_state.dart';
import 'package:movies/core/resources/assets_manager.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/data/model/movie_model.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
    return BlocProvider(
      create: (_) => SearchCubit(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: ColorsManager.primaryDark,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {});
                        context.read<SearchCubit>().onQueryChanged(value);
                      },
                      onSubmitted: (value) {
                        context.read<SearchCubit>().searchMovies(value);
                      },
                      style: TextStyle(
                        color: ColorsManager.white,
                        fontSize: 16.sp,
                      ),
                      cursorColor: ColorsManager.accentYellow,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: ColorsManager.darkGrey,
                        hintText: 'search'.tr(),
                        hintStyle: TextStyle(
                          color: ColorsManager.white.withValues(alpha: 0.7),
                          fontSize: 16.sp,
                        ),
                       prefixIcon: Padding(
                      padding: EdgeInsets.all(14.w),
                      child: SvgPicture.asset(
                        AssetsManager.searchIcon,
                        width: 24.w,
                        height: 24.h,
                      ),
                    ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            context.read<SearchCubit>().clearSearch();
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            color: ColorsManager.white,
                            size: 22.sp,
                          ),
                        )
                            : null,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 15.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide(
                            color: ColorsManager.accentYellow,
                            width: 1.2.w,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Search Results
                  Expanded(
                    child: BlocBuilder<SearchCubit, SearchState>(
                      builder: (context, state) {
                        if (state.status == SearchStatus.initial ||
                            state.status == SearchStatus.empty) {
                          return Center(
                            child: Image.asset(
                              AssetsManager.emptyMovies,
                              width: 130.w,
                              height: 130.w,
                              fit: BoxFit.contain,
                            ),
                          );
                        }

                        if (state.status == SearchStatus.loading) {
                          return  Center(
                            child: CircularProgressIndicator(
                              color: ColorsManager.accentYellow,
                            ),
                          );
                        }

                        if (state.status == SearchStatus.error) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.errorMessage ??
                                        'Failed to load movies',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: ColorsManager.white,
                                      fontSize: 15.sp,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  ElevatedButton(
                                    onPressed: () => context
                                        .read<SearchCubit>()
                                        .searchMovies(state.query),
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

                        return GridView.builder(
                          padding: EdgeInsets.only(
                            left: 16.w,
                            right: 16.w,
                            top: 6.h,
                            bottom: 100.h,
                          ),
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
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
                                          color: ColorsManager.primaryDark
                                              .withValues(alpha: 0.78),
                                          borderRadius:
                                          BorderRadius.circular(8.r),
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
                      },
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

class _FallbackPoster extends StatelessWidget {
  final String title;

  const _FallbackPoster({required this.title});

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