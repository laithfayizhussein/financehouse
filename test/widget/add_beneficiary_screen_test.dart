import 'dart:async';

import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:financehouse/presentation/screens/add_beneficiary/add_beneficiary_screen.dart';
import 'package:financehouse/presentation/screens/add_beneficiary/cubit/add_beneficiary_cubit.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';
import '../helpers/pump.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

class MockCacheStore extends Mock implements CacheStore {}

void main() {
  late MockConnectivityService connectivity;
  late MockCacheStore cache;

  setUp(() {
    connectivity = MockConnectivityService();
    cache = MockCacheStore();
    when(() => connectivity.isOnline).thenReturn(true);
    when(() => connectivity.isSimulatingOffline).thenReturn(false);
    when(() => connectivity.onStatusChanged).thenAnswer((_) => const Stream.empty());
    when(() => cache.lastSyncedAt).thenReturn(null);
  });

  Future<void> pump(WidgetTester tester) async {
    final watch = MockWatchTopUps();
    when(() => watch()).thenAnswer((_) => const Stream.empty());
    await pumpLocalized(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ConnectivityCubit(service: connectivity, cache: cache)),
          BlocProvider(
            create: (_) => BeneficiariesBloc(
              getBeneficiaries: MockGetBeneficiaries(),
              updateNickname: MockUpdateNickname(),
              removeBeneficiary: MockRemoveBeneficiary(),
              watchTopUps: watch,
            ),
          ),
          BlocProvider(
            create: (_) => AddBeneficiaryCubit(
              active: [beneficiary('ben_002', name: 'Sara', phone: '+971559876543')],
              maxActive: 5,
              addBeneficiary: MockAddBeneficiary(),
            ),
          ),
        ],
        child: const AddBeneficiaryScreen(),
      ),
    );
  }

  AppButton saveButton(WidgetTester tester) => tester.widget<AppButton>(find.byType(AppButton));

  testWidgets('nickname counter updates live and Save is disabled until valid', (tester) async {
    await pump(tester);
    expect(find.text('0 / 20'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'Grandma');
    await tester.pump();
    expect(find.text('7 / 20'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField).last, '50 765 4321');
    await tester.pump(const Duration(milliseconds: 350));
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('shows validation errors (design 2.3)', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField).first, "My brother's work phone");
    await tester.enterText(find.byType(TextField).last, '42 123');
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('23 / 20'), findsOneWidget);
    expect(find.text('Maximum 20 characters'), findsOneWidget);
    expect(find.text('Enter a valid UAE mobile number (5X XXX XXXX)'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('duplicate number names the saved beneficiary', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField).first, 'Sara 2');
    await tester.enterText(find.byType(TextField).last, '55 987 6543');
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.textContaining('already saved as “Sara”'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('offline disables Save and shows the offline bar', (tester) async {
    final status = StreamController<bool>.broadcast();
    when(() => connectivity.onStatusChanged).thenAnswer((_) => status.stream);
    when(() => cache.lastSyncedAt).thenReturn(DateTime.utc(2026, 12, 21, 5, 12));
    await pump(tester);

    await tester.enterText(find.byType(TextField).first, 'Grandma');
    await tester.enterText(find.byType(TextField).last, '507654321');
    when(() => connectivity.isOnline).thenReturn(false);
    status.add(false);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.text("You're offline · showing data from 9:12 AM"), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
    await status.close();
  });
}
