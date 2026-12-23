import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/widgets/beneficiary_avatar.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One past top-up: avatar, name, when / status, amount with fee.
class HistoryTile extends StatelessWidget {
  final TopUpTransactionResponse item;

  /// Home shows the date and number; History shows the time and status.
  final bool showPhone;

  const HistoryTile({super.key, required this.item, this.showPhone = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    final name = item.beneficiaryNickname ?? context.tr('unknown_beneficiary');
    final failed = !item.isSuccessful;

    final subtitle = showPhone
        ? '${DateFormatter.dayMonth(item.createdAt, lang)} · ${item.phoneNumber?.formattedPhone ?? ''}'
        : '${DateFormatter.time(item.createdAt, lang)} · ';

    return Row(
      children: [
        BeneficiaryAvatar(name: name, colorSeed: item.beneficiaryId, size: showPhone ? 36 : 38),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              2.verticalSpace,
              Text.rich(
                TextSpan(
                  text: subtitle,
                  children: [
                    if (!showPhone)
                      TextSpan(
                        text: failed ? context.tr('status_failed') : context.tr('status_successful'),
                        style: TextStyle(color: failed ? c.error : null),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.sp, color: c.muted),
              ),
            ],
          ),
        ),
        8.horizontalSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              failed ? context.money(Money.zero, decimals: false) : '−${context.money(item.total, decimals: false)}',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: failed ? c.muted : c.ink),
            ),
            Text(
              failed
                  ? context.tr('not_charged')
                  : context.tr('amount_plus_fee',
                      namedArgs: {
                        'amount': MoneyFormatter.number(item.amount, decimals: false),
                        'fee': MoneyFormatter.number(item.fee, decimals: false),
                      },
                    ),
              style: TextStyle(fontSize: 10.sp, color: c.muted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }
}
