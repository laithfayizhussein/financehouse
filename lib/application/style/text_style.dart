import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Type scale from the design file.
extension CustomTextStyle on BuildContext {
  /// 11 sp uppercase label ("AVAILABLE BALANCE").
  TextStyle get label =>
      TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, letterSpacing: 0.3, color: colors.muted);

  TextStyle get small => TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500, color: colors.muted);

  TextStyle get smallBold => TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: colors.ink);

  TextStyle get normal => TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, color: colors.ink);

  TextStyle get medium => TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: colors.ink);

  TextStyle get large => TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: colors.ink);

  TextStyle get title => TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w700, color: colors.ink);

  TextStyle get headline => TextStyle(fontSize: 21.sp, fontWeight: FontWeight.w800, color: colors.navy);

  /// Big balance / amount number.
  TextStyle get amount => TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w800, color: colors.navy);
}
