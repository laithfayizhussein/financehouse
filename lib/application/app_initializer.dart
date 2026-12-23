import 'package:financehouse/application/constant/app_strings.dart';
import 'package:financehouse/application/constant/keys.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/data/mock/mock_server.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Data every part of the app can read with `getIt<AppSession>()`.
///
/// It doesn't notify anyone when a value changes. A widget that shows [user]
/// must also listen to `UserCubit`, which rebuilds it after each change.
@lazySingleton
class AppSession {
  String language = 'en';

  /// Null until the first load. Only `UserCubit` changes it.
  UserResponse? user;
}

@lazySingleton
class AppInitializer {
  final SharedPreferences _prefs;
  final AppSession _session;
  final MockServer _mockServer;
  final ConnectivityService _connectivity;

  AppInitializer(this._prefs, this._session, this._mockServer, this._connectivity);

  Future<void> init() async {
    _initLanguage();
    _mockServer.reset(_initialScenario());
    await _connectivity.start();
  }

  void _initLanguage() {
    final saved = _prefs.getString(Keys.language);
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    _session.language = saved ?? (device == 'ar' ? 'ar' : 'en');
  }

  /// A `--dart-define` wins; otherwise the last one picked in Demo settings.
  MockScenario _initialScenario() {
    const defined = AppStrings.mockScenario;
    if (defined != 'default') return MockScenario.fromId(defined);
    return MockScenario.fromId(_prefs.getString(Keys.mockScenario));
  }
}
