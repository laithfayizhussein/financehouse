// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:financehouse/application/app_initializer.dart' as _i933;
import 'package:financehouse/application/di/network_module.dart' as _i905;
import 'package:financehouse/application/di/storage_module.dart' as _i7;
import 'package:financehouse/data/api_services/top_up_api.dart' as _i469;
import 'package:financehouse/data/local/cache_store.dart' as _i535;
import 'package:financehouse/data/mock/mock_server.dart' as _i129;
import 'package:financehouse/data/repository_impl/beneficiary_repo_impl.dart'
    as _i990;
import 'package:financehouse/data/repository_impl/top_up_repo_impl.dart'
    as _i649;
import 'package:financehouse/data/repository_impl/user_repo_impl.dart' as _i711;
import 'package:financehouse/domain/repository/beneficiary_repo.dart' as _i786;
import 'package:financehouse/domain/repository/top_up_repo.dart' as _i141;
import 'package:financehouse/domain/repository/user_repo.dart' as _i356;
import 'package:financehouse/domain/usecase/beneficiary/add_beneficiary_usecase.dart'
    as _i244;
import 'package:financehouse/domain/usecase/beneficiary/get_beneficiaries_usecase.dart'
    as _i772;
import 'package:financehouse/domain/usecase/beneficiary/remove_beneficiary_usecase.dart'
    as _i1054;
import 'package:financehouse/domain/usecase/beneficiary/update_beneficiary_nickname_usecase.dart'
    as _i181;
import 'package:financehouse/domain/usecase/top_up/get_monthly_usage_usecase.dart'
    as _i604;
import 'package:financehouse/domain/usecase/top_up/get_top_up_history_usecase.dart'
    as _i470;
import 'package:financehouse/domain/usecase/top_up/get_top_up_options_usecase.dart'
    as _i1034;
import 'package:financehouse/domain/usecase/top_up/submit_top_up_usecase.dart'
    as _i379;
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart'
    as _i202;
import 'package:financehouse/domain/usecase/user/get_user_usecase.dart'
    as _i830;
import 'package:financehouse/domain/utils/uae_calendar.dart' as _i395;
import 'package:financehouse/managers/app_settings_manager.dart' as _i1022;
import 'package:financehouse/managers/connectivity_service.dart' as _i402;
import 'package:get_it/get_it.dart' as _i174;
import 'package:hive_ce/hive.dart' as _i738;
import 'package:hive_ce_flutter/hive_flutter.dart' as _i919;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final storageModule = _$StorageModule();
    final networkModule = _$NetworkModule();
    await gh.singletonAsync<_i460.SharedPreferences>(
      () => storageModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i933.AppSession>(() => _i933.AppSession());
    gh.lazySingleton<_i895.Connectivity>(() => networkModule.connectivity);
    gh.lazySingleton<_i395.AppClock>(() => _i395.AppClock());
    await gh.singletonAsync<_i919.Box<String>>(
      () => storageModule.cacheBox,
      instanceName: 'topup_cache',
      preResolve: true,
    );
    gh.lazySingleton<_i402.ConnectivityService>(
      () => _i402.ConnectivityService(gh<_i895.Connectivity>()),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i129.MockServer>(
      () => _i129.MockServer(gh<_i395.AppClock>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.getDio(
        gh<_i129.MockServer>(),
        gh<_i402.ConnectivityService>(),
      ),
    );
    gh.lazySingleton<_i535.CacheStore>(
      () => _i535.CacheStore(
        gh<_i738.Box<String>>(instanceName: 'topup_cache'),
        gh<_i395.AppClock>(),
      ),
    );
    gh.lazySingleton<_i469.TopUpApi>(
      () => networkModule.getTopUpApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i933.AppInitializer>(
      () => _i933.AppInitializer(
        gh<_i460.SharedPreferences>(),
        gh<_i933.AppSession>(),
        gh<_i129.MockServer>(),
        gh<_i402.ConnectivityService>(),
      ),
    );
    gh.lazySingleton<_i1022.AppSettingsManager>(
      () => _i1022.AppSettingsManager(
        gh<_i460.SharedPreferences>(),
        gh<_i933.AppSession>(),
        gh<_i129.MockServer>(),
        gh<_i535.CacheStore>(),
      ),
    );
    gh.lazySingleton<_i356.UserRepository>(
      () => _i711.UserRepoImpl(gh<_i469.TopUpApi>(), gh<_i535.CacheStore>()),
    );
    gh.lazySingleton<_i786.BeneficiaryRepository>(
      () => _i990.BeneficiaryRepoImpl(
        gh<_i469.TopUpApi>(),
        gh<_i535.CacheStore>(),
      ),
    );
    gh.lazySingleton<_i141.TopUpRepository>(
      () => _i649.TopUpRepoImpl(gh<_i469.TopUpApi>(), gh<_i535.CacheStore>()),
    );
    gh.factory<_i470.GetTopUpHistoryUsecase>(
      () => _i470.GetTopUpHistoryUsecase(gh<_i141.TopUpRepository>()),
    );
    gh.factory<_i1034.GetTopUpOptionsUsecase>(
      () => _i1034.GetTopUpOptionsUsecase(gh<_i141.TopUpRepository>()),
    );
    gh.factory<_i379.SubmitTopUpUsecase>(
      () => _i379.SubmitTopUpUsecase(gh<_i141.TopUpRepository>()),
    );
    gh.factory<_i202.WatchCompletedTopUpsUsecase>(
      () => _i202.WatchCompletedTopUpsUsecase(gh<_i141.TopUpRepository>()),
    );
    gh.factory<_i604.GetMonthlyUsageUsecase>(
      () => _i604.GetMonthlyUsageUsecase(
        gh<_i141.TopUpRepository>(),
        gh<_i395.AppClock>(),
      ),
    );
    gh.factory<_i244.AddBeneficiaryUsecase>(
      () => _i244.AddBeneficiaryUsecase(gh<_i786.BeneficiaryRepository>()),
    );
    gh.factory<_i772.GetBeneficiariesUsecase>(
      () => _i772.GetBeneficiariesUsecase(gh<_i786.BeneficiaryRepository>()),
    );
    gh.factory<_i1054.RemoveBeneficiaryUsecase>(
      () => _i1054.RemoveBeneficiaryUsecase(gh<_i786.BeneficiaryRepository>()),
    );
    gh.factory<_i181.UpdateBeneficiaryNicknameUsecase>(
      () => _i181.UpdateBeneficiaryNicknameUsecase(
        gh<_i786.BeneficiaryRepository>(),
      ),
    );
    gh.factory<_i830.GetUserUsecase>(
      () => _i830.GetUserUsecase(gh<_i356.UserRepository>()),
    );
    return this;
  }
}

class _$StorageModule extends _i7.StorageModule {}

class _$NetworkModule extends _i905.NetworkModule {}
