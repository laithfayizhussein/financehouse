import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/rules/beneficiary_rules.dart';
import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:financehouse/domain/rules/phone_number_validator.dart';
import 'package:financehouse/domain/usecase/beneficiary/add_beneficiary_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'add_beneficiary_state.dart';

/// Add-beneficiary form. The counter updates on every keystroke; error
/// messages appear after a 300 ms pause so they don't flash while typing.
class AddBeneficiaryCubit extends Cubit<AddBeneficiaryState> {
  static const Duration debounce = Duration(milliseconds: 300);

  final AddBeneficiaryUsecase _addBeneficiary;
  final List<BeneficiaryResponse> _active;
  final int _maxActive;
  Timer? _timer;
  bool _nicknameTouched = false;
  bool _phoneTouched = false;

  AddBeneficiaryCubit({
    required List<BeneficiaryResponse> active,
    required int maxActive,
    AddBeneficiaryUsecase? addBeneficiary,
  }) : _active = active,
       _maxActive = maxActive,
       _addBeneficiary = addBeneficiary ?? getIt(),
       super(
         AddBeneficiaryState(
           slotsLeft: BeneficiaryRules.slotsLeft(activeCount: active.length, maxActive: maxActive),
         ),
       );

  void nicknameChanged(String value) {
    _nicknameTouched = true;
    emit(state.copyWith(nickname: value, showNicknameError: false, submitFailure: () => null));
    _scheduleValidation();
  }

  void phoneChanged(String value) {
    _phoneTouched = true;
    // Duplicate check is cheap, so Save reflects it at once.
    emit(
      state.copyWith(
        phone: value,
        showPhoneError: false,
        duplicateOf: () => _duplicateOf(value),
        submitFailure: () => null,
      ),
    );
    _scheduleValidation();
  }

  void _scheduleValidation() {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      if (isClosed) return;
      emit(state.copyWith(showNicknameError: _nicknameTouched, showPhoneError: _phoneTouched));
    });
  }

  BeneficiaryResponse? _duplicateOf(String phone) {
    final match = BeneficiaryRules.findDuplicate(phone, _active.map((b) => b.phoneNumber));
    return match == null ? null : _active.firstWhere((b) => b.phoneNumber == match);
  }

  Future<void> submit() async {
    _timer?.cancel();
    final duplicate = _duplicateOf(state.phone);
    emit(state.copyWith(showNicknameError: true, showPhoneError: true, duplicateOf: () => duplicate));
    if (!state.isValid || state.isSubmitting) return;

    emit(state.copyWith(status: AddBeneficiaryStatus.submitting));
    final result = await _addBeneficiary(
      nickname: state.nickname,
      phoneNumber: state.phone,
      active: _active,
      maxActive: _maxActive,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(status: AddBeneficiaryStatus.success, created: data));
      case Error(:final failure):
        emit(state.copyWith(status: AddBeneficiaryStatus.idle, submitFailure: () => failure));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
