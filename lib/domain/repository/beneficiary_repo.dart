import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/request/add_beneficiary_body.dart';
import 'package:financehouse/data/models/request/update_beneficiary_body.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';

abstract class BeneficiaryRepository {
  /// Active beneficiaries with this month's usage.
  Future<RequestState<BeneficiariesResponse>> getBeneficiaries();

  Future<RequestState<BeneficiaryResponse>> addBeneficiary(AddBeneficiaryBody body);

  Future<RequestState<BeneficiaryResponse>> updateBeneficiary({
    required String id,
    required UpdateBeneficiaryBody body,
  });

  /// Soft delete: the beneficiary becomes inactive and frees a slot.
  Future<RequestState<void>> removeBeneficiary({required String id});
}
