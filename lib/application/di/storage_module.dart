import 'package:financehouse/data/local/cache_store.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class StorageModule {
  @preResolve
  @singleton
  Future<SharedPreferences> get sharedPreferences => SharedPreferences.getInstance();

  @preResolve
  @singleton
  @Named(CacheStore.boxName)
  Future<Box<String>> get cacheBox async {
    await Hive.initFlutter();
    return Hive.openBox<String>(CacheStore.boxName);
  }
}
