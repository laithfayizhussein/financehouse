import 'package:flutter/material.dart';

class AppNavigator {
  AppNavigator._(); // Prevent instantiation

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Navigate to route
  static Future<dynamic>? push(String routeName, {Object? arguments}) {
    return navigatorKey.currentState?.pushNamed(routeName, arguments: arguments);
  }

  /// Replace all routes (used for logout)
  static Future<dynamic>? pushAndRemoveAll(String routeName) {
    return navigatorKey.currentState?.pushNamedAndRemoveUntil(routeName, (route) => false);
  }

  /// Pop screen
  static void pop() {
    navigatorKey.currentState?.pop();
  }

  static Future<T?> pushNamedCtx<T>(BuildContext context, String routeName, {Object? arguments}) async {
    ScaffoldMessenger.of(context).clearSnackBars();

    final result = await Navigator.of(context).pushNamed<T>(routeName, arguments: arguments);

    return result;
  }

  static void popCtx<T>(BuildContext context, {T? result}) async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();

    Navigator.of(context).pop<T>(result);
  }
}
