import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/colors_manager.dart';

class MovieDetailsHeader extends StatelessWidget {
  final String title;
  final String yearText;
  final String heroUrl;
  final bool isBookmarked;
  final VoidCallback onBackTap;
  final VoidCallback onBookmarkTap;
  final VoidCallback? onPlayTap;

  const MovieDetailsHeader({
    super.key,
    required this.title,
    required this.yearText,
    required this.heroUrl,
    required this.isBookmarked,
    required this.onBackTap,
    required this.onBookmarkTap,
    this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 645.h,
      child: Stack(
        children: [
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (heroUrl.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: heroUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: ColorsManager.darkGrey,
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: ColorsManager.darkGrey,
                    ),
                  )
                else
                  Container(color: ColorsManager.darkGrey),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        ColorsManager.primaryDark.withValues(alpha: 0.45),
                        ColorsManager.primaryDark.withValues(alpha: 0.18),
                        ColorsManager.primaryDark.withValues(alpha: 0.88),
                        ColorsManager.primaryDark,
                      ],
                      stops: const [0.0, 0.38, 0.82, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onBackTap,
                        child: SizedBox(
                          width: 40.w,
                          height: 40.h,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: ColorsManager.white,
                              size: 24.sp,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onBookmarkTap,
                        child: SizedBox(
                          width: 40.w,
                          height: 40.h,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: isBookmarked
                                  ? ColorsManager.accentYellow
                                  : ColorsManager.white,
                              size: 26.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onPlayTap,
                    child: Container(
                      width: 64.r,
                      height: 64.r,
                      decoration: BoxDecoration(
                        color: ColorsManager.accentYellow,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 16.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: ColorsManager.primaryDark,
                        size: 42.sp,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColorsManager.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  if (yearText.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Text(
                      yearText,
                      style: TextStyle(
                        color: ColorsManager.white.withValues(alpha: 0.72),
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  SizedBox(height: 12.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}