import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/data/model/movie_model.dart';

import '../../../../../core/resources/strings_manager.dart';

class MovieDetailsActionsStats extends StatelessWidget {
  final MovieModel? movie;
  final VoidCallback? onWatchTap;

  const MovieDetailsActionsStats({
    super.key,
    required this.movie,
    this.onWatchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 8.h),
        SizedBox(
          width: double.infinity,
          height: 58.h,
          child: ElevatedButton(
            onPressed: onWatchTap ?? () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsManager.errorRed,
              foregroundColor: ColorsManager.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
            ),
            child: Text(
              StringsManager.watchNow,
              style: TextStyle(
                color: ColorsManager.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        SizedBox(height: 16.h),

        Row(
          children: [
            Expanded(
              child: _StatPill(
                icon: Icons.favorite_rounded,
                iconColor: ColorsManager.accentYellow,
                value: '${movie?.likeCount ?? 0}',
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _StatPill(
                icon: Icons.access_time_filled_rounded,
                iconColor: ColorsManager.accentYellow,
                value: '${movie?.runtime ?? 0}',
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _StatPill(
                icon: Icons.star_rounded,
                iconColor: ColorsManager.accentYellow,
                value: (movie?.rating ?? 0.0).toStringAsFixed(1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;

  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47.h,
      decoration: BoxDecoration(
        color: ColorsManager.darkGrey,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 30.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            value,
            style: TextStyle(
              color: ColorsManager.white,
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}