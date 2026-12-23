import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/user_response.dart';

abstract class UserRepository {
  /// Current user with balance and verification status.
  Future<RequestState<UserResponse>> getUser();
}
