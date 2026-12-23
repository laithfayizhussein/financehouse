part of 'top_up_options_cubit.dart';

class TopUpOptionsState extends Equatable {
  final LoadStatus status;

  /// Server values once loaded, [TopUpPolicy.fallback] before that.
  final TopUpPolicy policy;
  final MonthlyUsageResponse? usage;
  final Failure? failure;
  final DateTime? cachedAt;

  const TopUpOptionsState({
    this.status = LoadStatus.initial,
    this.policy = TopUpPolicy.fallback,
    this.usage,
    this.failure,
    this.cachedAt,
  });

  Money get totalUsed => usage?.totalUsed ?? Money.zero;

  Money get totalLimit => policy.totalMonthly;

  Money get remainingTotal => (totalLimit - totalUsed).orZero;

  TopUpOptionsState copyWith({
    LoadStatus? status,
    TopUpPolicy? policy,
    MonthlyUsageResponse? usage,
    Failure? failure,
    DateTime? Function()? cachedAt,
  }) => TopUpOptionsState(
    status: status ?? this.status,
    policy: policy ?? this.policy,
    usage: usage ?? this.usage,
    failure: failure,
    cachedAt: cachedAt != null ? cachedAt() : this.cachedAt,
  );

  @override
  List<Object?> get props => [status, policy, usage, failure, cachedAt];
}
