// ignore_for_file: avoid_redundant_argument_values

import 'package:bulao_app/src/utils/logger_util.dart';
import 'package:bulao_app/src/utils/navigation_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

abstract class LoadingDialog {
  static void show(BuildContext context, {String? text}) {
    const forceFullyBackEnable = kDebugMode;
    showDialog(
      context: context,
      barrierDismissible: forceFullyBackEnable,
      builder: (_) => PopScope(
        canPop: forceFullyBackEnable,
        child: GestureDetector(
          onTap: () {
            if (forceFullyBackEnable) {
              NavigationUtil.pop(context, previousScreen: 'loadingDialog');
            }
          },
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  static void hide(BuildContext context, {String? text}) {
    LoggerUtil.logs('popping from: $text');
    Navigator.of(context).pop();
  }

  static Widget circularProgressIndicator() {
    return const Center(
      child: SizedBox(
        height: 30,
        width: 30,
        child: CircularProgressIndicator(),
      ),
    );
  }
}
