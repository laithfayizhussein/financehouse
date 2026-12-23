/// Mock data sets a reviewer can switch between to see every state.
///
/// Pick one at launch with `--dart-define=MOCK_SCENARIO=lowBalance`, or from
/// Profile › Demo settings while the app runs.
enum MockScenario {
  /// Unverified user, AED 1,250, 4 beneficiaries, AED 1,140 used this month.
  defaultScenario('default'),

  /// Same as default, verified (AED 1,000 per beneficiary).
  verified('verified'),

  /// Balance AED 25.
  lowBalance('lowBalance'),

  /// 5 active beneficiaries.
  fullBeneficiaries('fullBeneficiaries'),

  /// AED 3,000 already used this month (removed beneficiaries included).
  totalLimitReached('totalLimitReached'),

  /// No beneficiaries, no history.
  empty('empty');

  const MockScenario(this.id);

  final String id;

  static MockScenario fromId(String? id) =>
      MockScenario.values.firstWhere((s) => s.id == id, orElse: () => MockScenario.defaultScenario);
}
