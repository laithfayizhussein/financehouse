import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/top_up/widget/amount_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

void main() {
  testWidgets('disabled chips show why; tapping reports the amount', (tester) async {
    Money? tapped;
    final options = [
      for (final v in [5, 10, 20, 30, 50, 75]) AmountOption(Money.aed(v)),
      AmountOption(Money.aed(100), blockedBy: AmountBlockReason.beneficiaryLimit),
    ];
    await pumpLocalized(
      tester,
      Scaffold(
        body: AmountGrid(options: options, selected: Money.aed(50), attempted: null, onTap: (m) => tapped = m),
      ),
    );

    expect(find.text('over limit'), findsOneWidget);
    expect(find.text('AED'), findsNWidgets(6));
    expect(tester.getSemantics(find.byType(AmountChip).last), matchesSemantics(isButton: true, hasEnabledState: true, isEnabled: false, hasSelectedState: true, label: 'AED 100, over limit', hasTapAction: true));

    await tester.tap(find.text('20'));
    expect(tapped, Money.aed(20));
  });

  testWidgets('low-balance chips are labelled', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: AmountGrid(
          options: [AmountOption(Money.aed(30), blockedBy: AmountBlockReason.insufficientBalance)],
          selected: null,
          attempted: null,
          onTap: (_) {},
        ),
      ),
    );
    expect(find.text('low balance'), findsOneWidget);
  });
}
