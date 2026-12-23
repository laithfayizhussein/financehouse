import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/presentation/screens/add_beneficiary/add_beneficiary_screen.dart';
import 'package:financehouse/presentation/screens/add_beneficiary/cubit/add_beneficiary_cubit.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/main/main_screen.dart';
import 'package:financehouse/presentation/screens/scenario_guide/scenario_guide_screen.dart';
import 'package:financehouse/presentation/screens/top_up/bloc/top_up_bloc.dart';
import 'package:financehouse/presentation/screens/top_up/choose_amount_screen.dart';
import 'package:financehouse/presentation/screens/top_up/review_top_up_screen.dart';
import 'package:financehouse/presentation/screens/top_up/top_up_launcher.dart';
import 'package:financehouse/presentation/screens/top_up/top_up_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRouter {
  Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.addBeneficiaryScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final beneficiaries = context.read<BeneficiariesBloc>().state;
            return BlocProvider(
              create: (_) => AddBeneficiaryCubit(active: beneficiaries.items, maxActive: beneficiaries.maxActive),
              child: const AddBeneficiaryScreen(),
            );
          },
        );

      case Routes.topUpAmountScreen:
        final args = settings.arguments as TopUpArgs? ?? const TopUpArgs();
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => BlocProvider(
            create: (context) {
              final inputs = TopUpLauncher.inputsOf(context);
              final bloc = TopUpBloc();
              if (inputs != null) bloc.add(TopUpStarted(inputs: inputs, beneficiary: args.beneficiary));
              return bloc;
            },
            child: ChooseAmountScreen(startWithPicker: args.beneficiary == null),
          ),
        );

      // The flow's bloc is shared by passing it as the route argument.
      case Routes.topUpReviewScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider.value(value: settings.arguments! as TopUpBloc, child: const ReviewTopUpScreen()),
        );

      case Routes.topUpResultScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider.value(value: settings.arguments! as TopUpBloc, child: const TopUpResultScreen()),
        );

      case Routes.scenarioGuideScreen:
        return MaterialPageRoute(settings: settings, builder: (_) => const ScenarioGuideScreen());

      case Routes.mainScreen:
      default:
        return MaterialPageRoute(
          settings: const RouteSettings(name: Routes.mainScreen),
          builder: (_) => const MainScreen(),
        );
    }
  }
}
