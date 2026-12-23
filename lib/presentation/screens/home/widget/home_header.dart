import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/presentation/widgets/fh_logo.dart';
import 'package:financehouse/presentation/widgets/shimmer_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Gradient hero with the greeting; [card] overlaps its bottom edge.
class HomeHeader extends StatelessWidget {
  final UserResponse? user;
  final DateTime now;
  final Widget card;

  const HomeHeader({super.key, required this.user, required this.now, required this.card});

  static const double _rowHeight = 62;
  static const double _overlap = 58;

  String _greetingKey() {
    final hour = UaeCalendar.toUae(now).hour;
    if (hour < 12) return 'good_morning';
    if (hour < 17) return 'good_afternoon';
    return 'good_evening';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final name = user?.fullName;
    return Stack(
      children: [
        Container(
          height: top + _rowHeight + _overlap + 12,
          decoration: const BoxDecoration(gradient: AppTheme.gradient),
        ),
        Padding(
          padding: EdgeInsets.only(top: top),
          child: Column(
            children: [
              SizedBox(
                height: _rowHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white24,
                        child: Text(
                          name == null || name.isEmpty ? '' : name.characters.first,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ),
                      10.horizontalSpace,
                      Expanded(
                        child: name == null
                            ? ShimmerLoading(
                                onDark: true,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const ShimmerEffect(width: 80, height: 10),
                                    6.verticalSpace,
                                    const ShimmerEffect(width: 120, height: 14),
                                  ],
                                ),
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr(_greetingKey()),
                                    style: TextStyle(color: Colors.white.withAlpha(204), fontSize: 11.sp),
                                  ),
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                      ),
                      const FhLogo(height: 36),
                    ],
                  ),
                ),
              ),
              12.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: card,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
