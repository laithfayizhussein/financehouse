import 'package:json_annotation/json_annotation.dart';

part 'add_beneficiary_body.g.dart';

@JsonSerializable()
class AddBeneficiaryBody {
  final String nickname;

  /// Normalized `+9715XXXXXXXX`.
  final String phoneNumber;

  const AddBeneficiaryBody({required this.nickname, required this.phoneNumber});

  factory AddBeneficiaryBody.fromJson(Map<String, dynamic> json) => _$AddBeneficiaryBodyFromJson(json);

  Map<String, dynamic> toJson() => _$AddBeneficiaryBodyToJson(this);
}
