import 'dart:async';

import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/history/bloc/history_bloc.dart';
import 'package:financehouse/presentation/screens/home/cubit/recent_top_ups_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reloads every shared bloc: first launch, pull-to-refresh, back online.
abstract final class AppRefresher {
  static Future<void> refreshAll(BuildContext context) {
    final user = context.read<UserCubit>();
    final options = context.read<TopUpOptionsCubit>();
    final recent = context.read<RecentTopUpsCubit>();
    final beneficiariesDone = Completer<void>();
    final historyDone = Completer<void>();
    context.read<BeneficiariesBloc>().add(LoadBeneficiariesEvent(completer: beneficiariesDone));
    context.read<HistoryBloc>().add(HistoryRefreshed(completer: historyDone));
    return Future.wait([user.load(), options.load(), recent.load(), beneficiariesDone.future, historyDone.future]);
  }

  /// After a failed top-up: make sure balance and usage are current before
  /// the user tries again.
  static Future<void> refreshBalanceAndUsage(BuildContext context) {
    final user = context.read<UserCubit>();
    final options = context.read<TopUpOptionsCubit>();
    context.read<BeneficiariesBloc>().add(const LoadBeneficiariesEvent());
    return Future.wait([user.load(), options.load()]);
  }
}
