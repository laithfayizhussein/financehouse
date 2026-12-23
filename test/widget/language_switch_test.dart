import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/usecase/top_up/get_monthly_usage_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/get_top_up_options_usecase.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/managers/app_settings_manager.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:financehouse/presentation/screens/beneficiaries/beneficiaries_screen.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/history/bloc/history_bloc.dart';
import 'package:financehouse/presentation/screens/history/history_screen.dart';
import 'package:financehouse/presentation/screens/home/cubit/recent_top_ups_cubit.dart';
import 'package:financehouse/presentation/screens/home/home_screen.dart';
import 'package:financehouse/presentation/screens/main/main_tab_cubit.dart';
import 'package:financehouse/presentation/screens/profile/profile_screen.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';
import '../helpers/pump.dart';

class _MockOptions extends Mock implements GetTopUpOptionsUsecase {}

class _MockUsage extends Mock implements GetMonthlyUsageUsecase {}

class _MockConnectivity extends Mock implements ConnectivityService {}

class _MockCache extends Mock implements CacheStore {}

class _MockSettings extends Mock implements AppSettingsManager {}

/// Every text on screen that has Arabic letters, except the language button.
Set<String> _arabicTexts(WidgetTester tester) => {
  for (final widget in tester.widgetList<RichText>(find.byType(RichText)))
    if (RegExp('[\u0600-\u06FF]').hasMatch(widget.text.toPlainText())) widget.text.toPlainText(),
}..remove('العربية');

void main() {
  tearDown(getIt.reset);

  // The tabs are const and stay alive, as in MainScreen, so only widgets that
  // listen to the language rebuild.
  for (final (name, screen) in const [
    ('Home', HomeScreen()),
    ('Beneficiaries', BeneficiariesScreen()),
    ('History', HistoryScreen()),
    ('Profile', ProfileScreen()),
  ]) {
    testWidgets('$name is fully English after switching from Arabic', (tester) async {
      await initializeDateFormatting();
      final watch = MockWatchTopUps();
      when(() => watch()).thenAnswer((_) => const Stream<TopUpTransactionResponse>.empty());
      final getUser = MockGetUser();
      when(() => getUser()).thenAnswer((_) async => Success(data: user()));
      final getOptions = _MockOptions();
      when(() => getOptions()).thenAnswer((_) async => const Error(failure: NetworkFailure()));
      final getUsage = _MockUsage();
      when(() => getUsage()).thenAnswer((_) async => Success(data: usage(total: 420, by: {'ben_001': 420})));
      final getBeneficiaries = MockGetBeneficiaries();
      when(() => getBeneficiaries()).thenAnswer(
        (_) async => Success(
          data: BeneficiariesResponse(items: [beneficiary('ben_001', name: 'Mom', used: 420)], maxActive: 5),
        ),
      );
      final getHistory = MockGetHistory();
      when(
        () => getHistory(
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
          month: any(named: 'month'),
        ),
      ).thenAnswer((_) async => Success(data: historyPage(1, total: 3)));
      final connectivity = _MockConnectivity();
      when(() => connectivity.isOnline).thenReturn(true);
      when(() => connectivity.isSimulatingOffline).thenReturn(false);
      when(() => connectivity.onStatusChanged).thenAnswer((_) => const Stream.empty());
      final settings = _MockSettings();
      when(() => settings.scenario).thenReturn(MockScenario.defaultScenario);
      getIt
        ..registerSingleton(AppSession())
        ..registerSingleton<AppClock>(FakeClock())
        ..registerSingleton<AppSettingsManager>(settings);

      final userCubit = UserCubit(getUser: getUser, watchTopUps: watch);
      final options = TopUpOptionsCubit(getOptions: getOptions, getUsage: getUsage, watchTopUps: watch);
      final beneficiaries = BeneficiariesBloc(
        getBeneficiaries: getBeneficiaries,
        updateNickname: MockUpdateNickname(),
        removeBeneficiary: MockRemoveBeneficiary(),
        watchTopUps: watch,
      )..add(const LoadBeneficiariesEvent());
      final recent = RecentTopUpsCubit(getHistory: getHistory, watchTopUps: watch);
      final history = HistoryBloc(getHistory: getHistory, watchTopUps: watch, clock: FakeClock())
        ..add(const HistoryStarted());
      final online = ConnectivityCubit(service: connectivity, cache: _MockCache());
      final tabs = MainTabCubit();
      // Not awaited: the fake clock has stopped by then, so waiting would hang.
      addTearDown(() {
        for (final bloc in <BlocBase<dynamic>>[userCubit, options, beneficiaries, recent, history, online, tabs]) {
          unawaited(bloc.close());
        }
      });
      await Future.wait([userCubit.load(), options.load(), recent.load()]);
      await tester.pump();

      await pumpLocalized(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userCubit),
            BlocProvider.value(value: options),
            BlocProvider.value(value: beneficiaries),
            BlocProvider.value(value: recent),
            BlocProvider.value(value: history),
            BlocProvider.value(value: online),
            BlocProvider.value(value: tabs),
          ],
          child: Scaffold(body: screen),
        ),
        locale: const Locale('ar'),
      );
      expect(_arabicTexts(tester), isNotEmpty);

      await tester.runAsync(() async {
        await tester.element(find.byType(Scaffold)).setLocale(const Locale('en'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      expect(_arabicTexts(tester), isEmpty);
    });
  }
}
