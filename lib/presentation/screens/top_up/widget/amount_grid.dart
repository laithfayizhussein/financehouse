import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 4-column amount chips. Disabled chips are dimmed and say why.
class AmountGrid extends StatelessWidget {
  final List<AmountOption> options;
  final Money? selected;
  final AmountOption? attempted;
  final ValueChanged<Money> onTap;

  const AmountGrid({
    super.key,
    required this.options,
    required this.selected,
    required this.attempted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: options.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8.r,
        crossAxisSpacing: 8.r,
        mainAxisExtent: 56,
      ),
      itemBuilder: (context, index) {
        final option = options[index];
        return AmountChip(
          option: option,
          isSelected: option.amount == selected,
          isClicked: attempted?.amount == option.amount,
          onTap: () => onTap(option.amount),
        );
      },
    );
  }
}

class AmountChip extends StatelessWidget {
  final AmountOption option;
  final bool isSelected;
  final bool isClicked;
  final VoidCallback onTap;

  const AmountChip({
    super.key,
    required this.option,
    required this.isSelected,
    required this.isClicked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disabled = !option.isEnabled;
    final reason = switch (option.blockedBy) {
      AmountBlockReason.beneficiaryLimit ||
      AmountBlockReason.totalLimit => context.tr('chip_over_limit'),
      AmountBlockReason.insufficientBalance => context.tr('chip_low_balance'),
      null => context.currency,
    };

    final (background, border, foreground, small) = switch ((
      isSelected,
      disabled,
      isClicked,
    )) {
      (true, _, _) => (
        null,
        Colors.transparent,
        Colors.white,
        const Color(0xFFD7EEF9),
      ),
      (_, true, true) => (c.errorBackground, c.error, c.error, c.error),
      (_, true, false) => (c.offChip, c.line, c.offChipText, c.offChipText),
      _ => (c.card, c.line, c.navy, c.muted),
    };

    final amount = MoneyFormatter.number(option.amount, decimals: false);
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !disabled,
      label: disabled
          ? '${context.money(option.amount, decimals: false)}, $reason'
          : context.money(option.amount, decimals: false),
      // Disabled chips stay tappable to explain why they are blocked.
      onTap: onTap,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: background,
          gradient: isSelected ? AppTheme.gradient : null,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: onTap,
            // Scales down instead of overflowing with large text sizes.
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      reason,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w700,
                        color: small,
                      ),
                    ),
                    Text(
                      amount,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
