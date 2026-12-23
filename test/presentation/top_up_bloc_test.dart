import 'package:bloc_test/bloc_test.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';

void main() {
  late MockSubmitTopUp submit;
  late int keyCounter;

  final mom = beneficiary('ben_001', name: 'Mom', used: 420);

  setUpAll(registerFallbacks);

  setUp(() {
    submit = MockSubmitTopUp();
    keyCounter = 0;
  });

  TopUpBloc build() => TopUpBloc(submitTopUp: submit, idempotencyKeyGenerator: () => 'key-${++keyCounter}');

  TopUpStarted started({num balance = 1250, num total = 1140, bool verified = false, num used = 420}) {
    final b = beneficiary('ben_001', name: 'Mom', used: used);
    return TopUpStarted(
      inputs: inputs(balance: balance, total: total, verified: verified, beneficiaries: [b]),
      beneficiary: b,
    );
  }

  /// Submits, waits for the answer, then tries again.
  Future<void> submitTwice(TopUpBloc b) async {
    b
      ..add(started())
      ..add(TopUpAmountSelected(aed(50)))
      ..add(const TopUpSubmitted());
    await b.stream.firstWhere((s) => s is TopUpFailedState);
    await Future<void>.delayed(Duration.zero);
    b
      ..add(const TopUpFailureDismissed())
      ..add(const TopUpSubmitted());
  }

  List<Object?> sentKeys() => verify(
    () => submit(
      beneficiaryId: any(named: 'beneficiaryId'),
      amount: any(named: 'amount'),
      idempotencyKey: captureAny(named: 'idempotencyKey'),
    ),
  ).captured;

  group('amount availability', () {
    blocTest<TopUpBloc, TopUpState>(
      'Mom used 420 of 500: AED 100 is disabled as over limit',
      build: build,
      act: (b) => b.add(started()),
      verify: (b) {
        final disabled = b.options.where((o) => !o.isEnabled).toList();
        expect(disabled.map((o) => o.amount), [aed(100)]);
        expect(disabled.single.blockedBy, AmountBlockReason.beneficiaryLimit);
        expect(b.limits?.remainingForBeneficiary, aed(80));
      },
    );

    blocTest<TopUpBloc, TopUpState>(
      'balance 25: amounts above 20 are disabled for low balance',
      build: build,
      act: (b) => b.add(started(balance: 25, used: 0, total: 0)),
      verify: (b) {
        expect(b.options.where((o) => o.isEnabled).map((o) => o.amount), [aed(5), aed(10), aed(20)]);
        expect(b.options.last.blockedBy, AmountBlockReason.insufficientBalance);
      },
    );

    blocTest<TopUpBloc, TopUpState>(
      'total 3,000 reached: everything disabled and flagged',
      build: build,
      act: (b) => b.add(started(total: 3000, used: 0)),
      verify: (b) {
        expect(b.limits?.isTotalCapReached, isTrue);
        expect(b.options.every((o) => o.blockedBy == AmountBlockReason.totalLimit), isTrue);
      },
    );

    blocTest<TopUpBloc, TopUpState>(
      'tapping a disabled amount explains why and selects nothing',
      build: build,
      act: (b) => b
        ..add(started(balance: 25, used: 0, total: 0))
        ..add(TopUpAmountSelected(aed(30))),
      verify: (b) {
        expect(b.selectedAmount, isNull);
        expect(b.attempted, AmountOption(aed(30), blockedBy: AmountBlockReason.insufficientBalance));
        expect(b.canContinue, isFalse);
      },
    );
  });

  blocTest<TopUpBloc, TopUpState>(
    'select amount → summary with AED 3 fee',
    build: build,
    act: (b) => b
      ..add(started())
      ..add(TopUpAmountSelected(aed(50))),
    verify: (b) {
      expect(b.selectedAmount, aed(50));
      expect(b.summary?.total, aed(53));
      expect(b.summary?.balanceAfter, aed(1197));
      expect(b.summary?.remainingForBeneficiaryAfter, aed(30));
      expect(b.summary?.remainingTotalAfter, aed(1810));
      expect(b.canContinue, isTrue);
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'submit success sends the idempotency key',
    setUp: () => when(() => submit(beneficiaryId: any(named: 'beneficiaryId'), amount: any(named: 'amount'), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => Success(data: transaction())),
    build: build,
    act: (b) => b
      ..add(started())
      ..add(TopUpAmountSelected(aed(50)))
      ..add(const TopUpSubmitted()),
    skip: 2,
    expect: () => [
      isA<TopUpProcessingState>(),
      isA<TopUpSucceedState>(),
    ],
    verify: (b) {
      expect(b.submitStatus, SubmitStatus.success);
      expect(b.transaction, transaction());
      verify(() => submit(beneficiaryId: 'ben_001', amount: aed(50), idempotencyKey: 'key-2')).called(1);
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'double submit is ignored while processing',
    setUp: () => when(() => submit(beneficiaryId: any(named: 'beneficiaryId'), amount: any(named: 'amount'), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return Success(data: transaction());
        }),
    build: build,
    act: (b) => b
      ..add(started())
      ..add(TopUpAmountSelected(aed(50)))
      ..add(const TopUpSubmitted())
      ..add(const TopUpSubmitted()),
    wait: const Duration(milliseconds: 50),
    verify: (_) => verify(() => submit(beneficiaryId: any(named: 'beneficiaryId'), amount: any(named: 'amount'), idempotencyKey: any(named: 'idempotencyKey'))).called(1),
  );

  blocTest<TopUpBloc, TopUpState>(
    'network failure keeps the key so a retry cannot charge twice',
    setUp: () => when(() => submit(beneficiaryId: any(named: 'beneficiaryId'), amount: any(named: 'amount'), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => const Error(failure: NetworkFailure())),
    build: build,
    act: submitTwice,
    verify: (b) {
      expect(b.submitStatus, SubmitStatus.failure);
      expect(b.failure, const NetworkFailure());
      expect(sentKeys(), ['key-2', 'key-2']);
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'a rejected top-up gets a fresh key',
    setUp: () => when(() => submit(beneficiaryId: any(named: 'beneficiaryId'), amount: any(named: 'amount'), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => const Error(failure: LimitFailure(LimitType.beneficiaryMonthly))),
    build: build,
    act: submitTwice,
    verify: (b) {
      expect(b.failure, const LimitFailure(LimitType.beneficiaryMonthly));
      expect(sentKeys(), ['key-2', 'key-3']);
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'a balance refresh after a failure keeps the failure on screen',
    setUp: () => when(() => submit(beneficiaryId: any(named: 'beneficiaryId'), amount: any(named: 'amount'), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => const Error(failure: NetworkFailure())),
    build: build,
    act: (b) async {
      b
        ..add(started())
        ..add(TopUpAmountSelected(aed(50)))
        ..add(const TopUpSubmitted());
      await b.stream.firstWhere((s) => s is TopUpFailedState);
      b.add(TopUpInputsUpdated(inputs(beneficiaries: [mom])));
    },
    verify: (b) {
      expect(b.state, isA<TopUpUpdatedState>());
      expect(b.submitStatus, SubmitStatus.failure);
      expect(b.failure, const NetworkFailure());
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'new usage from elsewhere drops a selection that is no longer allowed',
    build: build,
    act: (b) => b
      ..add(started())
      ..add(TopUpAmountSelected(aed(75)))
      ..add(TopUpInputsUpdated(inputs(beneficiaries: [mom.copyWith(monthlyUsed: aed(450))]))),
    verify: (b) {
      expect(b.selectedAmount, isNull);
      expect(b.limits?.remainingForBeneficiary, aed(50));
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'verified user: cap is 1,000 so 100 is allowed after 420',
    build: build,
    act: (b) => b.add(started(verified: true)),
    verify: (b) => expect(b.options.every((o) => o.isEnabled), isTrue),
  );
}
