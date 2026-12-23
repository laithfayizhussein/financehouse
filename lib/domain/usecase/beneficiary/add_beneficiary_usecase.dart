import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/request/add_beneficiary_body.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/repository/beneficiary_repo.dart';
import 'package:financehouse/domain/rules/beneficiary_rules.dart';
import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:financehouse/domain/rules/phone_number_validator.dart';
import 'package:injectable/injectable.dart';

/// Validates R2, R3, A5 and A6 locally, then saves the beneficiary.
@Injectable()
class AddBeneficiaryUsecase {
  final BeneficiaryRepository repository;

  AddBeneficiaryUsecase(this.repository);

  Future<RequestState<BeneficiaryResponse>> call({
    required String nickname,
    required String phoneNumber,
    required List<BeneficiaryResponse> active,
    required int maxActive,
  }) async {
    if (!NicknameValidator.isValid(nickname)) {
      return const Error(failure: ValidationFailure(ApiErrorCode.invalidNickname));
    }
    final normalized = PhoneNumberValidator.normalize(phoneNumber);
    if (normalized == null) {
      return const Error(failure: ValidationFailure(ApiErrorCode.invalidPhoneNumber));
    }
    if (BeneficiaryRules.findDuplicate(normalized, active.map((b) => b.phoneNumber)) != null) {
      return const Error(failure: ValidationFailure(ApiErrorCode.duplicateBeneficiary));
    }
    if (!BeneficiaryRules.canAddMore(activeCount: active.length, maxActive: maxActive)) {
      return const Error(failure: LimitFailure(LimitType.maxBeneficiaries));
    }
    return repository.addBeneficiary(AddBeneficiaryBody(nickname: nickname.trim(), phoneNumber: normalized));
  }
}
