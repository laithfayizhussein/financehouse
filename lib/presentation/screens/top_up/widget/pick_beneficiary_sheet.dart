import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_inputs.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/beneficiary_avatar.dart';
import 'package:financehouse/presentation/widgets/empty_state.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the user did in the picker.
class PickBeneficiaryResult {
  final BeneficiaryResponse? beneficiary;
  final bool addRequested;

  const PickBeneficiaryResult.selected(BeneficiaryResponse this.beneficiary) : addRequested = false;

  const PickBeneficiaryResult.add() : beneficiary = null, addRequested = true;
}

/// Design 3.2: beneficiaries at their limit are greyed out with a lock.
/// Resolves to null when dismissed.
Future<PickBeneficiaryResult?> showPickBeneficiarySheet(BuildContext context, TopUpInputs inputs) {
  return showAppBottomSheet<PickBeneficiaryResult>(context, builder: (_) => _PickBeneficiarySheet(inputs: inputs));
}

class _PickBeneficiarySheet extends StatelessWidget {
  final TopUpInputs inputs;

  const _PickBeneficiarySheet({required this.inputs});

  Money _leftFor(BeneficiaryResponse b) {
    final rules = TopUpRules(inputs.policy);
    final usage = inputs.usage;
    final used = usage != null && usage.byBeneficiary.any((u) => u.beneficiaryId == b.id)
        ? usage.usedBy(b.id)
        : b.monthlyUsed;
    return rules.remainingAllowed(
      TopUpContext(
        balance: inputs.user.balance,
        isVerified: inputs.user.isVerified,
        usedByBeneficiary: used,
        usedInTotal: usage?.totalUsed ?? Money.sum(inputs.beneficiaries.map((e) => e.monthlyUsed)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = inputs.beneficiaries;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('who_are_you_topping_up'),
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
        8.verticalSpace,
        if (items.isEmpty) ...[
          EmptyState(message: context.tr('no_beneficiaries')),
          AppButton(
            text: context.tr('add_beneficiary'),
            icon: Icons.add_rounded,
            onPressed: () => Navigator.pop(context, const PickBeneficiaryResult.add()),
          ),
        ] else
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: c.line),
              itemBuilder: (context, index) {
                final b = items[index];
                final left = _leftFor(b);
                final locked = left.isZero;
                return Opacity(
                  opacity: locked ? 0.45 : 1,
                  child: InkWell(
                    onTap: locked ? null : () => Navigator.pop(context, PickBeneficiaryResult.selected(b)),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Row(
                        children: [
                          BeneficiaryAvatar(name: b.nickname, colorSeed: b.id),
                          12.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.nickname,
                                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  locked ? context.tr('monthly_limit_reached') : b.phoneNumber.formattedPhone,
                                  textDirection: locked ? null : TextDirection.ltr,
                                  style: TextStyle(fontSize: 12.sp, color: c.muted),
                                ),
                              ],
                            ),
                          ),
                          if (locked)
                            Icon(Icons.lock_outline_rounded, size: 18, color: c.ink)
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  context.money(left, decimals: false),
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  context.tr('left'),
                                  style: TextStyle(fontSize: 10.sp, color: c.muted),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
