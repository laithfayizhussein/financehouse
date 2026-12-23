import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/style/app_color.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/utils/extensions/format_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "You're offline · showing data from 9:12 AM" (design 4.5).
class OfflineBar extends StatelessWidget {
  /// Pads for the status bar when the bar is the top-most widget.
  final bool includeTopInset;

  const OfflineBar({super.key, this.includeTopInset = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, state) {
        final synced = state.lastSyncedAt;
        final text = synced == null
            ? context.tr('offline_bar')
            : context.tr('offline_bar_since', namedArgs: {'time': DateFormatter.clock(synced, context.locale.languageCode)});
        return AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: state.isOffline
              ? Semantics(
                  liveRegion: true,
                  child: Container(
                    width: double.infinity,
                    color: context.colors.offlineBar,
                    padding: EdgeInsets.fromLTRB(
                      18.w,
                      8.h + (includeTopInset ? MediaQuery.paddingOf(context).top : 0),
                      18.w,
                      8.h,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.wifi_off_rounded, size: 14.sp, color: Colors.white),
                        8.horizontalSpace,
                        Expanded(
                          child: Text(
                            text,
                            style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        );
      },
    );
  }
}
