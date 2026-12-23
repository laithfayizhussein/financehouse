import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/api_services/top_up_api.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/data/repository_impl/base/api_call_handler.dart';
import 'package:financehouse/domain/repository/user_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UserRepository)
class UserRepoImpl with ApiCallHandler implements UserRepository {
  final TopUpApi api;
  final CacheStore cache;

  UserRepoImpl(this.api, this.cache);

  @override
  Future<RequestState<UserResponse>> getUser() => handleCachedCall(
    cache: cache,
    key: CacheKeys.user,
    call: api.getUser,
    toJson: (data) => data.toJson(),
    fromJson: UserResponse.fromJson,
  );
}
