import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Segmented month picker: "All" then the last six months.
class MonthFilter extends StatelessWidget {
  final List<DateTime> months;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const MonthFilter({super.key, required this.months, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    final entries = <(String?, String)>[
      (null, context.tr('all_months')),
      for (final m in months) (UaeCalendar.keyOfUaeDate(m), DateFormatter.monthName(m, lang)),
    ];
    return Container(
      height: 42.h,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFE8EEF2), borderRadius: BorderRadius.circular(12.r)),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final (key, label) = entries[index];
          final isOn = key == selected;
          return Semantics(
            selected: isOn,
            button: true,
            child: GestureDetector(
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isOn ? c.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(9.r),
                  boxShadow: isOn
                      ? const [BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 2))]
                      : null,
                ),
                child: Text(
                  label,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: isOn ? c.navy : c.muted),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
