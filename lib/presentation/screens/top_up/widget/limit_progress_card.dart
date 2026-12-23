import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/widgets/app_card.dart';
import 'package:financehouse/presentation/widgets/app_progress_bar.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Mom's monthly limit 420 / 500" with a bar and a meta line.
class LimitProgressCard extends StatelessWidget {
  final String title;
  final Money used;
  final Money cap;
  final String? metaStart;
  final String? metaEnd;

  const LimitProgressCard({
    super.key,
    required this.title,
    required this.used,
    required this.cap,
    this.metaStart,
    this.metaEnd,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reached = used >= cap;
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${MoneyFormatter.number(used, decimals: false)} / ${MoneyFormatter.number(cap, decimals: false)}',
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: reached ? c.error : c.navy),
              ),
            ],
          ),
          8.verticalSpace,
          AppProgressBar(value: used.ratioOf(cap), isDanger: reached),
          if (metaStart != null || metaEnd != null) ...[
            6.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: Text(
                    metaStart ?? '',
                    style: TextStyle(fontSize: 11.sp, color: c.muted),
                  ),
                ),
                Text(
                  metaEnd ?? '',
                  style: TextStyle(fontSize: 11.sp, color: c.muted),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Label for the monthly cap card, e.g. "Mom's monthly limit".
String monthlyLimitTitle(BuildContext context, String name) => context.tr('monthly_limit_of', namedArgs: {'name': name});
