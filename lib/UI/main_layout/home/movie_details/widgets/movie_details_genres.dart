import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/colors_manager.dart';

import '../../../../../core/resources/strings_manager.dart';

class MovieDetailsGenres extends StatelessWidget {
  final List<String> genresList;

  const MovieDetailsGenres({
    super.key,
    required this.genresList,
  });

  @override
  Widget build(BuildContext context) {
    if (genresList.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 14.h),
        Text(
          StringsManager.genres,
          style: TextStyle(
            color: ColorsManager.white,
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: genresList
              .map(
                (genre) => Container(
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 9.h,
              ),
              decoration: BoxDecoration(
                color: ColorsManager.darkGrey,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                genre,
                style: TextStyle(
                  color: ColorsManager.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          )
              .toList(),
        ),
      ],
    );
  }
}