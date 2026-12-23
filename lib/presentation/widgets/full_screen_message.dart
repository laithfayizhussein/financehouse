import 'package:financehouse/application/style/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Centered big icon + title + text, for success, failure and limit screens.
class FullScreenMessage extends StatelessWidget {
  final Widget icon;
  final Color iconBackground;
  final Color? ringColor;
  final String title;
  final String message;
  final Widget? below;

  const FullScreenMessage({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.message,
    this.ringColor,
    this.below,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96.r,
            height: 96.r,
            margin: EdgeInsets.only(bottom: 20.h),
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
              boxShadow: ringColor == null ? null : [BoxShadow(color: ringColor!, spreadRadius: 12)],
            ),
            child: Center(child: icon),
          ),
          Text(title, textAlign: TextAlign.center, style: context.headline),
          8.verticalSpace,
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, height: 1.55, color: const Color(0xFF5D6873)),
          ),
          ?below,
        ],
      ),
    );
  }
}
