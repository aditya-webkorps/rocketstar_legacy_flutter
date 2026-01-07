import 'dart:io';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

/// Contains actions specific for `UserResponse`.
/// `UserResponse` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Onesignal {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();

  Future initialize() async {
    final Map<Permission, PermissionStatus> status =
        await [Permission.location].request();
    final bool _hasPermission =
        (status[Permission.location]?.isGranted ?? false) ||
            (status[Permission.location]?.isLimited ?? false);
    if (!_hasPermission) return;

    OneSignal.Debug.setLogLevel(OSLogLevel.none);

    // Initialize Onesignal.
    OneSignal.initialize("3b3f78f3-989c-4122-912c-c1ddcea030f1");

    // Set notification handler.
    OneSignal.Notifications.addClickListener((event) {
      debugPrint(
          "Received notification: - -- -  \n${event.notification.notificationId}");
    });

    // Listen subscription changes.
    OneSignal.User.pushSubscription.addObserver((changes) {
      debugPrint("SUBSCRIPTION STATE CHANGED: -- ${changes.current.id}");
    });

    // Prompt push notification.
    bool _accepted = await OneSignal.Notifications.requestPermission(true);

    if (!_accepted && Platform.isIOS) return;

    // Get subscription state.
    String? pushToken = OneSignal.User.pushSubscription.id;

    // If device has been registered and push token exists.
    if (pushToken != null) {
      // Add device for push notification.
      await _boldCastAPI.users
          .addDeviceForPushNotification(token: pushToken);
    }
  }

  Future changePushNotificationStatus(bool? value) async {
    // Get push notificatuion subscription status.
    bool? status = await getPushNotificationStatus();

    if (value != null) status = value;

    // Change subsciption.
    if (status != null) {
      if (status) {
        await OneSignal.User.pushSubscription.optIn();
      } else {
        await OneSignal.User.pushSubscription.optOut();
      }
      debugPrint('pushNotificationEnabled --- $status');
    }
  }

  Future<bool?> getPushNotificationStatus() async {
    // Get subscription state.
    bool? isSubscribed = OneSignal.User.pushSubscription.optedIn;

    // Return subscription status.
    return isSubscribed;
  }

  Future<void> logout() async {
    // OneSignal 5.0+ - remove email (requires email parameter)
    // Note: This may need to be updated based on actual usage
    // await OneSignal.User.removeEmail(email);
  }
}
