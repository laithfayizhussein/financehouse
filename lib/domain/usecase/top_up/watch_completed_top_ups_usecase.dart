import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/repository/top_up_repo.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class WatchCompletedTopUpsUsecase {
  final TopUpRepository repository;

  WatchCompletedTopUpsUsecase(this.repository);

  Stream<TopUpTransactionResponse> call() => repository.completedTopUps;
}
