import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConnectivity extends Mock implements Connectivity {}

/// Answers each internet check with the next completer in [checks].
class _TestService extends ConnectivityService {
  final List<Completer<bool>> checks = [];

  _TestService(super.connectivity);

  @override
  Future<bool> canReachInternet() {
    checks.add(Completer<bool>());
    return checks.last.future;
  }
}

void main() {
  late _MockConnectivity connectivity;
  late StreamController<List<ConnectivityResult>> changes;
  late _TestService service;

  setUp(() {
    connectivity = _MockConnectivity();
    changes = StreamController.broadcast(sync: true);
    when(() => connectivity.onConnectivityChanged).thenAnswer((_) => changes.stream);
    when(() => connectivity.checkConnectivity()).thenAnswer((_) async => [ConnectivityResult.mobile]);
    service = _TestService(connectivity);
  });

  // testWidgets gives a fake clock, so the retry delay takes no real time.
  testWidgets('launch does not wait for the check and starts online', (tester) async {
    await service.start();
    await tester.pump();
    expect(service.checks.single.isCompleted, isFalse);
    expect(service.isOnline, isTrue);
  });

  testWidgets('a failed check is retried and the app comes back online', (tester) async {
    await service.start();
    await tester.pump();
    service.checks[0].complete(false);
    await tester.pump();
    expect(service.isOnline, isFalse);

    await tester.pump(ConnectivityService.retryDelay);
    await tester.pump();
    service.checks[1].complete(true);
    await tester.pump();
    expect(service.isOnline, isTrue);

    await tester.pump(ConnectivityService.retryDelay * 3);
    expect(service.checks, hasLength(2), reason: 'no more checks once online');
  });

  testWidgets('no network at all is offline and is not retried', (tester) async {
    when(() => connectivity.checkConnectivity()).thenAnswer((_) async => [ConnectivityResult.none]);
    await service.start();
    await tester.pump();
    expect(service.isOnline, isFalse);
    await tester.pump(ConnectivityService.retryDelay * 3);
    expect(service.checks, isEmpty);
  });

  testWidgets('a slow old check does not overwrite a newer one', (tester) async {
    await service.start();
    await tester.pump();
    changes.add([ConnectivityResult.wifi]);
    await tester.pump();
    service.checks[1].complete(true);
    await tester.pump();
    service.checks[0].complete(false);
    await tester.pump();
    expect(service.isOnline, isTrue);
  });
}
