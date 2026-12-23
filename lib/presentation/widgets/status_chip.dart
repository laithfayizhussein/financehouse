import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ChipTone { warn, ok, blue, red }

class StatusChip extends StatelessWidget {
  final String label;
  final ChipTone tone;
  final IconData? icon;

  const StatusChip({super.key, required this.label, required this.tone, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (tone) {
      ChipTone.warn => (c.warningBackground, const Color(0xFFA86A00)),
      ChipTone.ok => (c.successBackground, c.success),
      ChipTone.blue => (c.infoBackground, c.primary),
      ChipTone.red => (c.errorBackground, c.error),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12.sp, color: foreground), 5.horizontalSpace],
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: foreground),
          ),
        ],
      ),
    );
  }
}
