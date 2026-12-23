import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/presentation/widgets/app_button.dart';
import 'package:financehouse/presentation/widgets/full_screen_message.dart';
import 'package:financehouse/utils/extensions/failure_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Design 4.6: first load failed and nothing is cached.
class ErrorView extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;

  const ErrorView({super.key, this.failure, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: FullScreenMessage(
                icon: Icon(
                  failure is NetworkFailure ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
                  size: 44.sp,
                  color: c.primary,
                ),
                iconBackground: c.infoBackground,
                title: context.tr('error_load_title'),
                message: failure is NetworkFailure
                    ? context.tr('error_load_message')
                    : (failure?.message ?? context.tr('error_load_message')),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 22.h),
          child: AppButton(text: context.tr('try_again'), icon: Icons.refresh_rounded, onPressed: onRetry),
        ),
      ],
    );
  }
}
