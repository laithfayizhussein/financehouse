class AppStrings {
  static const String appName = 'Finance House Top-up';

  /// Never called: the mock interceptor answers first.
  static const String baseUrl = 'https://api.mock-topup.ae/v1';

  /// `--dart-define=MOCK_SCENARIO=lowBalance`.
  static const String mockScenario = String.fromEnvironment('MOCK_SCENARIO', defaultValue: 'default');

  /// Set to false (with a real [baseUrl]) to go live.
  static const bool useMockApi = bool.fromEnvironment('USE_MOCK_API', defaultValue: true);
}
