import 'package:financehouse/application/style/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const String kEnglishFont = 'Raleway';
const String kArabicFont = 'NotoNaskhArabic';

ThemeData getTheme(Locale locale) {
  const c = AppTheme.light;
  final isArabic = locale.languageCode == 'ar';

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: isArabic ? kArabicFont : kEnglishFont,
    // Arabic font has no Latin glyphs: fall back to Raleway for digits / AED.
    fontFamilyFallback: isArabic ? const [kEnglishFont] : null,
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme.fromSeed(seedColor: c.primary, primary: c.primary, error: c.error, surface: c.card),
    extensions: const [c],
    splashFactory: InkSparkle.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionColor: c.primary.withAlpha(60),
      selectionHandleColor: c.primary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      foregroundColor: c.ink,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26.r))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : null),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
  );
}
