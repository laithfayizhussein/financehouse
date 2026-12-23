import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/application/style/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Title row from the design: optional square back button, title, trailing.
class PageAppBar extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final bool showBack;
  final VoidCallback? onBack;

  const PageAppBar({super.key, required this.title, this.trailing, this.showBack = true, this.onBack});

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(18.w, 10.h, 18.w, 14.h),
      child: Row(
        children: [
          if (canPop) ...[
            Semantics(
              button: true,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              child: InkWell(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: context.colors.line),
                  ),
                  child: Icon(Icons.chevron_left_rounded, color: context.colors.ink),
                ),
              ),
            ),
            12.horizontalSpace,
          ],
          Expanded(
            child: Text(title, style: context.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
