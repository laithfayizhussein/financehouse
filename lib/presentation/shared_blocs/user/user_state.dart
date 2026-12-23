part of 'user_cubit.dart';

/// Tells the screens that the user was loaded or changed. The user itself is
/// in [AppSession].
///
/// No `Equatable` on purpose: when only the balance changes these fields stay
/// the same, and bloc would skip an equal state.
class UserState {
  final LoadStatus status;
  final Failure? failure;

  /// Set when the user came from the offline cache.
  final DateTime? cachedAt;

  UserState({this.status = LoadStatus.initial, this.failure, this.cachedAt});
}
