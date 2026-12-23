import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_history_response.dart';
import 'package:financehouse/domain/repository/top_up_repo.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class GetTopUpHistoryUsecase {
  static const int defaultPageSize = 20;

  final TopUpRepository repository;

  GetTopUpHistoryUsecase(this.repository);

  /// [month] is `yyyy-MM`, or null for every month.
  Future<RequestState<TopUpHistoryResponse>> call({required int page, int pageSize = defaultPageSize, String? month}) =>
      repository.getHistory(page: page, pageSize: pageSize, month: month);
}
