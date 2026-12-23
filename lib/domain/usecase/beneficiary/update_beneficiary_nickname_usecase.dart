import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/request/update_beneficiary_body.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/repository/beneficiary_repo.dart';
import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class UpdateBeneficiaryNicknameUsecase {
  final BeneficiaryRepository repository;

  UpdateBeneficiaryNicknameUsecase(this.repository);

  Future<RequestState<BeneficiaryResponse>> call({required String id, required String nickname}) async {
    if (!NicknameValidator.isValid(nickname)) {
      return const Error(failure: ValidationFailure(ApiErrorCode.invalidNickname));
    }
    return repository.updateBeneficiary(
      id: id,
      body: UpdateBeneficiaryBody(nickname: nickname.trim()),
    );
  }
}
