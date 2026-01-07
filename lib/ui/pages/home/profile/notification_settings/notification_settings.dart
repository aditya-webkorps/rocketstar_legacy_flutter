import 'dart:async';

import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/ui/pages/home/profile/profile_details/profile_details.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/ui/pages/home/profile/notification_settings/notification_settings_styles.dart';

class NotificationSettings extends StatefulWidget {
  final GlobalKey<ProfileDetailsState> profileDetailKey;
  final Function(bool, String) showLoadingFn;

  NotificationSettings({
    required Key key,
    required this.showLoadingFn,
    required this.profileDetailKey,
  }) : super(key: key);

  @override
  NotificationSettingsState createState() => NotificationSettingsState();
}

class NotificationSettingsState extends State<NotificationSettings> {
  StreamSubscription? userInfoStrem;
  UserPersonal? userInfo;
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  bool emailNotificationStatus = false;
  bool phoneNumberNotificationStatus = false;
  bool pushNotificationStatus = false;
  bool phoneNumberIsValid = false;
  final NotificationSettingsStyles _styles = NotificationSettingsStyles();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance!.addPostFrameCallback((timeStamp) {
      widget.profileDetailKey.currentState?.phoneNumberTextEditingController
          .addListener(() {
        phoneNumberIsValid = (widget.profileDetailKey.currentState?.userInfo
                    ?.phoneNumber?.isNotEmpty ??
                false) &&
            widget.profileDetailKey.currentState
                    ?.phoneNumberTextEditingController.text ==
                widget.profileDetailKey.currentState?.userInfo?.phoneNumber;
        if (mounted) setState(() {});
      });
    });

    // Get stored data.
    getPushNotificationStatus();

    // Start listnening user info stream.
    userInfoStrem =
        AppModel().user.userPersonalStream.listen((UserPersonal? _userInfo) {
      userInfo = _userInfo;
      phoneNumberNotificationStatus = userInfo?.isPhoneEnabled ?? false;
      emailNotificationStatus = userInfo?.isEmailEnabled ?? false;
      if (mounted) setState(() {});
    });
  }

  Future getPushNotificationStatus() async {
    bool? status = await AppModel().onesignal.getPushNotificationStatus();
    if (status != null && mounted)
      setState(() => pushNotificationStatus = status);
  }

  @override
  void dispose() {
    userInfoStrem?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: _styles.contentMarginHorizontal,
      child: Column(
        children: <Widget>[
          header(),
          emailSection(),
          _styles.divider,
          phoneNumberSection(),
          _styles.divider,
          pushNotification(),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: _styles.headerPaddingVertical,
      child: Row(
        children: [
          Expanded(
            child: Text(
              locals.notificationSettings,
              textAlign: TextAlign.start,
              style: Theme.of(context).primaryTextTheme.headlineMedium,
            ),
          ),
        ],
      ),
    );
  }

  UserPersonal getUser() {
    return UserPersonal(
      firstName: userInfo!.firstName,
      lastName: userInfo!.lastName,
      isEmailEnabled: emailNotificationStatus,
      isPhoneEnabled: phoneNumberNotificationStatus,
      phoneNumber: userInfo!.phoneNumber,
    );
  }

  Widget emailSection() {
    return Container(
      height: _styles.switcherSectionHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(locals.emailAddress,
              style: Theme.of(context).primaryTextTheme.bodySmall),
          Switch(
            value: emailNotificationStatus,
            activeColor: Theme.of(context).primaryColor,
            onChanged: (bool value) {
              if (mounted) setState(() => emailNotificationStatus = value);
            },
          ),
        ],
      ),
    );
  }

  Widget pushNotification() {
    return Container(
      height: _styles.switcherSectionHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.pushNotification,
            style: Theme.of(context).primaryTextTheme.bodySmall,
          ),
          Switch(
            value: pushNotificationStatus,
            activeColor: Theme.of(context).primaryColor,
            onChanged: (bool value) async {
              if (mounted) setState(() => pushNotificationStatus = value);
              await AppModel()
                  .onesignal
                  .changePushNotificationStatus(pushNotificationStatus);
            },
          ),
        ],
      ),
    );
  }

  Widget phoneNumberSection() {
    return Container(
      height: _styles.switcherSectionHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Text(
            locals.phoneNumber,
            style: Theme.of(context).primaryTextTheme.bodySmall,
          ),
          Switch(
            value: phoneNumberNotificationStatus,
            activeColor: Theme.of(context).primaryColor,
            onChanged: phoneNumberIsValid
                ? (bool value) {
                    if (mounted)
                      setState(() => phoneNumberNotificationStatus = value);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
