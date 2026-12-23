import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/constant/keys.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/data/mock/mock_server.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves the language and drives the demo-only mock scenario switch.
@lazySingleton
class AppSettingsManager {
  final SharedPreferences _prefs;
  final AppSession _session;
  final MockServer _mockServer;
  final CacheStore _cache;

  AppSettingsManager(this._prefs, this._session, this._mockServer, this._cache);

  String get language => _session.language;

  Future<void> saveLanguage(String code) async {
    _session.language = code;
    await _prefs.setString(Keys.language, code);
  }

  MockScenario get scenario => _mockServer.scenario;

  /// Reseeds the mock server and drops cached data from the old scenario.
  Future<void> setScenario(MockScenario scenario) async {
    _mockServer.reset(scenario);
    await _cache.clear();
    await _prefs.setString(Keys.mockScenario, scenario.id);
  }
}
