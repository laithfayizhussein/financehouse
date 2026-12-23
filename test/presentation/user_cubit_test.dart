import 'dart:async';

import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';

void main() {
  late MockGetUser getUser;
  late AppSession session;
  late StreamController<TopUpTransactionResponse> topUps;
  late UserCubit cubit;
  late MockWatchTopUps watch;

  UserCubit build() => UserCubit(getUser: getUser, watchTopUps: watch, session: session);

  setUp(() {
    getUser = MockGetUser();
    session = AppSession();
    topUps = StreamController.broadcast(sync: true);
    watch = MockWatchTopUps();
    when(() => watch()).thenAnswer((_) => topUps.stream);
    cubit = build();
  });

  tearDown(() => cubit.close());

  test('load saves the user in the session', () async {
    when(() => getUser()).thenAnswer((_) async => Success(data: user()));
    await cubit.load();
    expect(session.user, user());
    expect(cubit.state.status, LoadStatus.success);
  });

  test('a failed first load leaves the session empty', () async {
    when(() => getUser()).thenAnswer((_) async => const Error(failure: NetworkFailure()));
    await cubit.load();
    expect(session.user, isNull);
    expect(cubit.state.status, LoadStatus.failure);
  });

  test('a failed refresh keeps the current user', () async {
    session.user = user();
    when(() => getUser()).thenAnswer((_) async => const Error(failure: NetworkFailure()));
    await cubit.load();
    expect(session.user, user());
    expect(cubit.state.status, LoadStatus.success);
  });

  testWidgets('a top-up updates the balance in the session and on screen', (tester) async {
    // Built here so its events run on the widget test's fake clock.
    final cubit = build();
    addTearDown(cubit.close);
    session.user = user();
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: Builder(
          builder: (context) {
            final balance = context.select((UserCubit _) => session.user?.balance);
            return Text('$balance', textDirection: TextDirection.ltr);
          },
        ),
      ),
    );
    expect(find.text('AED 1250'), findsOneWidget);

    topUps.add(transaction(amount: 10, balanceAfter: 1237));
    // One pump delivers the cubit's state, the next draws the frame.
    await tester.pump();
    await tester.pump();

    expect(session.user!.balance, aed(1237));
    expect(find.text('AED 1237'), findsOneWidget);
  });

  testWidgets('a widget that reads only the session is not rebuilt', (tester) async {
    // Built here so its events run on the widget test's fake clock.
    final cubit = build();
    addTearDown(cubit.close);
    session.user = user();
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: Builder(builder: (_) => Text('${session.user?.balance}', textDirection: TextDirection.ltr)),
      ),
    );

    topUps.add(transaction(amount: 10, balanceAfter: 1237));
    await tester.pump();
    await tester.pump();

    expect(session.user!.balance, aed(1237));
    expect(find.text('AED 1250'), findsOneWidget);
  });
}
