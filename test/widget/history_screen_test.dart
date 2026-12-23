import 'dart:async';

import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/presentation/screens/history/bloc/history_bloc.dart';
import 'package:financehouse/presentation/screens/history/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';
import '../helpers/pump.dart';

void main() {
  late MockGetHistory get;

  Future<HistoryBloc> pumpHistory(WidgetTester tester) async {
    get = MockGetHistory();
    final watch = MockWatchTopUps();
    when(() => watch()).thenAnswer((_) => const Stream<TopUpTransactionResponse>.empty());
    when(() => get(page: any(named: 'page'), month: any(named: 'month'))).thenAnswer(
      (i) async => Success(data: historyPage(i.namedArguments[#page] as int)),
    );
    final bloc = HistoryBloc(getHistory: get, watchTopUps: watch, clock: FakeClock())..add(const HistoryStarted());
    // Not awaited: the fake clock has stopped by now, so waiting would hang.
    addTearDown(() => unawaited(bloc.close()));
    await tester.pump();
    await pumpLocalized(
      tester,
      BlocProvider.value(value: bloc, child: const Scaffold(body: HistoryScreen())),
    );
    return bloc;
  }

  testWidgets('loads the next page only when scrolled near the end', (tester) async {
    final bloc = await pumpHistory(tester);
    expect(bloc.items.length, 20);
    verifyNever(() => get(page: 2, month: any(named: 'month')));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(bloc.items.length, greaterThan(20));
    verify(() => get(page: 2, month: any(named: 'month'))).called(1);
  });

  testWidgets('changing the month goes back to the top', (tester) async {
    final bloc = await pumpHistory(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(bloc.scrollController.offset, greaterThan(0));

    bloc.add(const HistoryMonthChanged('2026-11'));
    await tester.pumpAndSettle();

    expect(bloc.month, '2026-11');
    expect(bloc.scrollController.offset, 0);
  });
}
