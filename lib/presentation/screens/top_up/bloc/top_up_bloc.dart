import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/domain/usecase/top_up/submit_top_up_usecase.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_inputs.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_limits.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_summary.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

part 'top_up_event.dart';
part 'top_up_state.dart';

enum SubmitStatus { idle, processing, success, failure }

/// One top-up flow: pick beneficiary and amount, review, submit.
///
/// The bloc holds all the data and does all the calculations. Screens read it
/// from here (`bloc.summary`) inside a `BlocBuilder`; [TopUpState] only tells
/// them when to rebuild. The limits themselves (R1, R5–R9) are in [TopUpRules].
class TopUpBloc extends Bloc<TopUpEvent, TopUpState> {
  //***************************** USECASE *********************************//
  final SubmitTopUpUsecase _submitTopUp;

  //***************************** VARIABLES *******************************//
  // Screens only read these. To change one, add an event.

  // Choose amount
  TopUpInputs? inputs;
  BeneficiaryResponse? beneficiary;

  /// Null until [inputs] arrive.
  TopUpLimits? limits;
  List<AmountOption> options = const [];

  /// A disabled amount the user tapped, to explain why it is blocked.
  AmountOption? attempted;

  /// Null until an allowed amount is selected.
  TopUpSummary? summary;

  // Submit
  SubmitStatus submitStatus = SubmitStatus.idle;
  TopUpTransactionResponse? transaction;
  Failure? failure;

  /// Sent as `Idempotency-Key`, so the server charges a top-up only once.
  /// Changes with every new choice and stays the same for a safe retry.
  /// Always set before a submit: selecting an amount creates one.
  late String _idempotencyKey;
  final String Function() _newKey;

  Money? get selectedAmount => summary?.amount;

  bool get canContinue => summary != null;

  bool get isProcessing => submitStatus == SubmitStatus.processing;

  TopUpBloc({
    SubmitTopUpUsecase? submitTopUp,
    String Function()? idempotencyKeyGenerator,
  }) : _submitTopUp = submitTopUp ?? getIt(),
       _newKey = idempotencyKeyGenerator ?? const Uuid().v4,
       super(TopUpInitialState()) {
    //***************************** EVENTS *********************************//
    on<TopUpStarted>(_started);
    on<TopUpInputsUpdated>(_inputsUpdated);
    on<TopUpBeneficiarySelected>(_beneficiarySelected);
    on<TopUpAmountSelected>(_amountSelected);
    on<TopUpSubmitted>(_submitted, transformer: droppable());
    on<TopUpFailureDismissed>(_failureDismissed);
    on<TopUpRestarted>(_restarted);
  }

  //***************************** CHOOSE AMOUNT ***************************//

  void _started(TopUpStarted event, Emitter<TopUpState> emit) {
    inputs = event.inputs;
    beneficiary = event.beneficiary;
    _idempotencyKey = _newKey();
    _recalculate();
    emit(TopUpUpdatedState());
  }

  void _inputsUpdated(TopUpInputsUpdated event, Emitter<TopUpState> emit) {
    if (isProcessing || event.inputs == inputs) return;
    inputs = event.inputs;
    // Take the fresh copy of the beneficiary; null when it was removed.
    beneficiary = event.inputs.beneficiaries
        .where((b) => b.id == beneficiary?.id)
        .firstOrNull;
    _recalculate();
    emit(TopUpUpdatedState());
  }

  void _beneficiarySelected(
    TopUpBeneficiarySelected event,
    Emitter<TopUpState> emit,
  ) {
    if (isProcessing) return;
    beneficiary = event.beneficiary;
    summary = null;
    _idempotencyKey = _newKey();
    _recalculate();
    emit(TopUpUpdatedState());
  }

  void _amountSelected(TopUpAmountSelected event, Emitter<TopUpState> emit) {
    final limits = this.limits;
    final option = options.where((o) => o.amount == event.amount).firstOrNull;
    if (isProcessing || limits == null || option == null) return;
    if (option.amount == selectedAmount) return;

    if (option.isEnabled) {
      summary = _calculateSummary(option.amount, limits);
      attempted = null;
      _idempotencyKey = _newKey();
    } else {
      summary = null;
      attempted = option;
    }
    emit(TopUpUpdatedState());
  }

  //***************************** SUBMIT **********************************//

  Future<void> _submitted(
    TopUpSubmitted event,
    Emitter<TopUpState> emit,
  ) async {
    final beneficiary = this.beneficiary;
    final amount = selectedAmount;
    if (isProcessing || beneficiary == null || amount == null) return;

    submitStatus = SubmitStatus.processing;
    failure = null;
    emit(TopUpProcessingState());

    final result = await _submitTopUp(
      beneficiaryId: beneficiary.id,
      amount: amount,
      idempotencyKey: _idempotencyKey,
    );
    switch (result) {
      case Success(:final data):
        submitStatus = SubmitStatus.success;
        transaction = data;
        emit(TopUpSucceedState());
      case Error(failure: final error):
        submitStatus = SubmitStatus.failure;
        failure = error;
        // Keep the key when we can't know if the server charged (network /
        // 5xx): retrying with it never charges twice. A clear rejection gets
        // a fresh key.
        final mayHaveCharged =
            error is NetworkFailure || error is ServerFailure;
        if (!mayHaveCharged) _idempotencyKey = _newKey();
        emit(TopUpFailedState());
    }
  }

  void _failureDismissed(
    TopUpFailureDismissed event,
    Emitter<TopUpState> emit,
  ) {
    submitStatus = SubmitStatus.idle;
    failure = null;
    emit(TopUpUpdatedState());
  }

  void _restarted(TopUpRestarted event, Emitter<TopUpState> emit) {
    submitStatus = SubmitStatus.idle;
    transaction = null;
    failure = null;
    summary = null;
    _idempotencyKey = _newKey();
    _recalculate();
    emit(TopUpUpdatedState());
  }

  //***************************** CALCULATIONS ****************************//

  /// Updates [limits], [options] and [summary] after [inputs] or
  /// [beneficiary] changed. Drops a selected amount that is no longer allowed.
  void _recalculate() {
    final inputs = this.inputs;
    if (inputs == null) return;

    final rules = TopUpRules(inputs.policy);
    final context = TopUpContext(
      balance: inputs.user.balance,
      isVerified: inputs.user.isVerified,
      usedByBeneficiary: _usedBy(beneficiary, inputs),
      usedInTotal: _usedInTotal(inputs),
    );
    final newLimits = _calculateLimits(rules, context);
    final selected = selectedAmount;
    final keepSelected =
        beneficiary != null &&
        selected != null &&
        rules.isAllowed(selected, context);

    limits = newLimits;
    options = beneficiary == null ? const [] : rules.options(context);
    summary = keepSelected ? _calculateSummary(selected, newLimits) : null;
    attempted = null;
  }

  TopUpLimits _calculateLimits(TopUpRules rules, TopUpContext context) =>
      TopUpLimits(
        balance: context.balance,
        isVerified: context.isVerified,
        fee: rules.policy.fee,
        beneficiaryCap: rules.perBeneficiaryCap(context.isVerified),
        usedByBeneficiary: context.usedByBeneficiary,
        remainingForBeneficiary: rules.remainingForBeneficiary(context),
        usedInTotal: context.usedInTotal,
        remainingTotal: rules.remainingTotal(context),
        largestAllowed: rules.largestAllowed(context),
      );

  TopUpSummary _calculateSummary(Money amount, TopUpLimits limits) {
    final total = amount + limits.fee;
    return TopUpSummary(
      amount: amount,
      fee: limits.fee,
      total: total,
      balanceAfter: (limits.balance - total).orZero,
      remainingForBeneficiaryAfter:
          (limits.remainingForBeneficiary - amount).orZero,
      remainingTotalAfter: (limits.remainingTotal - amount).orZero,
    );
  }

  /// Used this month by [beneficiary]. Prefers the usage endpoint, and falls
  /// back to the value on the beneficiary itself.
  Money _usedBy(BeneficiaryResponse? beneficiary, TopUpInputs inputs) {
    if (beneficiary == null) return Money.zero;
    final usage = inputs.usage;
    final hasUsage =
        usage?.byBeneficiary.any((u) => u.beneficiaryId == beneficiary.id) ??
        false;
    return hasUsage ? usage!.usedBy(beneficiary.id) : beneficiary.monthlyUsed;
  }

  /// Used this month by all beneficiaries, with the same fallback.
  Money _usedInTotal(TopUpInputs inputs) =>
      inputs.usage?.totalUsed ??
      Money.sum(inputs.beneficiaries.map((b) => b.monthlyUsed));
}
