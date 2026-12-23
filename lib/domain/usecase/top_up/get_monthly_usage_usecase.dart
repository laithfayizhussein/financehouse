import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/domain/repository/top_up_repo.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:injectable/injectable.dart';

/// Usage for the current UAE calendar month.
@Injectable()
class GetMonthlyUsageUsecase {
  final TopUpRepository repository;
  final AppClock clock;

  GetMonthlyUsageUsecase(this.repository, this.clock);

  Future<RequestState<MonthlyUsageResponse>> call() =>
      repository.getMonthlyUsage(month: UaeCalendar.monthKey(clock.now()));
}
