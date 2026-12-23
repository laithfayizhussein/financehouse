import 'dart:math';

import 'package:financehouse/data/mock/mock_database.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/domain/rules/monthly_usage_calculator.dart';
import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:financehouse/domain/rules/phone_number_validator.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:injectable/injectable.dart';

class MockRequest {
  final String method;

  /// Path relative to the API base, e.g. `/beneficiaries/ben_001`.
  final String path;
  final Map<String, dynamic> query;
  final Object? body;
  final Map<String, dynamic> headers;

  const MockRequest({
    required this.method,
    required this.path,
    this.query = const {},
    this.body,
    this.headers = const {},
  });
}

class MockResponse {
  final int statusCode;
  final Object? body;

  const MockResponse(this.statusCode, [this.body]);

  bool get isError => statusCode >= 400;
}

/// In-memory fake of the top-up backend.
///
/// It enforces the same business rules as the app, on its own, so the error
/// responses from the spec can be seen. State lives while the app runs.
@lazySingleton
class MockServer {
  static const int _maxActive = 5;
  static const int _perBeneficiaryUnverified = 50000;
  static const int _perBeneficiaryVerified = 100000;
  static const int _totalMonthly = 300000;
  static const List<int> _amountsAed = MockSeed.amountsAed;

  final AppClock _clock;
  MockServer(this._clock);

  late MockDatabase _db;
  MockScenario _scenario = MockScenario.defaultScenario;
  final Map<String, MockResponse> _idempotent = {};

  MockScenario get scenario => _scenario;

  void reset(MockScenario scenario) {
    _scenario = scenario;
    _db = MockSeed.build(scenario, _clock.now());
    _idempotent.clear();
  }

  MockResponse handle(MockRequest request) {
    final segments = request.path.split('/').where((s) => s.isNotEmpty).toList();
    final route = '${request.method.toUpperCase()} /${segments.join('/')}';
    final id = segments.length > 1 ? segments[1] : null;

    return switch (request.method.toUpperCase()) {
      'GET' when route == 'GET /user' => _getUser(),
      'GET' when route == 'GET /beneficiaries' => _getBeneficiaries(),
      'POST' when route == 'POST /beneficiaries' => _addBeneficiary(_map(request.body)),
      'PATCH' when segments.length == 2 && segments[0] == 'beneficiaries' => _updateBeneficiary(
        id!,
        _map(request.body),
      ),
      'DELETE' when segments.length == 2 && segments[0] == 'beneficiaries' => _removeBeneficiary(id!),
      'GET' when route == 'GET /topup/options' => _getOptions(),
      'GET' when route == 'GET /topup/usage' => _getUsage(request.query['month'] as String?),
      'POST' when route == 'POST /topups' => _submitTopUp(request),
      'GET' when route == 'GET /topups' => _getHistory(request.query),
      _ => _error(404, 'NOT_FOUND', 'No route for $route'),
    };
  }

  // ################# USER ################//

  MockResponse _getUser() => MockResponse(200, _userJson());

  Map<String, dynamic> _userJson() => {
    'id': _db.user.id,
    'fullName': _db.user.fullName,
    'phoneNumber': _db.user.phoneNumber,
    'isVerified': _db.user.isVerified,
    'balance': Money.fils(_db.user.balanceFils).aed,
    'currency': 'AED',
  };

  // ################# BENEFICIARIES ################//

  Iterable<MockBeneficiary> get _active => _db.beneficiaries.where((b) => b.isActive);

  MockBeneficiary? _findActive(String id) {
    for (final b in _active) {
      if (b.id == id) return b;
    }
    return null;
  }

  MockResponse _getBeneficiaries() =>
      MockResponse(200, {'items': _active.map(_beneficiaryJson).toList(), 'maxActive': _maxActive});

  MockResponse _addBeneficiary(Map<String, dynamic> body) {
    final nickname = (body['nickname'] as String?) ?? '';
    if (!NicknameValidator.isValid(nickname)) {
      return _error(400, 'INVALID_NICKNAME', 'Nickname is required and must be at most 20 characters.');
    }
    final phone = PhoneNumberValidator.normalize((body['phoneNumber'] as String?) ?? '');
    if (phone == null) {
      return _error(400, 'INVALID_PHONE_NUMBER', 'Enter a valid UAE mobile number.');
    }
    if (_active.any((b) => b.phoneNumber == phone)) {
      return _error(409, 'DUPLICATE_BENEFICIARY', 'This number is already a beneficiary.');
    }
    if (_active.length >= _maxActive) {
      return _error(422, 'MAX_BENEFICIARIES_REACHED', 'You can have up to 5 active beneficiaries.');
    }
    final beneficiary = MockBeneficiary(
      id: 'ben_${_clock.now().microsecondsSinceEpoch}',
      nickname: nickname.trim(),
      phoneNumber: phone,
      isActive: true,
      createdAt: _clock.now(),
    );
    _db.beneficiaries.add(beneficiary);
    return MockResponse(201, _beneficiaryJson(beneficiary));
  }

  MockResponse _updateBeneficiary(String id, Map<String, dynamic> body) {
    final beneficiary = _findActive(id);
    if (beneficiary == null) return _notFound();
    final nickname = (body['nickname'] as String?) ?? '';
    if (!NicknameValidator.isValid(nickname)) {
      return _error(400, 'INVALID_NICKNAME', 'Nickname is required and must be at most 20 characters.');
    }
    beneficiary.nickname = nickname.trim();
    return MockResponse(200, _beneficiaryJson(beneficiary));
  }

  MockResponse _removeBeneficiary(String id) {
    final beneficiary = _findActive(id);
    if (beneficiary == null) return _notFound();
    beneficiary.isActive = false; // A7: soft delete, usage still counts.
    return const MockResponse(204);
  }

  Map<String, dynamic> _beneficiaryJson(MockBeneficiary b) => {
    'id': b.id,
    'nickname': b.nickname,
    'phoneNumber': b.phoneNumber,
    'isActive': b.isActive,
    'createdAt': _iso(b.createdAt),
    'monthlyUsed': Money.fils(_usedBy(b.id)).aed,
  };

  // ################# TOP-UP ################//

  MockResponse _getOptions() => const MockResponse(200, {
    'currency': 'AED',
    'amounts': _amountsAed,
    'fee': MockSeed.feeFils ~/ 100,
    'limits': {
      'perBeneficiaryMonthlyUnverified': _perBeneficiaryUnverified ~/ 100,
      'perBeneficiaryMonthlyVerified': _perBeneficiaryVerified ~/ 100,
      'totalMonthly': _totalMonthly ~/ 100,
      'maxActiveBeneficiaries': _maxActive,
    },
  });

  MockResponse _getUsage(String? month) {
    final now = _clock.now();
    final current = UaeCalendar.monthKey(now);
    final key = month ?? current;
    // Usage for another month is counted the same way, against that month.
    final entries = _usageEntries.where((e) => UaeCalendar.monthKey(e.createdAt) == key).toList();
    final reference = entries.isEmpty ? now : entries.first.createdAt;
    return MockResponse(200, {
      'month': key,
      'totalUsed': MonthlyUsageCalculator.usedInTotal(entries, now: reference).aed,
      'totalLimit': _totalMonthly ~/ 100,
      'perBeneficiaryLimit': _perBeneficiaryCap ~/ 100,
      'byBeneficiary': [
        for (final b in _active)
          {'beneficiaryId': b.id, 'used': MonthlyUsageCalculator.usedForBeneficiary(entries, b.id, now: reference).aed},
      ],
    });
  }

  MockResponse _submitTopUp(MockRequest request) {
    final key = request.headers['Idempotency-Key']?.toString() ?? request.headers['idempotency-key']?.toString();
    if (key != null && _idempotent.containsKey(key)) return _idempotent[key]!;

    final response = _processTopUp(_map(request.body));
    if (key != null) _idempotent[key] = response;
    return response;
  }

  /// Checks in the agreed order: amount → beneficiary → balance (R1) →
  /// per-beneficiary (R6/R7) → total (R8).
  MockResponse _processTopUp(Map<String, dynamic> body) {
    final amountAed = body['amount'];
    if (amountAed is! num || !_amountsAed.contains(amountAed)) {
      return _error(400, 'INVALID_AMOUNT', 'Choose one of the available amounts.');
    }
    final amount = Money.aed(amountAed).fils;
    final beneficiary = _findActive((body['beneficiaryId'] as String?) ?? '');
    if (beneficiary == null) return _notFound();

    final total = amount + MockSeed.feeFils;
    if (total > _db.user.balanceFils) {
      return _error(
        422,
        'INSUFFICIENT_BALANCE',
        'Your balance is not enough for this top-up.',
        remaining: _db.user.balanceFils,
      );
    }
    final leftForBeneficiary = _perBeneficiaryCap - _usedBy(beneficiary.id);
    if (amount > leftForBeneficiary) {
      return _error(
        422,
        'BENEFICIARY_MONTHLY_LIMIT_EXCEEDED',
        'Monthly limit for this beneficiary has been reached.',
        remaining: max(0, leftForBeneficiary),
      );
    }
    final leftTotal = _totalMonthly - _usedTotal;
    if (amount > leftTotal) {
      return _error(
        422,
        'TOTAL_MONTHLY_LIMIT_EXCEEDED',
        'Monthly limit for all beneficiaries has been reached.',
        remaining: max(0, leftTotal),
      );
    }

    _db.user.balanceFils -= total;
    _db.sequence++;
    final now = _clock.now();
    final transaction = MockTransaction(
      id: 'txn_${_db.sequence.toString().padLeft(4, '0')}',
      reference: MockReference.build(now, _db.sequence),
      beneficiaryId: beneficiary.id,
      amountFils: amount,
      feeFils: MockSeed.feeFils,
      isSuccessful: true,
      createdAt: now,
    );
    _db.transactions.insert(0, transaction);
    return MockResponse(201, {..._transactionJson(transaction), 'balanceAfter': Money.fils(_db.user.balanceFils).aed});
  }

  MockResponse _getHistory(Map<String, dynamic> query) {
    final page = max(1, int.tryParse('${query['page'] ?? 1}') ?? 1);
    final pageSize = (int.tryParse('${query['pageSize'] ?? 20}') ?? 20).clamp(1, 100);
    final month = query['month'] as String?;
    final filtered = month == null
        ? _db.transactions
        : _db.transactions.where((t) => UaeCalendar.monthKey(t.createdAt) == month).toList();
    final start = (page - 1) * pageSize;
    final items = filtered.skip(start).take(pageSize).map(_transactionJson).toList();
    return MockResponse(200, {
      'items': items,
      'page': page,
      'pageSize': pageSize,
      'totalItems': filtered.length,
      'hasMore': start + items.length < filtered.length,
    });
  }

  Map<String, dynamic> _transactionJson(MockTransaction t) {
    final beneficiary = _db.beneficiaries.where((b) => b.id == t.beneficiaryId).firstOrNull;
    return {
      'id': t.id,
      'reference': t.reference,
      'beneficiaryId': t.beneficiaryId,
      'beneficiaryNickname': beneficiary?.nickname,
      'phoneNumber': beneficiary?.phoneNumber,
      'amount': Money.fils(t.amountFils).aed,
      'fee': Money.fils(t.feeFils).aed,
      'total': Money.fils(t.amountFils + t.feeFils).aed,
      'status': t.isSuccessful ? 'SUCCESS' : 'FAILED',
      'createdAt': _iso(t.createdAt),
    };
  }

  // ################# HELPERS ################//

  int get _perBeneficiaryCap => _db.user.isVerified ? _perBeneficiaryVerified : _perBeneficiaryUnverified;

  Iterable<UsageEntry> get _usageEntries => _db.transactions.map(
    (t) => UsageEntry(
      beneficiaryId: t.beneficiaryId,
      amount: Money.fils(t.amountFils),
      createdAt: t.createdAt,
      isSuccessful: t.isSuccessful,
    ),
  );

  int _usedBy(String id) => MonthlyUsageCalculator.usedForBeneficiary(_usageEntries, id, now: _clock.now()).fils;

  int get _usedTotal => MonthlyUsageCalculator.usedInTotal(_usageEntries, now: _clock.now()).fils;

  /// ISO-8601 with the UAE offset, e.g. `2026-12-21T12:42:00+04:00`.
  String _iso(DateTime instant) {
    final uae = UaeCalendar.toUae(instant);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${uae.year}-${two(uae.month)}-${two(uae.day)}T${two(uae.hour)}:${two(uae.minute)}:${two(uae.second)}+04:00';
  }

  Map<String, dynamic> _map(Object? body) => body is Map ? Map<String, dynamic>.from(body) : const <String, dynamic>{};

  MockResponse _notFound() => _error(404, 'BENEFICIARY_NOT_FOUND', 'This beneficiary does not exist or was removed.');

  MockResponse _error(int status, String code, String message, {int? remaining}) => MockResponse(status, {
    'error': {
      'code': code,
      'message': message,
      if (remaining != null) 'details': {'remaining': Money.fils(remaining).aed},
    },
  });
}
