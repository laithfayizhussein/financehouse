part of 'beneficiaries_bloc.dart';

sealed class BeneficiariesEvent extends Equatable {
  const BeneficiariesEvent();

  @override
  List<Object?> get props => [];
}

class LoadBeneficiariesEvent extends BeneficiariesEvent {
  /// Completed when the load ends, for pull-to-refresh.
  final Completer<void>? completer;

  const LoadBeneficiariesEvent({this.completer});
}

class BeneficiaryAddedEvent extends BeneficiariesEvent {
  final BeneficiaryResponse beneficiary;

  const BeneficiaryAddedEvent(this.beneficiary);

  @override
  List<Object?> get props => [beneficiary];
}

class UpdateBeneficiaryNicknameEvent extends BeneficiariesEvent {
  final String id;
  final String nickname;

  const UpdateBeneficiaryNicknameEvent({required this.id, required this.nickname});

  @override
  List<Object?> get props => [id, nickname];
}

class RemoveBeneficiaryEvent extends BeneficiariesEvent {
  final String id;

  const RemoveBeneficiaryEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// The UI showed the result of the last edit / remove.
class BeneficiaryActionHandledEvent extends BeneficiariesEvent {
  const BeneficiaryActionHandledEvent();
}
