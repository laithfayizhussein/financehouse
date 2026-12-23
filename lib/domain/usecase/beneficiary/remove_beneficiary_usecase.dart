import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/domain/repository/beneficiary_repo.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class RemoveBeneficiaryUsecase {
  final BeneficiaryRepository repository;

  RemoveBeneficiaryUsecase(this.repository);

  Future<RequestState<void>> call({required String id}) => repository.removeBeneficiary(id: id);
}
