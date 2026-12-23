import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_history_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/presentation/screens/history/bloc/history_bloc.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';

void main() {
  late MockGetHistory get;
  late MockWatchTopUps watch;

  setUp(() {
    get = MockGetHistory();
    watch = MockWatchTopUps();
    when(() => watch()).thenAnswer((_) => const Stream<TopUpTransactionResponse>.empty());
    when(() => get(page: any(named: 'page'), month: any(named: 'month'))).thenAnswer(
      (i) async => Success(data: historyPage(i.namedArguments[#page] as int)),
    );
  });

  HistoryBloc build() => HistoryBloc(getHistory: get, watchTopUps: watch, clock: FakeClock());

  blocTest<HistoryBloc, HistoryState>(
    'loads the first page of 20 and offers six months',
    build: build,
    act: (b) => b.add(const HistoryStarted()),
    verify: (b) {
      expect(b.status, LoadStatus.success);
      expect(b.items.length, 20);
      expect(b.hasReachedMax, isFalse);
      expect(b.months.length, 6);
      expect(b.sections.whereType<HistoryHeaderRow>().first.kind, DayKind.today);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'paginates until hasReachedMax (45 items = 3 pages)',
    build: build,
    act: (b) async {
      b.add(const HistoryStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const HistoryNextPageRequested());
      await Future<void>.delayed(Duration.zero);
      b.add(const HistoryNextPageRequested());
      await Future<void>.delayed(Duration.zero);
      b.add(const HistoryNextPageRequested());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.items.length, 45);
      expect(b.page, 3);
      expect(b.hasReachedMax, isTrue);
      verify(() => get(page: any(named: 'page'), month: any(named: 'month'))).called(3);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'month filter reloads from page 1 with the month',
    build: build,
    act: (b) => b.add(const HistoryMonthChanged('2026-11')),
    verify: (b) {
      expect(b.month, '2026-11');
      verify(() => get(page: 1, month: '2026-11')).called(1);
    },
  );

  blocTest<HistoryBloc, HistoryState>(
    'a failed next page keeps the items and reports it',
    build: build,
    setUp: () => when(() => get(page: 2, month: any(named: 'month'))).thenAnswer((_) async => const Error(failure: NetworkFailure())),
    act: (b) async {
      b.add(const HistoryStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const HistoryNextPageRequested());
    },
    verify: (b) {
      expect(b.items.length, 20);
      expect(b.loadMoreFailure, const NetworkFailure());
      expect(b.isLoadingMore, isFalse);
    },
  );

  group('late answers', () {
    late Completer<RequestState<TopUpHistoryResponse>> slow;
    setUp(() => slow = Completer());

    test('an old month does not replace the selected one', () async {
      when(() => get(page: 1, month: '2026-11')).thenAnswer((_) => slow.future);
      when(() => get(page: 1, month: '2026-10')).thenAnswer((_) async => Success(data: historyPage(1, total: 5)));
      final b = build();
      b.add(const HistoryMonthChanged('2026-11'));
      await pumpEventQueue();
      b.add(const HistoryMonthChanged('2026-10'));
      await pumpEventQueue();
      slow.complete(Success(data: historyPage(1)));
      await pumpEventQueue();

      expect(b.month, '2026-10');
      expect(b.items.length, 5);
      expect(b.hasReachedMax, isTrue);
      await b.close();
    });

    test('a next page is dropped when the list was refreshed meanwhile', () async {
      when(() => get(page: 2, month: null)).thenAnswer((_) => slow.future);
      final b = build();
      b.add(const HistoryStarted());
      await pumpEventQueue();
      b.add(const HistoryNextPageRequested());
      await pumpEventQueue();
      expect(b.isLoadingMore, isTrue);
      b.add(const HistoryRefreshed());
      await pumpEventQueue();
      slow.complete(Success(data: historyPage(2)));
      await pumpEventQueue();

      expect(b.items.length, 20);
      expect(b.page, 1);
      expect(b.isLoadingMore, isFalse);
      await b.close();
    });
  });

  test('groups items by UAE day with first / last flags', () {
    final rows = HistoryGrouper.group([transaction(id: 'a'), transaction(id: 'b')], kNow);
    expect(rows.length, 3);
    expect((rows[1] as HistoryItemRow).isFirstInDay, isTrue);
    expect((rows[2] as HistoryItemRow).isLastInDay, isTrue);
  });
}
