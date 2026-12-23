import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/widgets/app_progress_bar.dart';
import 'package:financehouse/presentation/widgets/beneficiary_avatar.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Name, number, monthly usage bar and what's left (design 2.1).
class BeneficiaryListTile extends StatelessWidget {
  final BeneficiaryResponse beneficiary;
  final Money cap;

  const BeneficiaryListTile({super.key, required this.beneficiary, required this.cap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final left = (cap - beneficiary.monthlyUsed).orZero;
    final reached = left.isZero;
    return Row(
      children: [
        BeneficiaryAvatar(name: beneficiary.nickname, colorSeed: beneficiary.id),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                beneficiary.nickname,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
              Text(
                beneficiary.phoneNumber.formattedPhone,
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 12.sp, color: c.muted),
              ),
              6.verticalSpace,
              AppProgressBar.mini(value: beneficiary.monthlyUsed.ratioOf(cap), isDanger: reached),
            ],
          ),
        ),
        12.horizontalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              context.money(left, decimals: false),
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: reached ? c.error : c.ink),
            ),
            Text(
              reached ? context.tr('limit_reached') : context.tr('left_this_month_short'),
              style: TextStyle(fontSize: 10.sp, color: reached ? c.error : c.muted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }
}
