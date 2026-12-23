import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/domain/repository/user_repo.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class GetUserUsecase {
  final UserRepository repository;

  GetUserUsecase(this.repository);

  Future<RequestState<UserResponse>> call() => repository.getUser();
}
