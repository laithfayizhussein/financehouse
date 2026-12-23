import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/application/style/text_style.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/app_progress_bar.dart';
import 'package:financehouse/presentation/widgets/shimmer_effect.dart';
import 'package:financehouse/presentation/widgets/status_chip.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Balance, verification chip and this month's total usage (design 1.1).
class BalanceCard extends StatelessWidget {
  final UserResponse? user;
  final Money totalUsed;
  final Money totalLimit;
  final DateTime now;
  final VoidCallback? onTopUp;

  const BalanceCard({
    super.key,
    required this.user,
    required this.totalUsed,
    required this.totalLimit,
    required this.now,
    required this.onTopUp,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    final user = this.user;
    final left = (totalLimit - totalUsed).orZero;
    final reached = left.isZero;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2600426A),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: user == null
          ? const _BalanceShimmer()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('available_balance').toUpperCase(),
                        style: context.label,
                      ),
                    ),
                    user.isVerified
                        ? StatusChip(
                            label: context.tr('verified'),
                            tone: ChipTone.ok,
                            icon: Icons.check_rounded,
                          )
                        : StatusChip(
                            label: context.tr('not_verified'),
                            tone: ChipTone.warn,
                            icon: Icons.shield_outlined,
                          ),
                  ],
                ),
                2.verticalSpace,
                Semantics(
                  label: context.tr('available_balance'),
                  value: context.money(user.balance),
                  child: ExcludeSemantics(
                    child: _BigAmount(amount: user.balance, languageCode: lang),
                  ),
                ),
                12.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('top_ups_this_month'),
                        style: context.smallBold,
                      ),
                    ),
                    Text(
                      '${MoneyFormatter.number(totalUsed, decimals: false)} / ${MoneyFormatter.number(totalLimit, decimals: false)}',
                      textDirection: TextDirection.ltr,
                      style: context.smallBold.copyWith(
                        color: reached ? c.error : c.navy,
                      ),
                    ),
                  ],
                ),
                8.verticalSpace,
                AppProgressBar(
                  value: totalUsed.ratioOf(totalLimit),
                  isDanger: reached,
                ),
                6.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('left_this_month',
                          namedArgs: {
                            'amount': context.money(left, decimals: false),
                          },
                        ),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: reached ? c.error : c.muted,
                        ),
                      ),
                    ),
                    Text(
                      context.tr('resets_on',
                        namedArgs: {
                          'date': DateFormatter.uaeDayMonth(
                            UaeCalendar.nextResetDate(now),
                            lang,
                          ),
                        },
                      ),
                      style: TextStyle(fontSize: 11.sp, color: c.muted),
                    ),
                  ],
                ),
                14.verticalSpace,
                AppButton(
                  text: context.tr('top_up'),
                  icon: Icons.phone_iphone_rounded,
                  onPressed: onTopUp,
                ),
              ],
            ),
    );
  }
}

class _BigAmount extends StatelessWidget {
  final Money amount;
  final String languageCode;

  const _BigAmount({required this.amount, required this.languageCode});

  @override
  Widget build(BuildContext context) {
    final currency = TextSpan(
      text: MoneyFormatter.currency(languageCode),
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w700,
        color: context.colors.primary,
      ),
    );
    final number = TextSpan(text: MoneyFormatter.number(amount));
    const space = TextSpan(text: ' ');
    return Text.rich(
      TextSpan(
        children: languageCode == 'ar'
            ? [number, space, currency]
            : [currency, space, number],
      ),
      style: context.amount,
    );
  }
}

class _BalanceShimmer extends StatelessWidget {
  const _BalanceShimmer();

  @override
  Widget build(BuildContext context) => ShimmerLoading(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerEffect(width: 110, height: 10),
        10.verticalSpace,
        const ShimmerEffect(width: 180, height: 28),
        18.verticalSpace,
        const ShimmerEffect(height: 8),
        10.verticalSpace,
        const ShimmerEffect(width: 200, height: 8),
        18.verticalSpace,
        const ShimmerEffect(height: 52, radius: 14),
      ],
    ),
  );
}
