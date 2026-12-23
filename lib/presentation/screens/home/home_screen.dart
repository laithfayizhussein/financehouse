import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/beneficiaries/widget/beneficiary_actions.dart';
import 'package:financehouse/presentation/screens/history/widget/history_tile.dart';
import 'package:financehouse/presentation/screens/home/cubit/recent_top_ups_cubit.dart';
import 'package:financehouse/presentation/screens/home/widget/balance_card.dart';
import 'package:financehouse/presentation/screens/home/widget/beneficiaries_row.dart';
import 'package:financehouse/presentation/screens/home/widget/home_header.dart';
import 'package:financehouse/presentation/screens/home/widget/home_shimmer.dart';
import 'package:financehouse/presentation/screens/main/app_refresher.dart';
import 'package:financehouse/presentation/screens/main/main_tab_cubit.dart';
import 'package:financehouse/presentation/screens/top_up/top_up_launcher.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/card_list_item.dart';
import 'package:financehouse/presentation/widgets/error_view.dart';
import 'package:financehouse/presentation/widgets/info_banner.dart';
import 'package:financehouse/presentation/widgets/section_title.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 1.1 – 1.3.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, userState) {
        final user = getIt<AppSession>().user;
        if (userState.status.isFailure && user == null) {
          return SafeArea(
            child: ErrorView(
              failure: userState.failure,
              onRetry: () => AppRefresher.refreshAll(context),
            ),
          );
        }
        final now = getIt<AppClock>().now();
        return RefreshIndicator(
          onRefresh: () => AppRefresher.refreshAll(context),
          edgeOffset: MediaQuery.paddingOf(context).top,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<TopUpOptionsCubit, TopUpOptionsState>(
                  buildWhen: (p, c) =>
                      p.totalUsed != c.totalUsed ||
                      p.totalLimit != c.totalLimit,
                  builder: (context, options) => HomeHeader(
                    user: user,
                    now: now,
                    card: BalanceCard(
                      user: user,
                      totalUsed: options.totalUsed,
                      totalLimit: options.totalLimit,
                      now: now,
                      onTopUp: () => TopUpLauncher.start(context),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 24.h),
                sliver: user == null
                    ? const SliverToBoxAdapter(child: HomeShimmer())
                    : SliverMainAxisGroup(
                        slivers: [
                          SliverList.list(
                            children: [
                              const _BeneficiariesSection(),
                              // for  unverified  account
                              if (!user.isVerified)
                                Padding(
                                  padding: EdgeInsets.only(top: 16.h),
                                  child:
                                      BlocSelector<
                                        TopUpOptionsCubit,
                                        TopUpOptionsState,
                                        (Money, Money)
                                      >(
                                        selector: (s) => (
                                          s.policy.perBeneficiaryUnverified,
                                          s.policy.perBeneficiaryVerified,
                                        ),
                                        builder: (context, caps) => InfoBanner(
                                          tone: BannerTone.warn,
                                          title: context.tr('verify_banner_title'),
                                          message: context.tr('verify_banner_message',
                                            namedArgs: {
                                              'unverified': context.money(
                                                caps.$1,
                                                decimals: false,
                                              ),
                                              'verified': context.money(
                                                caps.$2,
                                                decimals: false,
                                              ),
                                            },
                                          ),
                                        ),
                                      ),
                                ),
                            ],
                          ),
                          const _RecentSection(),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BeneficiariesSection extends StatelessWidget {
  const _BeneficiariesSection();

  @override
  Widget build(BuildContext context) {
    final isVerified = context.select(
      (UserCubit _) => getIt<AppSession>().user?.isVerified ?? false,
    );
    final cap = context.select(
      (TopUpOptionsCubit c) =>
          c.state.policy.perBeneficiaryCap(isVerified: isVerified),
    );
    return BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
      buildWhen: (p, c) =>
          p.items != c.items ||
          p.status != c.status ||
          p.maxActive != c.maxActive,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(
              title: context.tr('beneficiaries'),
              count: '${state.items.length}/${state.maxActive}',
              actionLabel: context.tr('see_all'),
              onAction: () =>
                  context.read<MainTabCubit>().select(MainTab.beneficiaries),
            ),
            if (state.status.isLoading && state.items.isEmpty)
              const HomeShimmer()
            else
              BeneficiariesRow(
                beneficiaries: state.items,
                cap: cap,
                slotsLeft: state.slotsLeft,
                onTap: (b) => TopUpLauncher.start(context, beneficiary: b),
                onLongPress: (b) => showBeneficiaryActions(context, b),
                onAdd: () {
                  if (context.read<ConnectivityCubit>().state.isOffline) {
                    showAppSnackBar(context, context.tr('offline_action_disabled'));
                    return;
                  }
                  Navigator.of(context).pushNamed(Routes.addBeneficiaryScreen);
                },
              ),
          ],
        );
      },
    );
  }
}

/// A sliver, so the recent list is built lazily by [SliverList.builder]
/// inside the screen's own scroll view instead of a `for` loop in a Column.
class _RecentSection extends StatelessWidget {
  const _RecentSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecentTopUpsCubit, RecentTopUpsState>(
      builder: (context, state) {
        final items = state.items;
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: SectionTitle(
                title: context.tr('recent_top_ups'),
                actionLabel: context.tr('view_all'),
                onAction: () =>
                    context.read<MainTabCubit>().select(MainTab.history),
              ),
            ),
            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(
                    state.status.isLoading ? '' : context.tr('no_top_ups_yet'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF7D7D7D),
                    ),
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, i) => CardListItem(
                  isFirst: i == 0,
                  isLast: i == items.length - 1,
                  child: HistoryTile(item: items[i], showPhone: true),
                ),
              ),
          ],
        );
      },
    );
  }
}
