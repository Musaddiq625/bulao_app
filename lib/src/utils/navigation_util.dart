import 'package:bulao_app/src/utils/logger_util.dart';
import 'package:flutter/material.dart';

abstract class NavigationUtil {
  static Future<dynamic> push<T>(
    BuildContext context,
    String routeName, {
    required String previousScreen,
    dynamic args,
  }) {
    LoggerUtil.logs('push to $routeName from $previousScreen');
    FocusManager.instance.primaryFocus?.unfocus();
    
    return Navigator.pushNamed(context, routeName, arguments: args);
  }

  static Future<dynamic> pushReplace<T>(
    BuildContext context,
    String routeName, {
    required String previousScreen,
    dynamic args,
  }) {
    LoggerUtil.logs('pushReplace to $routeName from $previousScreen');
    FocusManager.instance.primaryFocus?.unfocus();
    
    return Navigator.pushReplacementNamed(context, routeName, arguments: args);
  }

  static Future<dynamic> popAllAndPush<T>(
    BuildContext context,
    String routeName, {
    required String previousScreen,
    dynamic args,
  }) {
    LoggerUtil.logs('popAllAndPush to $routeName from $previousScreen');
    FocusManager.instance.primaryFocus?.unfocus();
    
    return Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false, arguments: args);
  }

  static void pop(
    BuildContext context, {
    required String previousScreen,
    dynamic args,
  }) {
    LoggerUtil.logs('pop from $previousScreen');
    FocusManager.instance.primaryFocus?.unfocus();
    
    Navigator.pop(context, args);
  }
}
