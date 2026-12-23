import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/application/navigator/app_navigator.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/managers/app_settings_manager.dart';
import 'package:financehouse/presentation/screens/main/app_refresher.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/app_card.dart';
import 'package:financehouse/presentation/widgets/card_list_item.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/presentation/widgets/section_title.dart';
import 'package:financehouse/presentation/widgets/shimmer_effect.dart';
import 'package:financehouse/presentation/widgets/status_chip.dart';
import 'package:financehouse/presentation/widgets/summary_card.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 5.2, plus demo settings for reviewers.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = context.select((UserCubit _) => getIt<AppSession>().user);
    final policy = context.select((TopUpOptionsCubit cubit) => cubit.state.policy);
    final isVerified = user?.isVerified ?? false;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          PageAppBar(title: context.tr('nav_profile'), showBack: false),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 24.h),
              children: [
                AppCard(
                  child: user == null
                      ? const ShimmerLoading(child: ShimmerEffect(height: 52))
                      : Row(
                          children: [
                            Container(
                              width: 52.r,
                              height: 52.r,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(gradient: AppTheme.gradient, shape: BoxShape.circle),
                              child: Text(
                                user.fullName.characters.first,
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18.sp),
                              ),
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.fullName,
                                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    user.phoneNumber.formattedPhone,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(fontSize: 12.sp, color: c.muted),
                                  ),
                                ],
                              ),
                            ),
                            isVerified
                                ? StatusChip(label: context.tr('verified'), tone: ChipTone.ok, icon: Icons.check_rounded)
                                : StatusChip(
                                    label: context.tr('not_verified'),
                                    tone: ChipTone.warn,
                                    icon: Icons.shield_outlined,
                                  ),
                          ],
                        ),
                ),
                SectionTitle(title: context.tr('your_limits')),
                SummaryCard(
                  rows: [
                    SummaryRow(
                      context.tr('limit_per_beneficiary'),
                      context.money(policy.perBeneficiaryCap(isVerified: isVerified), decimals: false),
                    ),
                    SummaryRow(context.tr('limit_all_beneficiaries'), context.money(policy.totalMonthly, decimals: false)),
                    SummaryRow(
                      context.tr('limit_active_beneficiaries'),
                      context.tr('up_to', namedArgs: {'count': '${policy.maxActiveBeneficiaries}'}),
                    ),
                    SummaryRow(context.tr('limit_fee'), context.money(policy.fee, decimals: false)),
                  ],
                ),
                if (user != null && !isVerified) ...[
                  12.verticalSpace,
                  AppButton.ghost(
                    text: context.tr('verify_my_account'),
                    icon: Icons.shield_outlined,
                    onPressed: () => showAppSnackBar(context, context.tr('verification_coming_soon')),
                  ),
                ],
                SectionTitle(title: context.tr('settings')),
                const _LanguageRow(),
                SectionTitle(title: context.tr('demo_settings')),
                const _DemoSettings(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow();

  Future<void> _set(BuildContext context, String code) async {
    if (context.locale.languageCode == code) return;
    await getIt<AppSettingsManager>().saveLanguage(code);
    if (context.mounted) await context.setLocale(Locale(code));
  }

  @override
  Widget build(BuildContext context) {
    final current = context.locale.languageCode;
    return CardListItem(
      isFirst: true,
      isLast: true,
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr('language'),
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
            ),
          ),
          SegmentedButton<String>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              selectedBackgroundColor: context.colors.infoBackground,
              selectedForegroundColor: context.colors.navy,
            ),
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'ar', label: Text('العربية')),
            ],
            selected: {current},
            onSelectionChanged: (s) => _set(context, s.first),
          ),
        ],
      ),
    );
  }
}

/// Lets a reviewer switch mock scenarios and simulate being offline.
class _DemoSettings extends StatefulWidget {
  const _DemoSettings();

  @override
  State<_DemoSettings> createState() => _DemoSettingsState();
}

class _DemoSettingsState extends State<_DemoSettings> {
  final AppSettingsManager _settings = getIt();

  Future<void> _setScenario(MockScenario? scenario) async {
    if (scenario == null || scenario == _settings.scenario) return;
    await _settings.setScenario(scenario);
    if (!mounted) return;
    setState(() {});
    showAppSnackBar(context, context.tr('scenario_switched', namedArgs: {'name': scenario.id}));
    await AppRefresher.refreshAll(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final connectivity = context.watch<ConnectivityCubit>().state;
    return Column(
      children: [
        CardListItem(
          isFirst: true,
          isLast: false,
          onTap: () async {
            await AppNavigator.pushNamedCtx<void>(context, Routes.scenarioGuideScreen);
            // The guide can switch the scenario; show the new one here.
            if (mounted) setState(() {});
          },
          child: Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 20.sp, color: c.primary),
              10.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('scenario_guide'),
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      context.tr('scenario_guide_hint'),
                      style: TextStyle(fontSize: 11.sp, color: c.muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
        CardListItem(
          isFirst: false,
          isLast: false,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('mock_scenario'),
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                ),
              ),
              DropdownButton<MockScenario>(
                value: _settings.scenario,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(12.r),
                items: [
                  for (final s in MockScenario.values)
                    DropdownMenuItem(
                      value: s,
                      child: Text(s.id, style: TextStyle(fontSize: 13.sp)),
                    ),
                ],
                onChanged: _setScenario,
              ),
            ],
          ),
        ),
        CardListItem(
          isFirst: false,
          isLast: true,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('simulate_offline'),
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      context.tr('simulate_offline_hint'),
                      style: TextStyle(fontSize: 11.sp, color: c.muted),
                    ),
                  ],
                ),
              ),
              Switch(
                value: connectivity.isSimulatingOffline,
                onChanged: (v) => context.read<ConnectivityCubit>().setSimulateOffline(v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
