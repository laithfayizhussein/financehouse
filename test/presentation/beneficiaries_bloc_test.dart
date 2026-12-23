import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/shared_blocs/load_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';

void main() {
  late MockGetBeneficiaries get;
  late MockUpdateNickname update;
  late MockRemoveBeneficiary remove;
  late MockWatchTopUps watch;
  late StreamController<TopUpTransactionResponse> topUps;

  final mom = beneficiary('ben_001', name: 'Mom', used: 420);
  final sara = beneficiary('ben_002', name: 'Sara', used: 120);
  final four = [mom, sara, beneficiary('ben_003'), beneficiary('ben_004')];

  BeneficiariesBloc build() =>
      BeneficiariesBloc(getBeneficiaries: get, updateNickname: update, removeBeneficiary: remove, watchTopUps: watch);

  setUp(() {
    get = MockGetBeneficiaries();
    update = MockUpdateNickname();
    remove = MockRemoveBeneficiary();
    watch = MockWatchTopUps();
    topUps = StreamController.broadcast();
    when(() => watch()).thenAnswer((_) => topUps.stream);
  });

  tearDown(() => topUps.close());

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'loads beneficiaries; canAddMore with 4 of 5',
    setUp: () => when(() => get()).thenAnswer((_) async => Success(data: BeneficiariesResponse(items: four))),
    build: build,
    act: (b) => b.add(const LoadBeneficiariesEvent()),
    expect: () => [
      isA<BeneficiariesState>().having((s) => s.status, 'status', LoadStatus.loading),
      isA<BeneficiariesState>()
          .having((s) => s.items.length, 'items', 4)
          .having((s) => s.canAddMore, 'canAddMore', true)
          .having((s) => s.slotsLeft, 'slotsLeft', 1),
    ],
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'at 5 of 5 canAddMore is false',
    setUp: () => when(() => get()).thenAnswer(
      (_) async => Success(data: BeneficiariesResponse(items: [...four, beneficiary('ben_005')])),
    ),
    build: build,
    act: (b) => b.add(const LoadBeneficiariesEvent()),
    verify: (b) => expect(b.state.canAddMore, isFalse),
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'first load failure with no data is a failure state',
    setUp: () => when(() => get()).thenAnswer((_) async => const Error(failure: NetworkFailure())),
    build: build,
    act: (b) => b.add(const LoadBeneficiariesEvent()),
    verify: (b) {
      expect(b.state.status, LoadStatus.failure);
      expect(b.state.failure, const NetworkFailure());
    },
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'keeps cached data and reports when it was saved',
    setUp: () => when(() => get()).thenAnswer((_) async => Success(data: BeneficiariesResponse(items: four), cachedAt: kNow)),
    build: build,
    act: (b) => b.add(const LoadBeneficiariesEvent()),
    verify: (b) => expect(b.state.cachedAt, kNow),
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'remove frees a slot',
    setUp: () => when(() => remove(id: 'ben_002')).thenAnswer((_) async => const Success<void>(data: null)),
    build: build,
    seed: () => BeneficiariesState(status: LoadStatus.success, items: [...four, beneficiary('ben_005')]),
    act: (b) => b.add(const RemoveBeneficiaryEvent('ben_002')),
    verify: (b) {
      expect(b.state.items.map((e) => e.id), isNot(contains('ben_002')));
      expect(b.state.canAddMore, isTrue);
      expect(b.state.action.status, ActionStatus.success);
    },
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'edit nickname updates the item; failure is reported',
    setUp: () {
      when(() => update(id: 'ben_001', nickname: 'Mother')).thenAnswer((_) async => Success(data: mom.copyWith(nickname: 'Mother')));
      when(() => update(id: 'ben_002', nickname: 'x')).thenAnswer((_) async => const Error(failure: NetworkFailure()));
    },
    build: build,
    seed: () => BeneficiariesState(status: LoadStatus.success, items: four),
    act: (b) async {
      b.add(const UpdateBeneficiaryNicknameEvent(id: 'ben_001', nickname: 'Mother'));
      await Future<void>.delayed(Duration.zero);
      b.add(const UpdateBeneficiaryNicknameEvent(id: 'ben_002', nickname: 'x'));
    },
    verify: (b) {
      expect(b.byIdName('ben_001'), 'Mother');
      expect(b.state.action, const BeneficiaryAction(BeneficiaryActionType.edit, ActionStatus.failure, NetworkFailure()));
    },
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'reloads after a completed top-up',
    setUp: () => when(() => get()).thenAnswer((_) async => Success(data: BeneficiariesResponse(items: four))),
    build: build,
    act: (_) => topUps.add(transaction()),
    wait: const Duration(milliseconds: 10),
    verify: (_) => verify(() => get()).called(1),
  );
}

extension on BeneficiariesBloc {
  String? byIdName(String id) => state.byId(id)?.nickname;
}
