part of 'beneficiaries_bloc.dart';

enum BeneficiaryActionType { edit, remove }

enum ActionStatus { idle, inProgress, success, failure }

class BeneficiaryAction extends Equatable {
  final BeneficiaryActionType? type;
  final ActionStatus status;
  final Failure? failure;

  const BeneficiaryAction(this.type, this.status, [this.failure]);

  const BeneficiaryAction.idle() : type = null, status = ActionStatus.idle, failure = null;

  @override
  List<Object?> get props => [type, status, failure];
}

class BeneficiariesState extends Equatable {
  final LoadStatus status;
  final List<BeneficiaryResponse> items;
  final int maxActive;
  final Failure? failure;
  final DateTime? cachedAt;
  final BeneficiaryAction action;

  const BeneficiariesState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.maxActive = 5,
    this.failure,
    this.cachedAt,
    this.action = const BeneficiaryAction.idle(),
  });

  bool get hasLoaded => status == LoadStatus.success || items.isNotEmpty;

  /// R2.
  bool get canAddMore => BeneficiaryRules.canAddMore(activeCount: items.length, maxActive: maxActive);

  int get slotsLeft => BeneficiaryRules.slotsLeft(activeCount: items.length, maxActive: maxActive);

  BeneficiaryResponse? byId(String id) {
    for (final b in items) {
      if (b.id == id) return b;
    }
    return null;
  }

  BeneficiariesState copyWith({
    LoadStatus? status,
    List<BeneficiaryResponse>? items,
    int? maxActive,
    Failure? failure,
    DateTime? Function()? cachedAt,
    BeneficiaryAction? action,
  }) => BeneficiariesState(
    status: status ?? this.status,
    items: items ?? this.items,
    maxActive: maxActive ?? this.maxActive,
    failure: failure,
    cachedAt: cachedAt != null ? cachedAt() : this.cachedAt,
    action: action ?? this.action,
  );

  @override
  List<Object?> get props => [status, items, maxActive, failure, cachedAt, action];
}
