import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/request/top_up_body.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/data/models/response/top_up_history_response.dart';
import 'package:financehouse/data/models/response/top_up_options_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';

abstract class TopUpRepository {
  Future<RequestState<TopUpOptionsResponse>> getOptions();

  /// Usage for a UAE month, `yyyy-MM`.
  Future<RequestState<MonthlyUsageResponse>> getMonthlyUsage({required String month});

  /// Sends a top-up. The same [idempotencyKey] never charges twice.
  Future<RequestState<TopUpTransactionResponse>> submitTopUp({required TopUpBody body, required String idempotencyKey});

  Future<RequestState<TopUpHistoryResponse>> getHistory({required int page, required int pageSize, String? month});

  /// Emits each successful top-up so balance, usage and history refresh.
  Stream<TopUpTransactionResponse> get completedTopUps;
}
