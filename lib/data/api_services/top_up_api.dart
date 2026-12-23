import 'package:dio/dio.dart';
import 'package:financehouse/data/models/request/add_beneficiary_body.dart';
import 'package:financehouse/data/models/request/top_up_body.dart';
import 'package:financehouse/data/models/request/update_beneficiary_body.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/data/models/response/top_up_history_response.dart';
import 'package:financehouse/data/models/response/top_up_options_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:retrofit/retrofit.dart';

part 'top_up_api.g.dart';

/// REST contract of the top-up service. The base URL comes from [Dio].
@RestApi()
abstract class TopUpApi {
  factory TopUpApi(Dio dio, {String? baseUrl}) = _TopUpApi;

  // ################# USER ################//
  @GET('/user')
  Future<UserResponse> getUser();

  // ################# BENEFICIARIES ################//
  @GET('/beneficiaries')
  Future<BeneficiariesResponse> getBeneficiaries();

  @POST('/beneficiaries')
  Future<BeneficiaryResponse> addBeneficiary(@Body() AddBeneficiaryBody body);

  @PATCH('/beneficiaries/{id}')
  Future<BeneficiaryResponse> updateBeneficiary(@Path('id') String id, @Body() UpdateBeneficiaryBody body);

  @DELETE('/beneficiaries/{id}')
  Future<void> removeBeneficiary(@Path('id') String id);

  // ################# TOP-UP ################//
  @GET('/topup/options')
  Future<TopUpOptionsResponse> getTopUpOptions();

  @GET('/topup/usage')
  Future<MonthlyUsageResponse> getMonthlyUsage(@Query('month') String month);

  @POST('/topups')
  Future<TopUpTransactionResponse> submitTopUp(
    @Header('Idempotency-Key') String idempotencyKey,
    @Body() TopUpBody body,
  );

  @GET('/topups')
  Future<TopUpHistoryResponse> getTopUpHistory(
    @Query('page') int page,
    @Query('pageSize') int pageSize,
    @Query('month') String? month,
  );
}
