import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/beneficiaries/widget/beneficiary_actions.dart';
import 'package:financehouse/presentation/screens/beneficiaries/widget/beneficiary_list_tile.dart';
import 'package:financehouse/presentation/screens/main/app_refresher.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/card_list_item.dart';
import 'package:financehouse/presentation/widgets/empty_state.dart';
import 'package:financehouse/presentation/widgets/error_view.dart';
import 'package:financehouse/presentation/widgets/info_banner.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/presentation/widgets/shimmer_effect.dart';
import 'package:financehouse/presentation/widgets/status_chip.dart';
import 'package:financehouse/utils/extensions/failure_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 2.1, 2.4, 2.5 and 4.5.
class BeneficiariesScreen extends StatelessWidget {
  const BeneficiariesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isOffline = context.select((ConnectivityCubit c) => c.state.isOffline);
    final isVerified = context.select((UserCubit _) => getIt<AppSession>().user?.isVerified ?? false);
    final cap = context.select((TopUpOptionsCubit c) => c.state.policy.perBeneficiaryCap(isVerified: isVerified));

    return BlocConsumer<BeneficiariesBloc, BeneficiariesState>(
      listenWhen: (p, c) =>
          p.action != c.action && (c.action.status == ActionStatus.success || c.action.status == ActionStatus.failure),
      listener: (context, state) {
        final action = state.action;
        if (action.status == ActionStatus.failure) {
          showAppSnackBar(context, action.failure?.message ?? context.tr('error_unexpected'), isError: true);
        } else {
          showAppSnackBar(
            context,
            action.type == BeneficiaryActionType.remove ? context.tr('beneficiary_removed') : context.tr('nickname_updated'),
          );
        }
        context.read<BeneficiariesBloc>().add(const BeneficiaryActionHandledEvent());
      },
      builder: (context, state) {
        final full = !state.canAddMore;
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageAppBar(
                title: context.tr('beneficiaries'),
                showBack: false,
                trailing: StatusChip(
                  label: '${state.items.length} / ${state.maxActive}',
                  tone: full ? ChipTone.red : ChipTone.blue,
                ),
              ),
              Expanded(child: _body(context, state, cap, isOffline)),
              if (state.hasLoaded)
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
                  child: AppButton(
                    text: context.tr('add_beneficiary'),
                    icon: full ? Icons.lock_outline_rounded : Icons.add_rounded,
                    isLoading: state.action.status == ActionStatus.inProgress,
                    onPressed: full || isOffline
                        ? null
                        : () => Navigator.of(context).pushNamed(Routes.addBeneficiaryScreen),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, BeneficiariesState state, Money cap, bool isOffline) {
    if (!state.hasLoaded) {
      if (state.status.isFailure) {
        return ErrorView(failure: state.failure, onRetry: () => AppRefresher.refreshAll(context));
      }
      return const _ListShimmer();
    }

    final banner = isOffline
        ? InfoBanner(tone: BannerTone.info, message: context.tr('offline_beneficiaries_banner'))
        : !state.canAddMore
        ? InfoBanner(
            tone: BannerTone.warn,
            icon: Icons.warning_amber_rounded,
            title: context.tr('max_beneficiaries_title'),
            message: context.tr('max_beneficiaries_message', namedArgs: {'max': '${state.maxActive}'}),
          )
        : InfoBanner(
            tone: BannerTone.info,
            message: context.tr('beneficiaries_info', namedArgs: {'max': '${state.maxActive}'}),
          );

    return RefreshIndicator(
      onRefresh: () => AppRefresher.refreshAll(context),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        // Items, then the banner (or the empty state).
        itemCount: state.items.isEmpty ? 2 : state.items.length + 1,
        itemBuilder: (context, index) {
          if (state.items.isEmpty && index == 0) {
            return EmptyState(message: context.tr('no_beneficiaries'));
          }
          if (index >= state.items.length) {
            return Padding(
              padding: EdgeInsets.only(top: 14.h, bottom: 8.h),
              child: banner,
            );
          }
          final b = state.items[index];
          return Opacity(
            opacity: isOffline ? 0.75 : 1,
            child: CardListItem(
              isFirst: index == 0,
              isLast: index == state.items.length - 1,
              onTap: () => showBeneficiaryActions(context, b),
              child: BeneficiaryListTile(beneficiary: b, cap: cap),
            ),
          );
        },
      ),
    );
  }
}

class _ListShimmer extends StatelessWidget {
  const _ListShimmer();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 18.w),
    child: ShimmerLoading(
      child: Column(
        children: [
          for (var i = 0; i < 4; i++) ...[
            Row(
              children: [
                ShimmerEffect(width: 44.r, height: 44.r, radius: 14),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ShimmerEffect(width: 90, height: 12),
                      6.verticalSpace,
                      const ShimmerEffect(width: 140, height: 10),
                    ],
                  ),
                ),
              ],
            ),
            16.verticalSpace,
          ],
        ],
      ),
    ),
  );
}
