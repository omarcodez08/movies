import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/core/resources/strings_manager.dart';
import 'package:movies/data/model/movie_model.dart';

class MovieDetailsSimilar extends StatelessWidget {
  final List<MovieModel> similarMovies;
  final String Function(MovieModel) resolvePoster;
  final void Function(MovieModel) onMovieTap;

  const MovieDetailsSimilar({
    super.key,
    required this.similarMovies,
    required this.resolvePoster,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (similarMovies.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final itemWidth = (screenWidth - 32.w - 14.w) / 2;
    final similarItemHeight = 279.h;
    final similarAspectRatio =
    similarItemHeight > 0 ? (itemWidth / similarItemHeight) : 0.68;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10.h),
        Text(
          StringsManager.similar,
          style: TextStyle(
            color: ColorsManager.white,
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 15.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: similarMovies.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14.w,
            mainAxisSpacing: 14.h,
            childAspectRatio: similarAspectRatio,
          ),
          itemBuilder: (context, index) {
            final sim = similarMovies[index];
            final poster = resolvePoster(sim);
            return GestureDetector(
              onTap: () => onMovieTap(sim),
              child: SizedBox(
                height: similarItemHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (poster.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: poster,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            color: ColorsManager.darkGrey,
                          ),
                        )
                      else
                        Container(color: ColorsManager.darkGrey),
                      Positioned(
                        top: 10.h,
                        left: 10.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color:
                            ColorsManager.primaryDark.withValues(alpha: 0.80),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                sim.rating.toStringAsFixed(1),
                                style: TextStyle(
                                  color: ColorsManager.white,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Icon(
                                Icons.star_rounded,
                                color: ColorsManager.accentYellow,
                                size: 14.sp,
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
          },
        ),
      ],
    );
  }
}