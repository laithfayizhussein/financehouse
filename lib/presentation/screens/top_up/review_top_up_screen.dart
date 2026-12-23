import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/application/style/text_style.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_bloc.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/offline_bar.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/presentation/widgets/summary_card.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 3.3.
class ReviewTopUpScreen extends StatelessWidget {
  const ReviewTopUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isOffline = context.select((ConnectivityCubit c) => c.state.isOffline);
    return Scaffold(
      body: Column(
        children: [
          const OfflineBar(includeTopInset: true),
          Expanded(
            child: SafeArea(
              top: !isOffline,
              child: BlocBuilder<TopUpBloc, TopUpState>(
                builder: (context, _) {
                  final bloc = context.read<TopUpBloc>();
                  final b = bloc.beneficiary;
                  final summary = bloc.summary;
                  if (b == null || summary == null) return const SizedBox.shrink();
                  final c = context.colors;
                  return Column(
                    children: [
                      PageAppBar(title: context.tr('review_top_up')),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.symmetric(horizontal: 18.w),
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 10.h, bottom: 18.h),
                              child: Column(
                                children: [
                                  Text(context.tr('you_are_sending').toUpperCase(), style: context.label),
                                  2.verticalSpace,
                                  Text(context.money(summary.amount), style: context.amount.copyWith(fontSize: 36.sp)),
                                  Text.rich(
                                    TextSpan(
                                      text: '${context.tr('to')} ',
                                      children: [
                                        TextSpan(
                                          text: b.nickname,
                                          style: TextStyle(color: c.ink, fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(text: ' · ${b.phoneNumber.formattedPhone}'),
                                      ],
                                    ),
                                    style: TextStyle(fontSize: 13.sp, color: c.muted),
                                  ),
                                ],
                              ),
                            ),
                            SummaryCard(
                              rows: [
                                SummaryRow(context.tr('top_up_amount'), context.money(summary.amount)),
                                SummaryRow(context.tr('service_fee'), context.money(summary.fee)),
                                SummaryRow(context.tr('total_deducted'), context.money(summary.total), isTotal: true),
                              ],
                            ),
                            10.verticalSpace,
                            SummaryCard(
                              rows: [
                                SummaryRow(context.tr('balance_after'), context.money(summary.balanceAfter)),
                                SummaryRow(
                                  context.tr('left_for_name_this_month', namedArgs: {'name': b.nickname}),
                                  context.money(summary.remainingForBeneficiaryAfter, decimals: false),
                                ),
                                SummaryRow(
                                  context.tr('left_for_all_this_month'),
                                  context.money(summary.remainingTotalAfter, decimals: false),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
                        child: AppButton(
                          text: context.tr('confirm_and_pay',
                            namedArgs: {'amount': context.money(summary.total, decimals: false)},
                          ),
                          // Locked while processing: never sent twice.
                          isLoading: bloc.isProcessing,
                          onPressed: bloc.canContinue && !isOffline
                              ? () {
                                  bloc.add(const TopUpSubmitted());
                                  Navigator.of(context).pushNamed(Routes.topUpResultScreen, arguments: bloc);
                                }
                              : null,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
