import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/domain/value_objects/top_up_policy.dart';

/// Snapshot of the shared data a top-up depends on. The flow gets a new one
/// whenever the user, usage or beneficiaries change.
class TopUpInputs extends Equatable {
  final UserResponse user;
  final TopUpPolicy policy;
  final MonthlyUsageResponse? usage;
  final List<BeneficiaryResponse> beneficiaries;

  const TopUpInputs({required this.user, required this.policy, required this.usage, required this.beneficiaries});

  @override
  List<Object?> get props => [user, policy, usage, beneficiaries];
}
