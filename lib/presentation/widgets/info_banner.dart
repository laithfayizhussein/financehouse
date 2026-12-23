import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum BannerTone { info, warn, error }

class InfoBanner extends StatelessWidget {
  final BannerTone tone;
  final String? title;
  final String message;
  final IconData? icon;

  const InfoBanner({super.key, required this.tone, required this.message, this.title, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground, defaultIcon) = switch (tone) {
      BannerTone.info => (c.infoBackground, c.infoText, Icons.info_outline_rounded),
      BannerTone.warn => (c.warningBackground, c.warningText, Icons.shield_outlined),
      BannerTone.error => (c.errorBackground, c.errorText, Icons.warning_amber_rounded),
    };
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14.r)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 18.sp, color: foreground),
          10.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 2.h),
                    child: Text(
                      title!,
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: foreground),
                    ),
                  ),
                Text(
                  message,
                  style: TextStyle(fontSize: 12.sp, height: 1.45, color: foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
