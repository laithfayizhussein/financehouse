import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/usecase/top_up/get_top_up_history_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter/widgets.dart' show ScrollController;
import 'package:flutter_bloc/flutter_bloc.dart';

part 'history_event.dart';
part 'history_row.dart';
part 'history_state.dart';

/// Paginated top-up history (20 per page) with a month filter.
///
/// The bloc holds all the data. The screen reads it from here (`bloc.items`)
/// inside a `BlocBuilder`; [HistoryState] only tells it when to rebuild.
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  static const int monthsShown = 6;

  /// Ask for the next page this many pixels before the end of the list.
  static const double _loadMoreOffset = 600;

  //***************************** USECASE *********************************//
  final GetTopUpHistoryUsecase _getHistory;
  final AppClock _clock;
  StreamSubscription<TopUpTransactionResponse>? _topUps;

  //***************************** VARIABLES *******************************//
  /// Give this to the history list. Attach it to one list only.
  final ScrollController scrollController = ScrollController();

  // The screen only reads these. To change one, add an event.

  LoadStatus status = LoadStatus.initial;
  Failure? failure;

  /// Selected month `yyyy-MM`; null shows every month.
  String? month;

  /// Months offered in the filter (UAE dates, newest first).
  List<DateTime> months;

  List<TopUpTransactionResponse> items = const [];

  /// [items] grouped by day, ready for the list.
  List<HistoryRow> sections = const [];

  // Pagination
  int page = 0;
  bool hasReachedMax = false;
  bool isLoadingMore = false;
  Failure? loadMoreFailure;

  /// Set when [items] came from the offline cache.
  DateTime? cachedAt;

  /// Number of the newest first-page request. An older one that answers late
  /// is ignored, so it can't replace the items of the month now selected.
  int _requestId = 0;

  HistoryBloc({
    GetTopUpHistoryUsecase? getHistory,
    WatchCompletedTopUpsUsecase? watchTopUps,
    AppClock? clock,
  }) : _getHistory = getHistory ?? getIt(),
       _clock = clock ?? getIt(),
       months = monthsFor((clock ?? getIt<AppClock>()).now()),
       super(HistoryInitialState()) {
    //***************************** EVENTS *********************************//
    on<HistoryStarted>(_reload, transformer: restartable());
    on<HistoryRefreshed>(_reload, transformer: restartable());
    on<HistoryMonthChanged>(_monthChanged, transformer: restartable());
    on<HistoryNextPageRequested>(_nextPage, transformer: droppable());

    _topUps = (watchTopUps ?? getIt<WatchCompletedTopUpsUsecase>())().listen(
      (_) => add(const HistoryRefreshed()),
    );
    _registerPagination();
  }

  //***************************** METHODS *********************************//

  void _registerPagination() {
    scrollController.addListener(() {
      if (scrollController.position.extentAfter < _loadMoreOffset) {
        add(const HistoryNextPageRequested());
      }
    });
  }

  /// The current UAE month and the [monthsShown] - 1 before it.
  static List<DateTime> monthsFor(DateTime now) => [
    for (var i = 0; i < monthsShown; i++) UaeCalendar.monthsAgo(now, i),
  ];

  List<DateTime> _months() => monthsFor(_clock.now());

  Future<void> _reload(HistoryEvent event, Emitter<HistoryState> emit) async {
    months = _months();
    if (items.isEmpty) {
      _clear();
      emit(HistoryLoadingState());
    }
    await _loadFirstPage(emit);
    if (event is HistoryRefreshed) event.completer?.complete();
  }

  Future<void> _monthChanged(
    HistoryMonthChanged event,
    Emitter<HistoryState> emit,
  ) async {
    if (scrollController.hasClients) scrollController.jumpTo(0);
    if (event.month == month && status.isSuccess) return;
    month = event.month;
    _clear();
    emit(HistoryLoadingState());
    await _loadFirstPage(emit);
  }

  Future<void> _loadFirstPage(Emitter<HistoryState> emit) async {
    final requestId = ++_requestId;
    final result = await _getHistory(page: 1, month: month);
    if (requestId != _requestId) return;

    switch (result) {
      case Success(:final data, cachedAt: final savedAt):
        status = LoadStatus.success;
        failure = null;
        _setItems(data.items);
        page = 1;
        // Offline: only the cached first page exists.
        hasReachedMax = !data.hasMore || savedAt != null;
        isLoadingMore = false;
        loadMoreFailure = null;
        cachedAt = savedAt;
        emit(HistoryLoadedState());
      case Error(failure: final error):
        // Keep showing the current items when a refresh fails.
        if (items.isEmpty) status = LoadStatus.failure;
        failure = error;
        emit(HistoryFailedState());
    }
  }

  Future<void> _nextPage(
    HistoryNextPageRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (hasReachedMax || isLoadingMore || !status.isSuccess) return;
    isLoadingMore = true;
    loadMoreFailure = null;
    emit(HistoryLoadingMoreState());

    final currentItems = items;
    final result = await _getHistory(page: page + 1, month: month);
    // Refreshed or another month meanwhile: this page no longer fits the list.
    if (!identical(items, currentItems)) return;

    isLoadingMore = false;
    switch (result) {
      case Success(:final data):
        _setItems([...items, ...data.items]);
        page = data.page;
        hasReachedMax = !data.hasMore;
        emit(HistoryLoadedState());
      case Error(failure: final error):
        loadMoreFailure = error;
        emit(HistoryLoadMoreFailedState());
    }
  }

  void _setItems(List<TopUpTransactionResponse> newItems) {
    items = newItems;
    sections = HistoryGrouper.group(newItems, _clock.now());
  }

  /// Empties the list before a first load or another month.
  void _clear() {
    status = LoadStatus.loading;
    failure = null;
    items = const [];
    sections = const [];
    page = 0;
    hasReachedMax = false;
    isLoadingMore = false;
    loadMoreFailure = null;
    cachedAt = null;
  }

  @override
  Future<void> close() async {
    await _topUps?.cancel();
    scrollController.dispose();
    return super.close();
  }
}

/// Builds the flat list the history screen renders: a header row before each
/// UAE calendar day, then its top-ups. Done once per page, not in `build`.
abstract final class HistoryGrouper {
  static List<HistoryRow> group(
    List<TopUpTransactionResponse> items,
    DateTime now,
  ) {
    final rows = <HistoryRow>[];
    final today = _day(now);
    final yesterday = today.subtract(const Duration(days: 1));
    for (var i = 0; i < items.length; i++) {
      final day = _day(items[i].createdAt);
      final isFirst = i == 0 || _day(items[i - 1].createdAt) != day;
      final isLast =
          i == items.length - 1 || _day(items[i + 1].createdAt) != day;
      if (isFirst) {
        final kind = day == today
            ? DayKind.today
            : day == yesterday
            ? DayKind.yesterday
            : DayKind.other;
        rows.add(HistoryHeaderRow(day, kind));
      }
      rows.add(
        HistoryItemRow(items[i], isFirstInDay: isFirst, isLastInDay: isLast),
      );
    }
    return rows;
  }

  static DateTime _day(DateTime instant) {
    final uae = UaeCalendar.toUae(instant);
    return DateTime.utc(uae.year, uae.month, uae.day);
  }
}
