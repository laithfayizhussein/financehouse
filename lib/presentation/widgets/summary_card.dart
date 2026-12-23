import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/presentation/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SummaryRow {
  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  const SummaryRow(this.label, this.value, {this.isTotal = false, this.valueColor});
}

/// Label / value rows; a total row gets a dashed divider and bold navy value.
class SummaryCard extends StatelessWidget {
  final List<SummaryRow> rows;

  const SummaryCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      child: Column(
        children: [
          for (final row in rows) ...[
            if (row.isTotal)
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: const _DashedLine(),
              ),
            Padding(
              padding: EdgeInsets.only(top: row.isTotal ? 12.h : 7.h, bottom: 7.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.label,
                      style: TextStyle(
                        fontSize: row.isTotal ? 15.sp : 13.sp,
                        fontWeight: row.isTotal ? FontWeight.w800 : FontWeight.w500,
                        color: row.isTotal ? c.ink : const Color(0xFF4A5560),
                      ),
                    ),
                  ),
                  8.horizontalSpace,
                  Text(
                    row.value,
                    style: TextStyle(
                      fontSize: row.isTotal ? 15.sp : 13.sp,
                      fontWeight: row.isTotal ? FontWeight.w800 : FontWeight.w700,
                      color: row.valueColor ?? (row.isTotal ? c.navy : c.ink),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.line;
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 7).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(count, (_) => SizedBox(width: 4, height: 1, child: ColoredBox(color: color))),
        );
      },
    );
  }
}
