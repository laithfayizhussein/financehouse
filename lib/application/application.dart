import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/app_router.dart';
import 'package:financehouse/application/constant/app_strings.dart';
import 'package:financehouse/application/constant/routes.dart';
import 'package:financehouse/application/navigator/app_navigator.dart';
import 'package:financehouse/application/style/theme.dart';
import 'package:financehouse/presentation/screens/beneficiaries/bloc/beneficiaries_bloc.dart';
import 'package:financehouse/presentation/screens/history/bloc/history_bloc.dart';
import 'package:financehouse/presentation/screens/home/cubit/recent_top_ups_cubit.dart';
import 'package:financehouse/presentation/screens/main/main_tab_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/connectivity/connectivity_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/top_up_options/top_up_options_cubit.dart';
import 'package:financehouse/presentation/shared_blocs/user/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Application extends StatelessWidget {
  const Application({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 760),
      minTextAdapt: true,
      builder: (context, _) => MultiBlocProvider(
        // App-wide state: every tab and the top-up flow read from these.
        providers: [
          BlocProvider(create: (_) => ConnectivityCubit()),
          BlocProvider(create: (_) => UserCubit()),
          BlocProvider(create: (_) => TopUpOptionsCubit()),
          BlocProvider(create: (_) => BeneficiariesBloc()),
          BlocProvider(create: (_) => RecentTopUpsCubit()),
          BlocProvider(create: (_) => HistoryBloc()),
          BlocProvider(create: (_) => MainTabCubit()),
        ],
        child: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: MaterialApp(
            navigatorKey: AppNavigator.navigatorKey,
            scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
            debugShowCheckedModeBanner: false,
            title: AppStrings.appName,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: getTheme(context.locale),
            initialRoute: Routes.mainScreen,
            onGenerateRoute: AppRouter().generateRoute,
          ),
        ),
      ),
    );
  }
}
