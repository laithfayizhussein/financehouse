import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/data/models/response/top_up_history_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/domain/value_objects/top_up_policy.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_inputs.dart';

Money aed(num value) => Money.aed(value);

/// 21 Dec 2026, 12:00 in the UAE.
final DateTime kNow = DateTime.utc(2026, 12, 21, 8);

UserResponse user({bool verified = false, num balance = 1250}) => UserResponse(
  id: 'usr_001',
  fullName: 'Omar Khalid',
  phoneNumber: '+971501112233',
  isVerified: verified,
  balance: aed(balance),
);

BeneficiaryResponse beneficiary(String id, {String? name, String? phone, num used = 0}) => BeneficiaryResponse(
  id: id,
  nickname: name ?? 'Ben $id',
  phoneNumber: phone ?? '+97150${id.hashCode.abs().toString().padLeft(7, '0').substring(0, 7)}',
  isActive: true,
  createdAt: DateTime.utc(2026, 10, 1),
  monthlyUsed: aed(used),
);

MonthlyUsageResponse usage({num total = 0, Map<String, num> by = const {}, num perBeneficiary = 500}) =>
    MonthlyUsageResponse(
      month: '2026-12',
      totalUsed: aed(total),
      totalLimit: aed(3000),
      perBeneficiaryLimit: aed(perBeneficiary),
      byBeneficiary: [for (final e in by.entries) BeneficiaryUsageResponse(beneficiaryId: e.key, used: aed(e.value))],
    );

TopUpInputs inputs({
  bool verified = false,
  num balance = 1250,
  num total = 0,
  List<BeneficiaryResponse>? beneficiaries,
}) {
  final list = beneficiaries ?? [beneficiary('ben_001', name: 'Mom', used: 420)];
  return TopUpInputs(
    user: user(verified: verified, balance: balance),
    policy: TopUpPolicy.fallback,
    usage: usage(total: total, by: {for (final b in list) b.id: b.monthlyUsed.aed}),
    beneficiaries: list,
  );
}

TopUpTransactionResponse transaction({String id = 'txn_1', num amount = 50, num balanceAfter = 1197, TopUpStatus status = TopUpStatus.success}) =>
    TopUpTransactionResponse(
      id: id,
      reference: 'TU-20261221-0001',
      beneficiaryId: 'ben_001',
      beneficiaryNickname: 'Mom',
      phoneNumber: '+971501234567',
      amount: aed(amount),
      fee: aed(3),
      total: aed(amount + 3),
      status: status,
      balanceAfter: aed(balanceAfter),
      createdAt: kNow,
    );

TopUpHistoryResponse historyPage(int page, {int pageSize = 20, int total = 45}) {
  final start = (page - 1) * pageSize;
  final count = (total - start).clamp(0, pageSize);
  return TopUpHistoryResponse(
    items: [for (var i = 0; i < count; i++) transaction(id: 'txn_${start + i}')],
    page: page,
    pageSize: pageSize,
    totalItems: total,
    hasMore: start + count < total,
  );
}
