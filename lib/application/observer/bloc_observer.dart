import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    log(
      'The state was: ${change.currentState.runtimeType}'
      ' and became: ${change.nextState.runtimeType}',
      name: "BlocObserver",
    );
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    log(" [On Error] ${error.toString()}", name: "BlocObserver");
  }

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    log("[On Create] ${bloc.toString()}", name: "BlocObserver");
  }
}
