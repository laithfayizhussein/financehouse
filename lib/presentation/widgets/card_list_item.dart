import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One row of a white grouped card, so long lists can stay lazy
/// (`ListView.builder`) and still look like a single card.
class CardListItem extends StatelessWidget {
  final Widget child;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CardListItem({
    super.key,
    required this.child,
    required this.isFirst,
    required this.isLast,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = Radius.circular(16.r);
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? radius : Radius.zero,
      bottom: isLast ? radius : Radius.zero,
    );
    final side = BorderSide(color: c.line);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: borderRadius,
        border: Border(
          top: isFirst ? side : BorderSide.none,
          bottom: isLast ? side : BorderSide.none,
          left: side,
          right: side,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: DecoratedBox(
              decoration: BoxDecoration(border: isLast ? null : Border(bottom: side)),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
