import 'package:json_annotation/json_annotation.dart';

part 'update_beneficiary_body.g.dart';

@JsonSerializable()
class UpdateBeneficiaryBody {
  final String nickname;

  const UpdateBeneficiaryBody({required this.nickname});

  factory UpdateBeneficiaryBody.fromJson(Map<String, dynamic> json) => _$UpdateBeneficiaryBodyFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBeneficiaryBodyToJson(this);
}
