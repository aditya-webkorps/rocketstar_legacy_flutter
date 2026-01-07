import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FilestackFlutter {
  static const String _channelName = "filestack_flutter";
  static const MethodChannel _channel = const MethodChannel(_channelName);
  static Function(Map?)? _uploadStatusReceiver;

  FilestackFlutter() {
    _channel.setMethodCallHandler(_platformCallHandler);
  }

  Future<void> launch({
    Map? map,
    required Function(Map?) uploadStatusReceiver,
  }) async {
    if (map != null) {
      _uploadStatusReceiver = uploadStatusReceiver;
      await _channel.invokeMethod('launchFilestack', map);
    }
  }

  static Future _platformCallHandler(MethodCall call) async {
    switch (call.method) {
      case "uploadStatusReceiver":
        if (call.arguments != null && _uploadStatusReceiver != null) {
          _uploadStatusReceiver!(call.arguments);
        }
        break;
      default:
        debugPrint('Unknown method ${call.method} ');
    }
  }
}
