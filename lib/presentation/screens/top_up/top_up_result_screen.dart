import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/presentation/screens/main/app_refresher.dart';
import 'package:financehouse/presentation/screens/main/main_tab_cubit.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_bloc.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/fh_logo.dart';
import 'package:financehouse/presentation/widgets/full_screen_message.dart';
import 'package:financehouse/presentation/widgets/info_banner.dart';
import 'package:financehouse/presentation/widgets/summary_card.dart';
import 'package:financehouse/utils/extensions/failure_extensions.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 3.4 (processing), 3.5 (success) and 4.4 (failed).
class TopUpResultScreen extends StatelessWidget {
  const TopUpResultScreen({super.key});

  void _backToHome(BuildContext context) {
    context.read<MainTabCubit>().select(MainTab.home);
    Navigator.of(context).popUntil((route) => route.settings.name == Routes.mainScreen);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TopUpBloc, TopUpState>(
      listenWhen: (_, state) => state is TopUpFailedState,
      // Refresh balance and usage before the user can try again.
      listener: (context, _) => AppRefresher.refreshBalanceAndUsage(context),
      builder: (context, _) {
        final bloc = context.read<TopUpBloc>();
        final amount = bloc.selectedAmount ?? bloc.inputs!.policy.fee;
        final name = bloc.beneficiary?.nickname ?? '';
        return PopScope(
          // Processing: locked. Success: back means home, not the review again.
          canPop: bloc.submitStatus == SubmitStatus.failure,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop && bloc.submitStatus == SubmitStatus.failure && !bloc.isClosed) {
              bloc.add(const TopUpFailureDismissed());
            } else if (!didPop && bloc.submitStatus == SubmitStatus.success) {
              _backToHome(context);
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: switch (bloc.submitStatus) {
                  SubmitStatus.success => _Success(
                    key: const ValueKey('success'),
                    transaction: bloc.transaction!,
                    beneficiary: bloc.beneficiary,
                    onHome: () => _backToHome(context),
                  ),
                  SubmitStatus.failure => _Failure(
                    key: const ValueKey('failure'),
                    failure: bloc.failure,
                    amount: amount,
                    name: name,
                    onHome: () => _backToHome(context),
                  ),
                  _ => _Processing(key: const ValueKey('processing'), amount: amount, name: name),
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Processing extends StatelessWidget {
  final Money amount;
  final String name;

  const _Processing({super.key, required this.amount, required this.name});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Semantics(
        liveRegion: true,
        child: FullScreenMessage(
          iconBackground: c.infoBackground,
          icon: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: 104.r,
                child: CircularProgressIndicator(strokeWidth: 4, color: c.primary, backgroundColor: c.infoBackground),
              ),
              FhLogo(height: 48.r, color: c.primary),
            ],
          ),
          title: context.tr('processing_title'),
          message: context.tr('processing_message',
            namedArgs: {
              'amount': context.money(amount, decimals: false),
              'name': name,
            },
          ),
        ),
      ),
    );
  }
}

class _Success extends StatelessWidget {
  final TopUpTransactionResponse transaction;
  final BeneficiaryResponse? beneficiary;
  final VoidCallback onHome;

  const _Success({super.key, required this.transaction, required this.beneficiary, required this.onHome});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = transaction;
    final b = beneficiary;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(18.w, 48.h, 18.w, 16.h),
            children: [
              FullScreenMessage(
                iconBackground: c.successBackground,
                ringColor: const Color(0xFFF0FAF5),
                icon: Icon(Icons.check_rounded, size: 44.sp, color: c.success),
                title: context.tr('success_title'),
                message: context.tr('success_message',
                  namedArgs: {'amount': context.money(t.amount, decimals: false), 'name': b?.nickname ?? ''},
                ),
              ),
              22.verticalSpace,
              SummaryCard(
                rows: [
                  SummaryRow(context.tr('beneficiary'), '${b?.nickname ?? ''} · ${b?.phoneNumber.formattedLocalPhone ?? ''}'),
                  SummaryRow(context.tr('amount'), context.money(t.amount)),
                  SummaryRow(context.tr('fee'), context.money(t.fee)),
                  SummaryRow(context.tr('total_paid'), context.money(t.total)),
                  SummaryRow(context.tr('reference'), t.reference),
                  if (t.balanceAfter != null) SummaryRow(context.tr('new_balance'), context.money(t.balanceAfter!)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
          child: Column(
            children: [
              AppButton(text: context.tr('back_to_home'), onPressed: onHome),
              10.verticalSpace,
              AppButton.ghost(
                text: context.tr('top_up_again'),
                onPressed: () {
                  context.read<TopUpBloc>().add(const TopUpRestarted());
                  Navigator.of(context).popUntil((route) => route.settings.name == Routes.topUpAmountScreen);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  final Failure? failure;
  final Money amount;
  final String name;
  final VoidCallback onHome;

  const _Failure({
    super.key,
    required this.failure,
    required this.amount,
    required this.name,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final failure = this.failure;
    final args = {
      'amount': context.money(amount, decimals: false),
      'name': name,
    };
    final message = switch (failure) {
      // We can't know if the server got it: the idempotency key makes a retry safe.
      NetworkFailure() => context.tr('failed_message_network', namedArgs: args),
      LimitFailure() || ValidationFailure() => '${context.tr('failed_message_rejected', namedArgs: args)} ${failure!.message}',
      _ => context.tr('failed_message', namedArgs: args),
    };
    final detail = failure?.detail;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: FullScreenMessage(
                iconBackground: c.errorBackground,
                ringColor: const Color(0xFFFDF3F3),
                icon: Icon(Icons.close_rounded, size: 44.sp, color: c.error),
                title: context.tr('failed_title'),
                message: message,
                below: detail == null
                    ? null
                    : Padding(
                        padding: EdgeInsets.only(top: 18.h),
                        child: InfoBanner(tone: BannerTone.error, icon: Icons.info_outline_rounded, message: detail),
                      ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
          child: Column(
            children: [
              AppButton(
                text: context.tr('try_again'),
                icon: Icons.refresh_rounded,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              10.verticalSpace,
              AppButton.ghost(text: context.tr('back_to_home'), onPressed: onHome),
            ],
          ),
        ),
      ],
    );
  }
}
