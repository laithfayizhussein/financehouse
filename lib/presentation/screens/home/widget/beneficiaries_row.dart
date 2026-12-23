import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/widgets/beneficiary_avatar.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Horizontal beneficiaries with `used/cap`, plus an Add tile (design 1.1).
class BeneficiariesRow extends StatelessWidget {
  final List<BeneficiaryResponse> beneficiaries;
  final Money cap;
  final int slotsLeft;
  final ValueChanged<BeneficiaryResponse> onTap;
  final ValueChanged<BeneficiaryResponse> onLongPress;
  final VoidCallback onAdd;

  const BeneficiariesRow({
    super.key,
    required this.beneficiaries,
    required this.cap,
    required this.slotsLeft,
    required this.onTap,
    required this.onLongPress,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final showAdd = slotsLeft > 0;
    final count = beneficiaries.length + (showAdd ? 1 : 0);
    return SizedBox(
      height: 104.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, _) => 10.horizontalSpace,
        itemBuilder: (context, index) {
          if (index == beneficiaries.length) return _AddTile(slotsLeft: slotsLeft, onTap: onAdd);
          final b = beneficiaries[index];
          return _BeneficiaryTile(beneficiary: b, cap: cap, onTap: () => onTap(b), onLongPress: () => onLongPress(b));
        },
      ),
    );
  }
}

class _BeneficiaryTile extends StatelessWidget {
  final BeneficiaryResponse beneficiary;
  final Money cap;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _BeneficiaryTile({
    required this.beneficiary,
    required this.cap,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final reached = beneficiary.monthlyUsed >= cap;
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(14.r),
      child: SizedBox(
        width: 74.w,
        child: Column(
          children: [
            BeneficiaryAvatar(name: beneficiary.nickname, colorSeed: beneficiary.id, size: 56, isLocked: reached),
            6.verticalSpace,
            Text(
              beneficiary.nickname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
            ),
            Text(
              reached
                  ? context.tr('limit_reached')
                  : '${MoneyFormatter.number(beneficiary.monthlyUsed, decimals: false)}/${MoneyFormatter.number(cap, decimals: false)}',
              maxLines: 1,
              textDirection: reached ? null : TextDirection.ltr,
              style: TextStyle(fontSize: 10.sp, color: reached ? c.error : c.muted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  final int slotsLeft;
  final VoidCallback onTap;

  const _AddTile({required this.slotsLeft, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: SizedBox(
        width: 74.w,
        child: Column(
          children: [
            Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: const Color(0xFFB8CCD8), width: 2),
              ),
              child: Icon(Icons.add_rounded, color: c.primary, size: 22),
            ),
            6.verticalSpace,
            Text(
              context.tr('add'),
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
            ),
            Text(
              'slots_left'.plural(slotsLeft),
              maxLines: 1,
              style: TextStyle(fontSize: 10.sp, color: c.muted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
