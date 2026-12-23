part of 'top_up_bloc.dart';

sealed class TopUpEvent extends Equatable {
  const TopUpEvent();

  @override
  List<Object?> get props => [];
}

class TopUpStarted extends TopUpEvent {
  final TopUpInputs inputs;
  final BeneficiaryResponse? beneficiary;

  const TopUpStarted({required this.inputs, this.beneficiary});

  @override
  List<Object?> get props => [inputs, beneficiary];
}

/// Balance, usage, verification or beneficiaries changed elsewhere.
class TopUpInputsUpdated extends TopUpEvent {
  final TopUpInputs inputs;

  const TopUpInputsUpdated(this.inputs);

  @override
  List<Object?> get props => [inputs];
}

class TopUpBeneficiarySelected extends TopUpEvent {
  final BeneficiaryResponse beneficiary;

  const TopUpBeneficiarySelected(this.beneficiary);

  @override
  List<Object?> get props => [beneficiary];
}

class TopUpAmountSelected extends TopUpEvent {
  final Money amount;

  const TopUpAmountSelected(this.amount);

  @override
  List<Object?> get props => [amount];
}

class TopUpSubmitted extends TopUpEvent {
  const TopUpSubmitted();
}

/// Back from the failure screen to try again.
class TopUpFailureDismissed extends TopUpEvent {
  const TopUpFailureDismissed();
}

/// "Top up again" after a success.
class TopUpRestarted extends TopUpEvent {
  const TopUpRestarted();
}
