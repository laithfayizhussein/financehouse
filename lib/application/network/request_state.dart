import 'package:financehouse/application/network/failure.dart';

/// Result of every repository call.
///
/// The UI never sees a raw exception: a failed call is an [Error] holding a
/// typed [Failure].
sealed class RequestState<T> {
  const RequestState();
}

class Success<T> extends RequestState<T> {
  final T data;

  /// Set when [data] came from the offline cache instead of the server.
  final DateTime? cachedAt;

  const Success({required this.data, this.cachedAt});

  bool get isFromCache => cachedAt != null;
}

class Error<T> extends RequestState<T> {
  final Failure failure;

  const Error({required this.failure});
}
