import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_bloc.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_limits.dart';
import 'package:financehouse/presentation/screens/top_up/top_up_launcher.dart';
import 'package:financehouse/presentation/screens/top_up/widget/amount_grid.dart';
import 'package:financehouse/presentation/screens/top_up/widget/limit_progress_card.dart';
import 'package:financehouse/presentation/screens/top_up/widget/pick_beneficiary_sheet.dart';
import 'package:financehouse/presentation/screens/top_up/widget/selected_beneficiary_card.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/app_card.dart';
import 'package:financehouse/presentation/widgets/app_progress_bar.dart';
import 'package:financehouse/presentation/widgets/full_screen_message.dart';
import 'package:financehouse/presentation/widgets/info_banner.dart';
import 'package:financehouse/presentation/widgets/offline_bar.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/presentation/widgets/section_title.dart';
import 'package:financehouse/presentation/widgets/summary_card.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 3.1, 4.1, 4.2 and 4.3.
class ChooseAmountScreen extends StatefulWidget {
  /// Opened from Home without a beneficiary: show the picker first (3.2).
  final bool startWithPicker;

  const ChooseAmountScreen({super.key, this.startWithPicker = false});

  @override
  State<ChooseAmountScreen> createState() => _ChooseAmountScreenState();
}

class _ChooseAmountScreenState extends State<ChooseAmountScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.startWithPicker) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _pickBeneficiary(closeIfDismissed: true),
      );
    }
  }

  Future<void> _pickBeneficiary({bool closeIfDismissed = false}) async {
    final inputs = context.read<TopUpBloc>().inputs;
    if (inputs == null) return;
    final result = await showPickBeneficiarySheet(context, inputs);
    if (!mounted) return;
    if (result?.beneficiary case final beneficiary?) {
      context.read<TopUpBloc>().add(TopUpBeneficiarySelected(beneficiary));
    } else if (result?.addRequested ?? false) {
      Navigator.of(context).pushReplacementNamed(Routes.addBeneficiaryScreen);
    } else if (closeIfDismissed &&
        context.read<TopUpBloc>().beneficiary == null) {
      Navigator.of(context).pop();
    }
  }

  void _syncInputs(BuildContext context) {
    final inputs = TopUpLauncher.inputsOf(context);
    if (inputs != null) context.read<TopUpBloc>().add(TopUpInputsUpdated(inputs));
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = context.select(
      (ConnectivityCubit c) => c.state.isOffline,
    );
    return MultiBlocListener(
      // Balance, usage or beneficiaries changed: recompute the options.
      listeners: [
        BlocListener<UserCubit, UserState>(
          listener: (ctx, _) => _syncInputs(ctx),
        ),
        BlocListener<TopUpOptionsCubit, TopUpOptionsState>(
          listenWhen: (p, c) => p.usage != c.usage || p.policy != c.policy,
          listener: (ctx, _) => _syncInputs(ctx),
        ),
        BlocListener<BeneficiariesBloc, BeneficiariesState>(
          listenWhen: (p, c) => p.items != c.items,
          listener: (ctx, _) => _syncInputs(ctx),
        ),
      ],
      child: Scaffold(
        body: Column(
          children: [
            const OfflineBar(includeTopInset: true),
            Expanded(
              child: SafeArea(
                top: !isOffline,
                child: BlocBuilder<TopUpBloc, TopUpState>(
                  builder: (context, _) {
                    final bloc = context.read<TopUpBloc>();
                    final limits = bloc.limits;
                    final beneficiary = bloc.beneficiary;
                    if (limits != null && limits.isTotalCapReached) {
                      return _TotalLimitReached(
                        limits: limits,
                        cap: bloc.inputs!.policy.totalMonthly,
                      );
                    }
                    final isReady = limits != null && beneficiary != null;
                    return Column(
                      children: [
                        PageAppBar(title: context.tr('top_up')),
                        Expanded(
                          child: !isReady
                              ? const SizedBox.shrink()
                              : ListView(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 18.w,
                                  ),
                                  children: _content(
                                    context,
                                    bloc,
                                    beneficiary,
                                    limits,
                                  ),
                                ),
                        ),
                        if (isReady)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              18.w,
                              12.h,
                              18.w,
                              16.h,
                            ),
                            child: _footer(context, bloc, limits, isOffline),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    TopUpBloc bloc,
    BeneficiaryResponse b,
    TopUpLimits limits,
  ) {
    final lang = context.locale.languageCode;
    final now = getIt<AppClock>().now();
    final capped = limits.isBeneficiaryCapReached;
    return [
      SelectedBeneficiaryCard(beneficiary: b, onChange: _pickBeneficiary),
      10.verticalSpace,
      LimitProgressCard(
        title: monthlyLimitTitle(context, b.nickname),
        used: limits.usedByBeneficiary,
        cap: limits.beneficiaryCap,
        metaStart: context.tr('left_for',
          namedArgs: {
            'amount': context.money(
              limits.remainingForBeneficiary,
              decimals: false,
            ),
            'name': b.nickname,
          },
        ),
        metaEnd: capped
            ? context.tr('resets_on',
                namedArgs: {
                  'date': DateFormatter.uaeDayMonth(
                    UaeCalendar.nextResetDate(now),
                    lang,
                  ),
                },
              )
            : context.tr('balance_value',
                namedArgs: {
                  'amount': context.money(limits.balance, decimals: false),
                },
              ),
      ),
      SectionTitle(title: context.tr('select_amount')),
      AmountGrid(
        options: bloc.options,
        selected: bloc.selectedAmount,
        attempted: bloc.attempted,
        onTap: (amount) => bloc.add(TopUpAmountSelected(amount)),
      ),
      16.verticalSpace,
      //
      if (capped)
        InfoBanner(
          tone: BannerTone.warn,
          title: context.tr('beneficiary_limit_title', namedArgs: {'name': b.nickname}),
          message: limits.isVerified
              ? context.tr('beneficiary_limit_message_verified',
                  namedArgs: {
                    'cap': context.money(
                      limits.beneficiaryCap,
                      decimals: false,
                    ),
                  },
                )
              : context.tr('beneficiary_limit_message_unverified',
                  namedArgs: {
                    'cap': context.money(
                      bloc.inputs!.policy.perBeneficiaryUnverified,
                      decimals: false,
                    ),
                    'verified': context.money(
                      bloc.inputs!.policy.perBeneficiaryVerified,
                      decimals: false,
                    ),
                  },
                ),
        )
      else if (bloc.attempted case final attempted?)
        _BlockedBanner(option: attempted, name: b.nickname, limits: limits)
      else if (bloc.summary case final summary?)
        SummaryCard(
          rows: [
            SummaryRow(context.tr('top_up_amount'), context.money(summary.amount)),
            SummaryRow(context.tr('service_fee'), context.money(summary.fee)),
            SummaryRow(
              context.tr('total'),
              context.money(summary.total),
              isTotal: true,
            ),
          ],
        ),
      16.verticalSpace,
    ];
  }

  Widget _footer(
    BuildContext context,
    TopUpBloc bloc,
    TopUpLimits limits,
    bool isOffline,
  ) {
    if (limits.isBeneficiaryCapReached && !limits.isVerified) {
      return AppButton(
        text: context.tr('verify_my_account'),
        onPressed: () =>
            showAppSnackBar(context, context.tr('verification_coming_soon')),
      );
    }
    return AppButton(
      text: context.tr('continue'),
      onPressed: bloc.canContinue && !isOffline
          ? () => Navigator.of(
              context,
            ).pushNamed(Routes.topUpReviewScreen, arguments: bloc)
          : null,
    );
  }
}

/// Explains why a tapped amount is disabled.
class _BlockedBanner extends StatelessWidget {
  final AmountOption option;
  final String name;
  final TopUpLimits limits;

  const _BlockedBanner({
    required this.option,
    required this.name,
    required this.limits,
  });

  @override
  Widget build(BuildContext context) {
    final largest = limits.largestAllowed;
    final hint = largest == null
        ? ''
        : ' ${context.tr('choose_or_less', namedArgs: {'amount': context.money(largest, decimals: false)})}';
    final (title, message) = switch (option.blockedBy) {
      AmountBlockReason.insufficientBalance => (
        context.tr('insufficient_balance'),
        context.tr('insufficient_balance_message',
              namedArgs: {
                'amount': context.money(option.amount, decimals: false),
                'fee': context.money(limits.fee, decimals: false),
                'total': context.money(
                  option.amount + limits.fee,
                  decimals: false,
                ),
                'balance': context.money(limits.balance, decimals: false),
              },
            ) +
            hint,
      ),
      AmountBlockReason.beneficiaryLimit => (
        context.tr('over_beneficiary_limit', namedArgs: {'name': name}),
        context.tr('left_for_this_month',
              namedArgs: {
                'amount': context.money(
                  limits.remainingForBeneficiary,
                  decimals: false,
                ),
                'name': name,
              },
            ) +
            hint,
      ),
      AmountBlockReason.totalLimit || null => (
        context.tr('over_total_limit'),
        context.tr('left_total_this_month',
              namedArgs: {
                'amount': context.money(limits.remainingTotal, decimals: false),
              },
            ) +
            hint,
      ),
    };
    return InfoBanner(tone: BannerTone.error, title: title, message: message);
  }
}

/// Design 4.3: all beneficiaries together reached the monthly total.
class _TotalLimitReached extends StatelessWidget {
  final TopUpLimits limits;
  final Money cap;

  const _TotalLimitReached({required this.limits, required this.cap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    final reset = DateFormatter.uaeDayMonth(
      UaeCalendar.nextResetDate(getIt<AppClock>().now()),
      lang,
    );
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: FullScreenMessage(
                icon: Icon(
                  Icons.lock_outline_rounded,
                  size: 44.sp,
                  color: c.warning,
                ),
                iconBackground: c.warningBackground,
                title: context.tr('total_limit_title'),
                message: context.tr('total_limit_message',
                  namedArgs: {
                    'limit': context.money(cap, decimals: false),
                    'date': reset,
                  },
                ),
                below: Padding(
                  padding: EdgeInsets.only(top: 22.h),
                  child: AppCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.tr('all_beneficiaries'),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${MoneyFormatter.number(limits.usedInTotal, decimals: false)} / ${MoneyFormatter.number(cap, decimals: false)}',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: c.error,
                              ),
                            ),
                          ],
                        ),
                        8.verticalSpace,
                        const AppProgressBar(value: 1, isDanger: true),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
          child: AppButton.ghost(
            text: context.tr('back_to_home'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
