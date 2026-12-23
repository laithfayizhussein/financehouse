import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_options_response.dart';
import 'package:financehouse/domain/repository/top_up_repo.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class GetTopUpOptionsUsecase {
  final TopUpRepository repository;

  GetTopUpOptionsUsecase(this.repository);

  Future<RequestState<TopUpOptionsResponse>> call() => repository.getOptions();
}
