import 'package:bloc_test/bloc_test.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/presentation/screens/add_beneficiary/cubit/add_beneficiary_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fixtures.dart';
import '../helpers/mocks.dart';

void main() {
  late MockAddBeneficiary add;
  final sara = beneficiary('ben_002', name: 'Sara', phone: '+971559876543');

  setUp(() => add = MockAddBeneficiary());

  AddBeneficiaryCubit build({int count = 4}) => AddBeneficiaryCubit(
    active: [sara, for (var i = 1; i < count; i++) beneficiary('b$i')],
    maxActive: 5,
    addBeneficiary: add,
  );

  test('counter counts while typing and Save waits for valid input', () {
    final cubit = build();
    cubit.nicknameChanged('Grandma');
    expect(cubit.state.nicknameLength, 7);
    expect(cubit.state.isValid, isFalse);
    cubit.phoneChanged('50 765 4321');
    expect(cubit.state.isValid, isTrue);
    expect(cubit.state.slotsLeft, 1);
  });

  test('21 characters makes the form invalid', () {
    final cubit = build()
      ..nicknameChanged("My brother's work phone")
      ..phoneChanged('507654321');
    expect(cubit.state.isNicknameTooLong, isTrue);
    expect(cubit.state.isValid, isFalse);
  });

  test('a duplicate number names the existing beneficiary', () {
    final cubit = build()
      ..nicknameChanged('Sara 2')
      ..phoneChanged('055 987 6543');
    expect(cubit.state.duplicateOf, sara);
    expect(cubit.state.isValid, isFalse);
  });

  blocTest<AddBeneficiaryCubit, AddBeneficiaryState>(
    'shows field errors only after the 300 ms debounce',
    build: build,
    act: (c) => c.phoneChanged('42 123'),
    wait: const Duration(milliseconds: 350),
    verify: (c) => expect(c.state.showPhoneError, isTrue),
  );

  blocTest<AddBeneficiaryCubit, AddBeneficiaryState>(
    'submit success exposes the created beneficiary',
    setUp: () => when(
      () => add(nickname: 'Grandma', phoneNumber: '507654321', active: any(named: 'active'), maxActive: 5),
    ).thenAnswer((_) async => Success(data: beneficiary('ben_9', name: 'Grandma'))),
    build: build,
    act: (c) async {
      c
        ..nicknameChanged('Grandma')
        ..phoneChanged('507654321');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.status, AddBeneficiaryStatus.success);
      expect(c.state.created?.nickname, 'Grandma');
    },
  );

  blocTest<AddBeneficiaryCubit, AddBeneficiaryState>(
    'server rejection is shown and the form stays editable',
    setUp: () => when(
      () => add(nickname: any(named: 'nickname'), phoneNumber: any(named: 'phoneNumber'), active: any(named: 'active'), maxActive: 5),
    ).thenAnswer((_) async => const Error(failure: LimitFailure(LimitType.maxBeneficiaries))),
    build: build,
    act: (c) async {
      c
        ..nicknameChanged('Grandma')
        ..phoneChanged('507654321');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.status, AddBeneficiaryStatus.idle);
      expect(c.state.submitFailure, const LimitFailure(LimitType.maxBeneficiaries));
    },
  );
}
