import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/usecase/top_up/get_top_up_history_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecentTopUpsState extends Equatable {
  final LoadStatus status;
  final List<TopUpTransactionResponse> items;

  const RecentTopUpsState({this.status = LoadStatus.initial, this.items = const []});

  @override
  List<Object?> get props => [status, items];
}

/// The last few top-ups for the Home screen.
class RecentTopUpsCubit extends Cubit<RecentTopUpsState> {
  static const int count = 3;

  final GetTopUpHistoryUsecase _getHistory;
  StreamSubscription<TopUpTransactionResponse>? _topUps;

  RecentTopUpsCubit({GetTopUpHistoryUsecase? getHistory, WatchCompletedTopUpsUsecase? watchTopUps})
    : _getHistory = getHistory ?? getIt(),
      super(const RecentTopUpsState()) {
    _topUps = (watchTopUps ?? getIt<WatchCompletedTopUpsUsecase>())().listen((_) => load());
  }

  Future<void> load() async {
    if (state.items.isEmpty) emit(const RecentTopUpsState(status: LoadStatus.loading));
    final result = await _getHistory(page: 1, pageSize: count);
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(RecentTopUpsState(status: LoadStatus.success, items: data.items));
      case Error():
        emit(RecentTopUpsState(status: state.items.isEmpty ? LoadStatus.failure : LoadStatus.success, items: state.items));
    }
  }

  @override
  Future<void> close() async {
    await _topUps?.cancel();
    return super.close();
  }
}
