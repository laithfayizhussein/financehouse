# UAE Mobile Top-up — Finance House assessment

A Flutter app for topping up UAE mobile numbers. You can:

- manage up to 5 beneficiaries (add, rename, remove);
- top one up with a fixed amount (AED 5–100, plus an AED 3 fee);
- see your monthly limits;
- browse your top-up history.

A mock HTTP API runs inside the app as a Dio interceptor, so no backend is needed. Every screen works offline from the last cached data.

## Screenshots

### Home Screen

![Home Screen](assets/images/home_screen.png)

### Beneficiaries

![Beneficiaries](assets/images/beneficiaries.png)

## Requirements

| Tool | Version |
| --- | --- |
| Flutter | 3.44.1 (stable) |
| Dart | 3.12.1 |

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

The generated files (`*.g.dart`, `*.config.dart`) come from json_serializable, retrofit and injectable. Run build_runner again after changing models, the API or DI annotations.

## Mock scenarios

| Scenario | What it sets up |
| --- | --- |
| `default` | Unverified user, AED 1,250 balance, 4 beneficiaries, AED 1,140 used this month |
| `verified` | Same as default, but verified (AED 1,000 per beneficiary) |
| `lowBalance` | AED 25 balance |
| `fullBeneficiaries` | 5 active beneficiaries (add is disabled) |
| `totalLimitReached` | AED 3,000 already used this month |
| `empty` | No beneficiaries, no history |

You can switch scenarios in two ways:

- **At launch:** `flutter run --dart-define=MOCK_SCENARIO=lowBalance`
- **At runtime:** Profile › Demo settings › Scenario. This resets the mock server, clears the cache and remembers your choice. The same section has a **Simulate offline** switch.

The mock answers after a 400–900 ms delay and enforces the same rules as the domain layer. It returns typed error codes, and it honours `Idempotency-Key` on `POST /topups`.

## Architecture

This is Clean Architecture in three layers. Each feature is split into a usecase, a repository interface and a repository implementation:

```text
lib/
├── application/      # bootstrap, DI (get_it + injectable), routing, theme, network (failures, retry)
├── domain/
│   ├── value_objects/   # Money (integer fils), TopUpPolicy
│   ├── rules/           # pure validators: TopUpRules, NicknameValidator, PhoneNumberValidator, …
│   ├── repository/      # abstract repositories
│   └── usecase/<feature>/
├── data/
│   ├── api_services/    # retrofit TopUpApi
│   ├── models/{request,response}/
│   ├── local/           # Hive cache store
│   ├── mock/            # MockServer, MockDatabase, MockApiInterceptor
│   └── repository_impl/ # implementations + ApiCallHandler (failure mapping, cache fallback)
├── managers/         # connectivity, app settings
├── presentation/
│   ├── shared_blocs/    # connectivity, user, top-up options
│   ├── widgets/         # design-system components
│   └── screens/<feature>/{bloc,widget}/
└── utils/extensions/  # formatting (money, dates, phone), failure messages
```

- **State management:** flutter_bloc. A Bloc handles flows with many events: beneficiaries, top-up and history. A Cubit handles simpler state. States are immutable and use `Equatable`. `TopUpBloc` and `HistoryBloc` are the exceptions: the bloc holds the data (`bloc.summary`, `bloc.items`) and its states only tell the screens what happened. Submitting a top-up uses `droppable()`, so a double tap can't send two top-ups.
- **Current user:** `AppSession.user`, read with `getIt<AppSession>().user`. Only `UserCubit` writes it. `AppSession` can't notify widgets, so a widget that shows the user also listens to `UserCubit`.
- **Errors:** repositories return `RequestState<T>`, which is either `Success(data, cachedAt)` or `Error(failure)`. Each failure has a type: `NetworkFailure`, `ServerFailure`, `ValidationFailure(code)`, `LimitFailure(type, remaining)` or `UnexpectedFailure`. The UI never sees a `DioException`.
- **Offline:** successful GET responses are cached in Hive. On a network failure, a repository returns the cached data along with `cachedAt`, and the UI shows a "last updated" banner. Actions that change data are blocked while offline. The app refreshes automatically when the connection comes back. While a network is up but the internet check fails, `ConnectivityService` tries again every 5 seconds.
- **Consistency:** `TopUpRepository.completedTopUps` is a broadcast stream. After a successful top-up the balance is taken from the response right away, and usage, beneficiaries, recent top-ups and history reload themselves.
- **Retries and idempotency:** GET requests are retried with backoff. A top-up keeps its idempotency key across retries after a network error or 5xx, and gets a fresh key after a 4xx.
- **Time:** `AppClock` can be injected, and `UaeCalendar` works out month boundaries in UTC+4.
- **i18n:** easy_localization, with English and Arabic (RTL) in `assets/language/`. In widgets use `context.tr('key')`, not `'key'.tr()`: only the first one rebuilds the widget when the language changes.

### Accessibility (TalkBack / VoiceOver)

Custom widgets give screen readers the same information a stock Material widget would, in English and Arabic:

| Where | What it does | Why |
| --- | --- | --- |
| Balance card (`balance_card.dart`) | `Semantics(label, value)` around the amount, with the drawn text inside `ExcludeSemantics` | The amount is a `Text.rich` with the currency and number in separate styles, and their order flips in Arabic. The screen reader reads it as one phrase, "Available balance, AED 1,250.00", instead of separate pieces. |
| Amount grid (`amount_grid.dart`) | `button`, `selected` and `enabled` on each amount, with the inner text excluded | A disabled amount is announced as disabled, and the picked one as selected. |
| Bottom navigation, month filter | `button` and `selected` | The current tab and month are announced. |
| Back button (`page_app_bar.dart`) | `button` with the platform's localized "Back" label | The icon-only button gets a spoken name. |
| Offline bar, top-up processing | `liveRegion: true` | Going offline and a top-up being processed are announced without the user moving focus. |
| Progress bars (`app_progress_bar.dart`) | `value` as a percentage | Monthly usage is spoken as a number. |
| Buttons (`app_button.dart`) | Built on `FilledButton`, with the gradient drawn through `backgroundBuilder` | The button role, disabled state, focus and minimum tap size come from Material, so no hand-written `Semantics` is needed. |

## Assumptions

From the task:

- **A1.** The monthly limits (R6, R7, R8) count the **top-up amount only**, not the AED 3 fee.
- **A2.** The balance check (R1) uses **amount + AED 3 fee**.
- **A3.** A "calendar month" runs from the 1st at 00:00 to the end of the month, in the **UAE time zone (UTC+4)**.
- **A4.** Only **successful** top-ups count towards limits. Failed ones are not charged.
- **A5.** A UAE mobile number is `+971` followed by `5X XXX XXXX`. Input typed as `05XXXXXXXX`, `5XXXXXXXX` or `+9715XXXXXXXX` is accepted and normalized to `+9715XXXXXXXX`.
- **A6.** The same phone number can't be saved twice as an active beneficiary.
- **A7.** Removing a beneficiary makes it **inactive** (a soft delete), which frees a slot. Its usage this month still counts towards the AED 3,000 total.
- **A8.** Money is held as **integer fils** (1 AED = 100 fils), never `double`.

My own additions:

- **A9.** When more than one limit blocks an amount, the reason shown follows this order: beneficiary limit, then total limit, then balance.
- **A10.** The nickname limit of 20 counts user-perceived characters (grapheme clusters), so an emoji counts as 1.
- **A11.** Cached data is used only when the request fails because of the network. Server and validation errors are shown as they are.
- **A12.** The History tab shows "All months" by default. The month filter lists the last 6 months.
- **A13.** The balance card has a "Top up" shortcut that opens the beneficiary picker.
- **A14.** The Arabic UI uses Western (Latin) digits for amounts, phone numbers and dates, as is common in UAE banking apps.

## Tests

```bash
flutter test               # all tests
flutter test test/domain   # pure rules: limits, phone, nickname, calendar, money
flutter test test/data     # mock server, Dio integration, repositories, error mapping
flutter test test/managers # internet check and its retries
flutter test test/presentation   # blocs and cubits: top-up, beneficiaries, history, add-beneficiary, user
flutter test test/widget   # amount grid, add-beneficiary, history scrolling, language switch
flutter analyze
```

The tests use a fixed `FakeClock` (2026-12-21 08:00 UTC) and mocktail mocks.

## Next steps with more time

- **Real API:** set `--dart-define=USE_MOCK_API=false` and point `AppStrings.baseUrl` at a real backend. Add certificate pinning and contract tests against an OpenAPI spec.
- **Auth:** a login flow, tokens kept in secure storage, a refresh-token interceptor, and a biometric check before a top-up.
- **Verification flow:** in-app KYC to raise the per-beneficiary limit from AED 500 to AED 1,000, with status updates pushed to the app.
- **Analytics and monitoring:** funnel events (start → amount → review → result), Crashlytics or Sentry, and performance traces on API calls.
- **More:** a dark theme, golden tests for both directions, integration tests with `patrol`, pagination caching for offline history, and a receipt share or download on the success screen.
