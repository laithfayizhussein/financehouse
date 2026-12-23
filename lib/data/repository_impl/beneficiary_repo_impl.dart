import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/api_services/top_up_api.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/data/models/request/add_beneficiary_body.dart';
import 'package:financehouse/data/models/request/update_beneficiary_body.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/repository_impl/base/api_call_handler.dart';
import 'package:financehouse/domain/repository/beneficiary_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: BeneficiaryRepository)
class BeneficiaryRepoImpl with ApiCallHandler implements BeneficiaryRepository {
  final TopUpApi api;
  final CacheStore cache;

  BeneficiaryRepoImpl(this.api, this.cache);

  @override
  Future<RequestState<BeneficiariesResponse>> getBeneficiaries() => handleCachedCall(
    cache: cache,
    key: CacheKeys.beneficiaries,
    call: api.getBeneficiaries,
    toJson: (data) => data.toJson(),
    fromJson: BeneficiariesResponse.fromJson,
  );

  @override
  Future<RequestState<BeneficiaryResponse>> addBeneficiary(AddBeneficiaryBody body) =>
      handleCall(() => api.addBeneficiary(body));

  @override
  Future<RequestState<BeneficiaryResponse>> updateBeneficiary({
    required String id,
    required UpdateBeneficiaryBody body,
  }) => handleCall(() => api.updateBeneficiary(id, body));

  @override
  Future<RequestState<void>> removeBeneficiary({required String id}) => handleCall(() => api.removeBeneficiary(id));
}
