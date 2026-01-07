import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/ui/widgets/appbar/appbar_styles.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/user_personal.dart';

class TopBar extends StatefulWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? child;
  final bool isBlack;
  final bool showBackButton;
  final bool needsGoToHomePageWhenAppLogoIsClicked;

  TopBar({
    this.title,
    this.child,
    this.isBlack = true,
    this.showBackButton = false,
    this.needsGoToHomePageWhenAppLogoIsClicked = true,
  });

  @override
  State<StatefulWidget> createState() => _TopBarState();

  @override
  Size get preferredSize {
    final styles = AppBarStyles();
    Size size = Size(window.physicalSize.width, styles.appbarHeight);
    if (AppModel().ui.deviceIsIpad) {
      size = Size(window.physicalSize.width, styles.appbarHeightInIpad);
    }

    return size;
  }
}

class _TopBarState extends State<TopBar> {
  // User info object.
  UserPersonal? userPersonal;

  // Subscription object for user's stream.
  StreamSubscription? userStreamSubscription;

  // Subscription object for workspaces stream.
  StreamSubscription? workspacesStreamSubscription;

  final AppBarStyles styles = AppBarStyles();

  @override
  void initState() {
    initListeners();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    /// `TopBar`'s Initial view.
    Widget? child = Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        appLogo(),
        infoSectionWidget(),
      ],
    );

    // If has another widget, override default.
    if (widget.child != null) child = widget.child;

    // If widget have a slected title, set it into AppBar
    if (widget.title != null) child = titleWidget();

    return Container(
      decoration: BoxDecoration(
        gradient: AppThemes.appbarBackgroundGradient,
      ),
      child: AppBar(
        elevation: styles.appbarElevation,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: child,
        leading: leadingIcon(),
        actions: <Widget>[
          trailingIcon(),
        ],
      ),
    );
  }

  ///
  /// [infoSectionWidget] should return User's selected `account`
  /// and `workspace` in Text.
  ///
  /// This should visible when `TopBar` doesn't have an `child` and
  /// `title` properties.
  ///
  Widget infoSectionWidget() {
    // Get User Account.
    String? _accountName = AppModel().accounts.selectedAccount?.accountName;

    // Get current workspace.
    String? _workspaceName =
        AppModel().workspaces.selectedWorkspace?.workspaceName;

    // User account and workspace names.
    String infoSection = '';

    if (_accountName != null && _workspaceName != null) {
      infoSection = '$_accountName / $_workspaceName';
    }

    return Text(
      infoSection,
      maxLines: styles.userInfoMaxLines,
      textAlign: TextAlign.center,
      style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
            color: Theme.of(context).scaffoldBackgroundColor,
          ) ?? TextStyle(
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
    );
  }

  ///
  /// [appLogo] should return AppLicationmain Logo.
  ///
  Widget appLogo() {
    return GestureDetector(
      onTap: () {
        if (widget.needsGoToHomePageWhenAppLogoIsClicked) {
          AppModel().ui.changePage(removeAll: true);
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.home,
            (_) => false,
          );
        }
      },
      child: Image.asset(
        AppImages.logo,
        height: styles.appLogoHeight,
      ),
    );
  }

  ///
  /// [titleWidget] should return selected `title`.
  ///
  Text titleWidget() {
    return Text(
      widget.title!,
      style: Theme.of(context)
          .primaryTextTheme
          .headlineLarge
          ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
    );
  }

  Widget trailingIcon() {
    return GestureDetector(
      child: Container(
        margin: styles.iconsMargin,
        height: styles.iconsSize,
        width: styles.iconsSize,
        decoration: styles.iconsDecoration,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: userPersonal?.picture ?? '',
            errorWidget: (_, __, ___) => Icon(Icons.menu,
                color: Theme.of(
                        AppKeys.navigatorKey.currentState!.overlay!.context)
                    .scaffoldBackgroundColor),
            placeholder: (_, __) => Icon(Icons.menu,
                color: Theme.of(
                        AppKeys.navigatorKey.currentState!.overlay!.context)
                    .scaffoldBackgroundColor),
          ),
        ),
      ),
      onTap: () {
        Scaffold.of(context).openEndDrawer();
      },
    );
  }

  Widget leadingIcon() {
    if (widget.showBackButton) {
      return BackButton(
        color: Theme.of(context).scaffoldBackgroundColor,
      );
    }
    return Container(
      height: styles.iconsSize,
      width: styles.iconsSize,
      margin: styles.iconsMargin,
      decoration: styles.iconsDecoration,
      child: GestureDetector(
        child: Icon(
          Icons.menu,
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        onTap: () {
          Scaffold.of(context).openDrawer();
        },
      ),
    );
  }

  void initListeners() {
    userStreamSubscription =
        AppModel().user.userPersonalStream.listen((UserPersonal? _user) {
      if (mounted) {
        setState(() {
          userPersonal = _user;
        });
      }
    });

    workspacesStreamSubscription =
        AppModel().workspaces.workspacesStream.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    userStreamSubscription?.cancel();
    workspacesStreamSubscription?.cancel();
    super.dispose();
  }
}
