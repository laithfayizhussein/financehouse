import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/application.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/observer/bloc_observer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  await configureDependencies();
  await getIt<AppInitializer>().init();

  if (kDebugMode) Bloc.observer = AppBlocObserver();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      fallbackLocale: const Locale('en'),
      startLocale: Locale(getIt<AppSession>().language),
      path: 'assets/language',
      child: const Application(),
    ),
  );
}
