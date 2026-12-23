import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps [child] with the app's theme, ScreenUtil and real translations.
Future<void> pumpLocalized(WidgetTester tester, Widget child, {Locale locale = const Locale('en')}) async {
  // A phone-sized screen (390 × 844 logical pixels).
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        fallbackLocale: const Locale('en'),
        startLocale: locale,
        path: 'assets/language',
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: const Size(360, 760),
            builder: (context, _) => MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              theme: getTheme(context.locale),
              home: child,
            ),
          ),
        ),
      ),
    );
    // Let the translation files load.
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();
}
