import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:financehouse/presentation/screens/add_beneficiary/cubit/add_beneficiary_cubit.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/app_text_field.dart';
import 'package:financehouse/presentation/widgets/info_banner.dart';
import 'package:financehouse/presentation/widgets/offline_bar.dart';
import 'package:financehouse/presentation/widgets/page_app_bar.dart';
import 'package:financehouse/utils/extensions/failure_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 2.2 and 2.3.
class AddBeneficiaryScreen extends StatelessWidget {
  const AddBeneficiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddBeneficiaryCubit>();
    final isOffline = context.select((ConnectivityCubit c) => c.state.isOffline);

    return BlocListener<AddBeneficiaryCubit, AddBeneficiaryState>(
      listenWhen: (p, c) => p.status != c.status && c.status == AddBeneficiaryStatus.success,
      listener: (context, state) {
        context.read<BeneficiariesBloc>().add(BeneficiaryAddedEvent(state.created!));
        showAppSnackBar(context, context.tr('beneficiary_added', namedArgs: {'name': state.created!.nickname}));
        Navigator.of(context).pop();
      },
      child: Scaffold(
        body: Column(
          children: [
            const OfflineBar(includeTopInset: true),
            Expanded(
              child: SafeArea(
                top: !isOffline,
                child: BlocBuilder<AddBeneficiaryCubit, AddBeneficiaryState>(
                  builder: (context, state) => Column(
                    children: [
                      PageAppBar(title: context.tr('add_beneficiary')),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.symmetric(horizontal: 18.w),
                          children: [
                            AppTextField(
                              label: context.tr('nickname'),
                              hint: context.tr('nickname_hint'),
                              onChanged: cubit.nicknameChanged,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [LengthLimitingTextInputFormatter(40)],
                              helper: context.tr('nickname_helper'),
                              error: _nicknameError(context, state),
                              counter: '${state.nicknameLength} / ${NicknameValidator.maxLength}',
                              counterIsError: state.isNicknameTooLong,
                            ),
                            AppTextField(
                              label: context.tr('uae_mobile_number'),
                              hint: '50 123 4567',
                              onChanged: cubit.phoneChanged,
                              keyboardType: TextInputType.phone,
                              textDirection: TextDirection.ltr,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                                LengthLimitingTextInputFormatter(13),
                              ],
                              onSubmitted: (_) => cubit.submit(),
                              prefix: const Text(
                                '🇦🇪 +971',
                                textDirection: TextDirection.ltr,
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              helper: context.tr('phone_helper'),
                              error: state.showPhoneError && !state.isPhoneValid ? context.tr('phone_invalid') : null,
                            ),
                            if (state.duplicateOf != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: InfoBanner(
                                  tone: BannerTone.error,
                                  message: context.tr('duplicate_number', namedArgs: {'name': state.duplicateOf!.nickname}),
                                ),
                              ),
                            if (state.submitFailure != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: InfoBanner(tone: BannerTone.error, message: state.submitFailure!.message),
                              ),
                            if (isOffline)
                              InfoBanner(tone: BannerTone.info, message: context.tr('offline_action_disabled'))
                            else if (state.slotsLeft == 1)
                              InfoBanner(tone: BannerTone.info, message: context.tr('last_free_slot')),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
                        child: AppButton(
                          text: context.tr('save_beneficiary'),
                          isLoading: state.isSubmitting,
                          onPressed: state.isValid && !isOffline ? cubit.submit : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _nicknameError(BuildContext context, AddBeneficiaryState state) {
    // Going over 20 shows at once; "required" waits for the debounce.
    if (state.isNicknameTooLong) return context.tr('nickname_too_long');
    if (state.showNicknameError && state.nicknameError == NicknameError.empty) return context.tr('nickname_required');
    return null;
  }
}
