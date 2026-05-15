import 'dart:developer';

import 'package:flutter/foundation.dart';

abstract class LoggerUtil {
  static void logs(dynamic logs) {
    if (kDebugMode) {
      log(logs.toString());
    }
  }
}
