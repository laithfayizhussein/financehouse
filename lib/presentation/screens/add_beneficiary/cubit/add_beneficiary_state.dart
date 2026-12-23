part of 'add_beneficiary_cubit.dart';

enum AddBeneficiaryStatus { idle, submitting, success }

class AddBeneficiaryState extends Equatable {
  final String nickname;

  /// What the user typed after the fixed +971 prefix.
  final String phone;
  final bool showNicknameError;
  final bool showPhoneError;
  final BeneficiaryResponse? duplicateOf;
  final AddBeneficiaryStatus status;
  final Failure? submitFailure;
  final BeneficiaryResponse? created;
  final int slotsLeft;

  const AddBeneficiaryState({
    this.nickname = '',
    this.phone = '',
    this.showNicknameError = false,
    this.showPhoneError = false,
    this.duplicateOf,
    this.status = AddBeneficiaryStatus.idle,
    this.submitFailure,
    this.created,
    required this.slotsLeft,
  });

  int get nicknameLength => NicknameValidator.length(nickname);

  NicknameError? get nicknameError => NicknameValidator.validate(nickname);

  bool get isPhoneValid => PhoneNumberValidator.isValid(phone);

  bool get isValid => nicknameError == null && isPhoneValid && duplicateOf == null && slotsLeft > 0;

  bool get isSubmitting => status == AddBeneficiaryStatus.submitting;

  /// Over 20 is shown at once, without waiting for the debounce.
  bool get isNicknameTooLong => nicknameError == NicknameError.tooLong;

  AddBeneficiaryState copyWith({
    String? nickname,
    String? phone,
    bool? showNicknameError,
    bool? showPhoneError,
    BeneficiaryResponse? Function()? duplicateOf,
    AddBeneficiaryStatus? status,
    Failure? Function()? submitFailure,
    BeneficiaryResponse? created,
  }) => AddBeneficiaryState(
    nickname: nickname ?? this.nickname,
    phone: phone ?? this.phone,
    showNicknameError: showNicknameError ?? this.showNicknameError,
    showPhoneError: showPhoneError ?? this.showPhoneError,
    duplicateOf: duplicateOf != null ? duplicateOf() : this.duplicateOf,
    status: status ?? this.status,
    submitFailure: submitFailure != null ? submitFailure() : this.submitFailure,
    created: created ?? this.created,
    slotsLeft: slotsLeft,
  );

  @override
  List<Object?> get props => [
    nickname,
    phone,
    showNicknameError,
    showPhoneError,
    duplicateOf,
    status,
    submitFailure,
    created,
    slotsLeft,
  ];
}
