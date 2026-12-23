import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/request/top_up_body.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/repository/top_up_repo.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class SubmitTopUpUsecase {
  final TopUpRepository repository;

  SubmitTopUpUsecase(this.repository);

  Future<RequestState<TopUpTransactionResponse>> call({
    required String beneficiaryId,
    required Money amount,
    required String idempotencyKey,
  }) => repository.submitTopUp(
    body: TopUpBody(beneficiaryId: beneficiaryId, amount: amount),
    idempotencyKey: idempotencyKey,
  );
}
