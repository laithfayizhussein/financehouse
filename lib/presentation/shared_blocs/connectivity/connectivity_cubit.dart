import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'connectivity_state.dart';

class ConnectivityCubit extends Cubit<ConnectivityState> {
  final ConnectivityService _service;
  final CacheStore _cache;
  StreamSubscription<bool>? _subscription;

  ConnectivityCubit({ConnectivityService? service, CacheStore? cache})
    : _service = service ?? getIt(),
      _cache = cache ?? getIt(),
      super(const ConnectivityState()) {
    _emit(_service.isOnline);
    _subscription = _service.onStatusChanged.listen(_emit);
  }

  void _emit(bool isOnline) => emit(
    ConnectivityState(
      isOnline: isOnline,
      isSimulatingOffline: _service.isSimulatingOffline,
      lastSyncedAt: _cache.lastSyncedAt,
    ),
  );

  void setSimulateOffline(bool value) {
    _service.setSimulateOffline(value);
    _emit(_service.isOnline);
  }

  Future<void> recheck() async => _emit(await _service.recheck());

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
