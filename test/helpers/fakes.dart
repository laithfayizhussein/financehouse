import 'package:financehouse/domain/utils/uae_calendar.dart';

import 'fixtures.dart';

class FakeClock extends AppClock {
  DateTime current;

  FakeClock([DateTime? now]) : current = now ?? kNow;

  @override
  DateTime now() => current;
}
