import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/repository/beneficiary_repo.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class GetBeneficiariesUsecase {
  final BeneficiaryRepository repository;

  GetBeneficiariesUsecase(this.repository);

  Future<RequestState<BeneficiariesResponse>> call() => repository.getBeneficiaries();
}
