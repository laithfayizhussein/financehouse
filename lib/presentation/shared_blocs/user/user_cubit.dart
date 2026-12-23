import 'dart:async';

import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/usecase/top_up/watch_completed_top_ups_usecase.dart';
import 'package:financehouse/domain/usecase/user/get_user_usecase.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'user_state.dart';

/// Loads the user into [AppSession] and tells the screens when it changed.
/// The only place that writes `AppSession.user`.
class UserCubit extends Cubit<UserState> {
  final GetUserUsecase _getUser;
  final AppSession _session;
  StreamSubscription<TopUpTransactionResponse>? _topUps;

  UserCubit({GetUserUsecase? getUser, WatchCompletedTopUpsUsecase? watchTopUps, AppSession? session})
    : _getUser = getUser ?? getIt(),
      _session = session ?? getIt(),
      super(UserState()) {
    _topUps = (watchTopUps ?? getIt<WatchCompletedTopUpsUsecase>())().listen(_onTopUp);
  }

  Future<void> load() async {
    // Keep showing current data while refreshing.
    if (_session.user == null) emit(UserState(status: LoadStatus.loading));
    final result = await _getUser();
    if (isClosed) return;
    switch (result) {
      case Success(:final data, :final cachedAt):
        _session.user = data;
        emit(UserState(status: LoadStatus.success, cachedAt: cachedAt));
      case Error(:final failure):
        emit(
          UserState(
            status: _session.user == null ? LoadStatus.failure : LoadStatus.success,
            failure: failure,
            cachedAt: state.cachedAt,
          ),
        );
    }
  }

  void _onTopUp(TopUpTransactionResponse transaction) {
    final user = _session.user;
    final balanceAfter = transaction.balanceAfter;
    if (user == null || balanceAfter == null) return;
    _session.user = user.copyWith(balance: balanceAfter);
    emit(UserState(status: state.status, cachedAt: state.cachedAt));
  }

  @override
  Future<void> close() async {
    await _topUps?.cancel();
    return super.close();
  }
}
