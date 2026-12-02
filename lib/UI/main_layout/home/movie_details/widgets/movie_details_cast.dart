import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/data/model/movie_model.dart';

import '../../../../../core/resources/strings_manager.dart';

class MovieDetailsCast extends StatelessWidget {
  final List<CastModel> castList;

  const MovieDetailsCast({
    super.key,
    required this.castList,
  });

  @override
  Widget build(BuildContext context) {
    if (castList.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20.h),
        Text(
          StringsManager.cast,
          style: TextStyle(
            color: ColorsManager.white,
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 12.h),
        ...castList.map(
              (actor) => Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Container(
              height: 92.h,
              padding: EdgeInsets.symmetric(horizontal: 11.w),
              decoration: BoxDecoration(
                color: ColorsManager.darkGrey,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: SizedBox(
                      width: 70.r,
                      height: 70.r,
                      child: actor.urlSmallImage.isNotEmpty
                          ? CachedNetworkImage(
                        imageUrl: actor.urlSmallImage,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          color: ColorsManager.primaryDark,
                          child: Icon(
                            Icons.person_rounded,
                            color: ColorsManager.grey,
                            size: 30.sp,
                          ),
                        ),
                      )
                          : Container(
                        color: ColorsManager.primaryDark,
                        child: Icon(
                          Icons.person_rounded,
                          color: ColorsManager.grey,
                          size: 30.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Name : ${actor.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ColorsManager.white,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (actor.characterName.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            'Character : ${actor.characterName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorsManager.white.withValues(alpha: 0.78),
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}