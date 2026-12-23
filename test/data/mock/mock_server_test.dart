import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/data/mock/mock_server.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late MockServer server;

  MockResponse get(String path, [Map<String, dynamic> query = const {}]) =>
      server.handle(MockRequest(method: 'GET', path: path, query: query));

  MockResponse post(String path, Map<String, dynamic> body, {String? key}) => server.handle(
    MockRequest(method: 'POST', path: path, body: body, headers: {'Idempotency-Key': ?key}),
  );

  String? code(MockResponse r) => ((r.body as Map?)?['error'] as Map?)?['code'] as String?;

  setUp(() {
    server = MockServer(FakeClock())..reset(MockScenario.defaultScenario);
  });

  group('seed data', () {
    test('matches the design: 4 beneficiaries, AED 1,140 used, balance 1,250', () {
      final user = get('/user').body as Map;
      expect(user['balance'], 1250);
      expect(user['isVerified'], isFalse);

      final bens = get('/beneficiaries').body as Map;
      final used = {for (final b in bens['items'] as List) (b as Map)['nickname']: b['monthlyUsed']};
      expect(used, {'Mom': 420, 'Sara': 120, 'Ali': 500, 'Work line': 100});

      final usage = get('/topup/usage', {'month': '2026-12'}).body as Map;
      expect(usage['totalUsed'], 1140);
      expect(usage['perBeneficiaryLimit'], 500);
    });

    test('about 240 history items, paginated', () {
      final first = get('/topups', {'page': '1', 'pageSize': '20'}).body as Map;
      expect(first['totalItems'], inInclusiveRange(220, 260));
      expect((first['items'] as List).length, 20);
      expect(first['hasMore'], isTrue);
      final statuses = <String>{};
      for (var page = 1; page <= 13; page++) {
        for (final item in (get('/topups', {'page': '$page', 'pageSize': '20'}).body as Map)['items'] as List) {
          statuses.add((item as Map)['status'] as String);
        }
      }
      expect(statuses, containsAll(['SUCCESS', 'FAILED']));
    });

    test('totalLimitReached counts removed beneficiaries (A7)', () {
      server.reset(MockScenario.totalLimitReached);
      expect((get('/topup/usage', {'month': '2026-12'}).body as Map)['totalUsed'], 3000);
    });
  });

  group('beneficiaries', () {
    test('rejects bad nickname, bad phone and duplicates', () {
      expect(code(post('/beneficiaries', {'nickname': ' ', 'phoneNumber': '0507654321'})), 'INVALID_NICKNAME');
      expect(code(post('/beneficiaries', {'nickname': 'a' * 21, 'phoneNumber': '0507654321'})), 'INVALID_NICKNAME');
      expect(code(post('/beneficiaries', {'nickname': 'Shop', 'phoneNumber': '042123456'})), 'INVALID_PHONE_NUMBER');
      final dup = post('/beneficiaries', {'nickname': 'Sara 2', 'phoneNumber': '+971559876543'});
      expect(dup.statusCode, 409);
      expect(code(dup), 'DUPLICATE_BENEFICIARY');
    });

    test('adding the 6th fails; removing one then adding passes (R2, A7)', () {
      final fifth = post('/beneficiaries', {'nickname': 'Grandma', 'phoneNumber': '0507654321'});
      expect(fifth.statusCode, 201);
      expect((fifth.body as Map)['phoneNumber'], '+971507654321');

      final sixth = post('/beneficiaries', {'nickname': 'Uncle', 'phoneNumber': '0581234567'});
      expect(sixth.statusCode, 422);
      expect(code(sixth), 'MAX_BENEFICIARIES_REACHED');

      expect(server.handle(const MockRequest(method: 'DELETE', path: '/beneficiaries/ben_002')).statusCode, 204);
      expect(post('/beneficiaries', {'nickname': 'Uncle', 'phoneNumber': '0581234567'}).statusCode, 201);

      // Sara's usage still counts in the total.
      expect((get('/topup/usage', {'month': '2026-12'}).body as Map)['totalUsed'], 1140);
    });

    test('PATCH renames and DELETE of an unknown id is 404', () {
      final renamed = server.handle(const MockRequest(method: 'PATCH', path: '/beneficiaries/ben_001', body: {'nickname': 'Mother'}));
      expect((renamed.body as Map)['nickname'], 'Mother');
      expect(server.handle(const MockRequest(method: 'DELETE', path: '/beneficiaries/nope')).statusCode, 404);
    });
  });

  group('POST /topups', () {
    test('success deducts amount + fee and adds usage', () {
      final r = post('/topups', {'beneficiaryId': 'ben_002', 'amount': 50}, key: 'k1');
      expect(r.statusCode, 201);
      final body = r.body as Map;
      expect(body['total'], 53);
      expect(body['balanceAfter'], 1197);
      expect(body['reference'], startsWith('TU-20261221-'));
      expect((get('/user').body as Map)['balance'], 1197);
      expect((get('/topup/usage').body as Map)['totalUsed'], 1190);
    });

    test('same idempotency key never charges twice', () {
      final first = post('/topups', {'beneficiaryId': 'ben_002', 'amount': 50}, key: 'same');
      final second = post('/topups', {'beneficiaryId': 'ben_002', 'amount': 50}, key: 'same');
      expect((second.body as Map)['id'], (first.body as Map)['id']);
      expect((get('/user').body as Map)['balance'], 1197);
    });

    test('checks rules in order: amount, beneficiary, balance, per beneficiary, total', () {
      expect(code(post('/topups', {'beneficiaryId': 'nope', 'amount': 15})), 'INVALID_AMOUNT');
      expect(code(post('/topups', {'beneficiaryId': 'nope', 'amount': 50})), 'BENEFICIARY_NOT_FOUND');
      final perBeneficiary = post('/topups', {'beneficiaryId': 'ben_001', 'amount': 100});
      expect(code(perBeneficiary), 'BENEFICIARY_MONTHLY_LIMIT_EXCEEDED');
      expect((((perBeneficiary.body as Map)['error'] as Map)['details'] as Map)['remaining'], 80);

      server.reset(MockScenario.lowBalance);
      // Ali is at his cap too, but the balance is checked first.
      expect(code(post('/topups', {'beneficiaryId': 'ben_003', 'amount': 50})), 'INSUFFICIENT_BALANCE');

      server.reset(MockScenario.totalLimitReached);
      expect(code(post('/topups', {'beneficiaryId': 'ben_002', 'amount': 5})), 'TOTAL_MONTHLY_LIMIT_EXCEEDED');
    });

    test('verified users get AED 1,000 per beneficiary (R7)', () {
      server.reset(MockScenario.verified);
      expect(post('/topups', {'beneficiaryId': 'ben_003', 'amount': 100}).statusCode, 201);
    });
  });

  test('empty scenario has no beneficiaries and no history', () {
    server.reset(MockScenario.empty);
    expect((get('/beneficiaries').body as Map)['items'], isEmpty);
    expect((get('/topups').body as Map)['totalItems'], 0);
  });
}
