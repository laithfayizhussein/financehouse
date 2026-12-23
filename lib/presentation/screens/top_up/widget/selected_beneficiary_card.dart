import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/presentation/widgets/app_card.dart';
import 'package:financehouse/presentation/widgets/beneficiary_avatar.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SelectedBeneficiaryCard extends StatelessWidget {
  final BeneficiaryResponse beneficiary;
  final VoidCallback? onChange;

  const SelectedBeneficiaryCard({super.key, required this.beneficiary, this.onChange});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      child: Row(
        children: [
          BeneficiaryAvatar(name: beneficiary.nickname, colorSeed: beneficiary.id),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  beneficiary.nickname,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                ),
                Text(
                  beneficiary.phoneNumber.formattedPhone,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 12.sp, color: c.muted),
                ),
              ],
            ),
          ),
          if (onChange != null)
            TextButton(
              onPressed: onChange,
              child: Text(
                context.tr('change'),
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: c.primary),
              ),
            ),
        ],
      ),
    );
  }
}
