import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/app_initializer.dart';
import 'package:financehouse/application/configure_dependency.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_inputs.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/widgets/app_bottom_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopUpArgs {
  final BeneficiaryResponse? beneficiary;

  const TopUpArgs({this.beneficiary});
}

/// Entry point to the top-up flow from any screen.
abstract final class TopUpLauncher {
  static void start(BuildContext context, {BeneficiaryResponse? beneficiary}) {
    if (context.read<ConnectivityCubit>().state.isOffline) {
      showAppSnackBar(context, context.tr('offline_action_disabled'));
      return;
    }
    if (inputsOf(context) == null) {
      showAppSnackBar(context, context.tr('error_still_loading'));
      return;
    }
    Navigator.of(context).pushNamed(Routes.topUpAmountScreen, arguments: TopUpArgs(beneficiary: beneficiary));
  }

  /// Current shared data for the flow, or null while the user is loading.
  static TopUpInputs? inputsOf(BuildContext context) {
    final user = getIt<AppSession>().user;
    if (user == null) return null;
    final options = context.read<TopUpOptionsCubit>().state;
    return TopUpInputs(
      user: user,
      policy: options.policy,
      usage: options.usage,
      beneficiaries: context.read<BeneficiariesBloc>().state.items,
    );
  }
}
