import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/colors_manager.dart';

import '../../../../../core/resources/strings_manager.dart';

class MovieDetailsScreenshots extends StatelessWidget {
  final List<String> screenshots;

  const MovieDetailsScreenshots({
    super.key,
    required this.screenshots,
  });

  @override
  Widget build(BuildContext context) {
    if (screenshots.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 22.h),
        Text(
          StringsManager.screenShots,
          style: TextStyle(
            color: ColorsManager.white,
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 12.h),
        ...screenshots.map(
              (url) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                width: double.infinity,
                height: 190.h,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: ColorsManager.darkGrey,
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: ColorsManager.darkGrey,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}