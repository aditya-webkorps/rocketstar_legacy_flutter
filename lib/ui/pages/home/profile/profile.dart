import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/ui/pages/home/profile/profile_styles.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/pages/home/profile/notification_settings/notification_settings.dart';
import 'package:boldcast_v3/ui/pages/home/profile/profile_details/profile_details.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserPersonal? userPersonalInfo;
  bool isLoading = false;
  final TextEditingController textEditingController = TextEditingController();
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  late StreamSubscription userInfoStream;
  final GlobalKey<ProfileDetailsState> profileDetailKey =
      GlobalKey<ProfileDetailsState>();
  final GlobalKey<NotificationSettingsState> notificationSettingsKey =
      GlobalKey<NotificationSettingsState>();
  final ProfileStyles _styles = ProfileStyles();

  @override
  void initState() {
    super.initState();
    userInfoStream =
        AppModel().user.userPersonalStream.listen((UserPersonal? _userInfo) {
      if (_userInfo == null && mounted) {
        setState(() {
          isLoading = true;
        });
      } else {
        if (mounted) {
          setState(() {
            userPersonalInfo = _userInfo;
            isLoading = false;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    userInfoStream.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(ignoreViewProfileAction: true),
      appBar: PreferredSize(
        preferredSize: Size(
            MediaQuery.of(context).size.width, _styles.appbarPreferredHeight),
        child: TopBar(),
      ),
      body: Stack(
        children: <Widget>[
          NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                automaticallyImplyLeading: false,
                actions: <Widget>[Container()],
                expandedHeight: _styles.headerHeight,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: pageHeader(),
                ),
              ),
            ],
            body: ListView(
              padding: _styles.profileSectionPadding,
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              children: [
                ProfileDetails(
                  showLoadingFn: showLoadingFn,
                  key: profileDetailKey,
                ),
                const Divider(),
                NotificationSettings(
                    showLoadingFn: showLoadingFn,
                    key: notificationSettingsKey,
                    profileDetailKey: profileDetailKey),
                saveButton(),
                changePasswordButton(),
              ],
            ),
          ),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  Widget changePasswordButton() {
    return CupertinoButton(
      child: Text(
        locals.changePassword,
        style: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).primaryColor),
      ),
      color: Theme.of(context).scaffoldBackgroundColor,
      pressedOpacity: AppThemes.OPACITY_MIDDLE,
      onPressed: () async {
        // Show loading.
        setState(() {
          isLoading = true;
        });
        // Change password request.
        await AppModel().user.changePassword();

        // Show loading.
        setState(() {
          isLoading = false;
        });
      },
    );
  }

  Widget saveButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width:
              MediaQuery.of(context).size.width * _styles.saveButtonWidthFactor,
          margin: _styles.saveButtonMarginTop,
          child: CupertinoButton(
            child: Text(
              locals.save.toUpperCase(),
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  fontWeight: AppThemes.FONTWEIGHT_BOLD),
            ),
            color: Theme.of(context).primaryColor,
            borderRadius: _styles.mainBorderRadius,
            pressedOpacity: AppThemes.OPACITY_MIDDLE,
            onPressed: !isLoading
                ? () async {
                    // Show loading.
                    setState(() {
                      isLoading = true;
                    });

                    // Combine Profile and notification changes.
                    UserPersonal? _profileChanges =
                        profileDetailKey.currentState?.getUser();
                    UserPersonal? _notificationChanges =
                        notificationSettingsKey.currentState?.getUser();

                    if (_profileChanges != null) {
                      _profileChanges.isEmailEnabled =
                          _notificationChanges?.isEmailEnabled ?? false;
                      _profileChanges.isPhoneEnabled =
                          _notificationChanges?.isPhoneEnabled ?? false;

                      // Update user info.
                      await AppModel()
                          .user
                          .updateUserInfo(user: _profileChanges);
                    }

                    // Hide loading.
                    setState(() {
                      isLoading = false;
                    });
                  }
                : null,
          ),
        ),
      ],
    );
  }

  Future showLoadingFn(bool status, String origin) async {
    if (status && mounted) {
      Future.delayed(Duration.zero, () {
        setState(() {
          isLoading = true;
        });
      });
    } else if (!status && mounted) {
      Future.delayed(Duration.zero, () {
        setState(() {
          isLoading = false;
        });
      });
    }
  }

  Widget pageHeader() {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: EdgeInsets.symmetric(
        horizontal: DynamicSize.margin(
          screenWidth: MediaQuery.of(context).size.width,
          margin: _styles.headerMarginHorizontal,
        ),
      ),
      decoration: BoxDecoration(
        gradient: AppThemes.horizontalGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: _styles.headerCardBorderRadius,
          bottomRight: _styles.headerCardBorderRadius,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          headerImage(),
          headerName(),
        ],
      ),
    );
  }

  Widget headerName() {
    return Container(
      margin: _styles.headerNameVerticalMargin,
      child: Text(
        userPersonalInfo?.firstName != null
            ? '${userPersonalInfo!.firstName} ${userPersonalInfo!.lastName}'
            : '',
        style: Theme.of(context)
            .primaryTextTheme
            .headlineLarge
            ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
      ),
    );
  }

  Widget headerImage() {
    final num imageSize = DynamicSize.accountImageSize(
      size: _styles.headerImageSize,
      screenWidth: MediaQuery.of(context).size.width,
    );
    return Container(
      width: imageSize as double?,
      height: imageSize as double?,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context)
            .secondaryHeaderColor
            .withOpacity(AppThemes.OPACITY_LOW),
      ),
      child: userPersonalInfo?.picture?.isNotEmpty ?? false
          ? ClipRRect(
              borderRadius: _styles.mainBorderRadius,
              child: Image.network(userPersonalInfo!.picture!),
            )
          : Container(),
    );
  }
}
