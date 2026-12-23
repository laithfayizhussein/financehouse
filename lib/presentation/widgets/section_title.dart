import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/application/style/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final String? count;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionTitle({super.key, required this.title, this.count, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 10.h),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (count != null)
                    TextSpan(
                      text: '  $count',
                      style: TextStyle(color: context.colors.muted, fontWeight: FontWeight.w600),
                    ),
                ],
              ),
              style: context.large,
            ),
          ),
          if (actionLabel != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  actionLabel!,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: context.colors.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
