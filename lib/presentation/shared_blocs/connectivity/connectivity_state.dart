part of 'connectivity_cubit.dart';

class ConnectivityState extends Equatable {
  final bool isOnline;
  final bool isSimulatingOffline;

  /// When data was last saved from the server ("showing data from HH:MM").
  final DateTime? lastSyncedAt;

  const ConnectivityState({this.isOnline = true, this.isSimulatingOffline = false, this.lastSyncedAt});

  bool get isOffline => !isOnline;

  @override
  List<Object?> get props => [isOnline, isSimulatingOffline, lastSyncedAt];
}
