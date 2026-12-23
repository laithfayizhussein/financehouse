import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/data/models/response/top_up_options_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/usecase/top_up/get_monthly_usage_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/get_top_up_options_usecase.dart';
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/domain/value_objects/top_up_policy.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'top_up_options_state.dart';

/// Top-up options, limits and this month's usage.
class TopUpOptionsCubit extends Cubit<TopUpOptionsState> {
  final GetTopUpOptionsUsecase _getOptions;
  final GetMonthlyUsageUsecase _getUsage;
  StreamSubscription<TopUpTransactionResponse>? _topUps;

  TopUpOptionsCubit({
    GetTopUpOptionsUsecase? getOptions,
    GetMonthlyUsageUsecase? getUsage,
    WatchCompletedTopUpsUsecase? watchTopUps,
  }) : _getOptions = getOptions ?? getIt(),
       _getUsage = getUsage ?? getIt(),
       super(const TopUpOptionsState()) {
    _topUps = (watchTopUps ?? getIt<WatchCompletedTopUpsUsecase>())().listen((_) => loadUsage());
  }

  Future<void> load() async {
    if (state.usage == null) emit(state.copyWith(status: LoadStatus.loading));
    final results = await Future.wait([_getOptions(), _getUsage()]);
    if (isClosed) return;
    final options = results[0] as RequestState<TopUpOptionsResponse>;
    final usage = results[1] as RequestState<MonthlyUsageResponse>;

    var next = state;
    Failure? failure;
    switch (options) {
      case Success(:final data):
        next = next.copyWith(policy: data.toPolicy());
      case Error(failure: final f):
        failure = f; // Keep the fallback policy.
    }
    switch (usage) {
      case Success(:final data, :final cachedAt):
        next = next.copyWith(usage: data, cachedAt: () => cachedAt);
      case Error(failure: final f):
        failure ??= f;
    }
    emit(
      next.copyWith(
        status: next.usage == null && failure != null ? LoadStatus.failure : LoadStatus.success,
        failure: failure,
      ),
    );
  }

  Future<void> loadUsage() async {
    final result = await _getUsage();
    if (isClosed) return;
    if (result case Success(:final data, :final cachedAt)) {
      emit(state.copyWith(status: LoadStatus.success, usage: data, cachedAt: () => cachedAt));
    }
  }

  @override
  Future<void> close() async {
    await _topUps?.cancel();
    return super.close();
  }
}
