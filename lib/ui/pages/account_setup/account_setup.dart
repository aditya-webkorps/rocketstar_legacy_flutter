import 'dart:async';
import 'dart:ui';

import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/account_setup/account_setup_styles.dart';
import 'package:boldcast_v3/model/user_invitations.dart';

class AccountSetupPage extends StatefulWidget {
  @override
  _AccountSetupPageState createState() => _AccountSetupPageState();
}

class _AccountSetupPageState extends State<AccountSetupPage> {
  bool isLoading = true;
  final AccountSetupStyles _styles = AccountSetupStyles();

  List<UserInvitation?> invitations = [];
  late StreamSubscription invitationsStreamSubscription;

  @override
  void initState() {
    super.initState();

    // Listen playlist stream.
    invitationsStreamSubscription = AppModel()
        .user
        .userInvitationsStream
        .listen((List<UserInvitation?> _invitations) {
      if (mounted) {
        setState(() {
          invitations = _invitations;
        });
      }
    });

    isLoading = false;
    AppModel().ui.changePage(newPage: AppRoutes.accountSetup);
  }

  @override
  void dispose() {
    this.invitationsStreamSubscription.cancel();
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.accountSetup);
    super.dispose();
  }

  // WebViewController webViewController;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: appBar() as PreferredSizeWidget?,
        body: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Image.asset(AppImages.loginBg, width: _styles.loginBackground)
              ],
            ),
            _createMessage(),
            //_createAccountButton(),
          ],
        ),
      ),
    );
  }

  Widget _createMessage() {
    return Container(
      margin: _styles.createMessageMargin,
      child: Column(
        children: <Widget>[
          Center(
            child: Text(AppLocalizations.of(context)!.noAccountsMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                      color: Theme.of(context).secondaryHeaderColor,
                    )),
          ),
          _styles.divider,
          if (invitations.isNotEmpty) _viewInvitationsButton(invitations)
        ],
      ),
    );
  }

  Future<void> refreshInvitationsAndAccounts(dynamic _) async {
    AppModel().user.getInvitations();
    AppModel().accounts.getAccounts(firstAddAnEmptyStream: true);
    AppModel().ui.changePage(removeAll: true);
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  Widget _viewInvitationsButton(List<UserInvitation?>? invitations) {
    return Center(
        child: Column(children: <Widget>[
      for (UserInvitation? invitation in invitations ?? [])
        Container(
            padding: _styles.accountNamePadding,
            child: Row(children: <Widget>[
              Expanded(
                child: Text(
                  invitation?.accountName ?? '',
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).secondaryHeaderColor,
                      ),
                ),
              ),
              ClipRRect(
                borderRadius: _styles.buttonBerderRadius,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppThemes.appbarBackgroundGradient,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      hoverColor: Colors.yellow,
                      onTap: () async {
                        if (invitation?.id != null) {
                          // accept invitation
                          AppModel().invitations.acceptInvitation(invitations: [
                            invitation!.id!
                          ]).then(refreshInvitationsAndAccounts);
                        }
                      },
                      child: Container(
                        margin: _styles.buttonMargin,
                        child: Text(
                          AppLocalizations.of(context)!.acceptInvitation,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                                color:
                                    Theme.of(context).scaffoldBackgroundColor,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]))
    ]));
  }

  Widget _createAccountButton() {
    return Center(
      child: ClipRRect(
        borderRadius: _styles.buttonBerderRadius,
        child: Container(
          decoration: BoxDecoration(
            gradient: AppThemes.appbarBackgroundGradient,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              hoverColor: Colors.yellow,
              onTap: () async {
                final UsersResponse<String> data =
                    await AppModel().auth.getToken();
                String url = BoldcastUrls().accountSetup;

                if (data.error?.message == null &&
                    (data.response?.trim().isNotEmpty ?? false)) {
                  url += '?token=${data.response}';
                }
                await launch(
                  url,
                  headers: {'Authorization': ApiHeaders.authorization},
                  forceSafariVC: false,
                  forceWebView: false,
                );
              },
              child: Container(
                margin: _styles.buttonMargin,
                child: Text(
                  AppLocalizations.of(context)!.createNewAccount,
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget appBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appBarHeight),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppThemes.appbarBackgroundGradient,
        ),
        child: AppBar(
          backgroundColor: Colors.transparent,
          title: Image.asset(AppImages.logo, height: _styles.logoHeight),
          centerTitle: true,
          elevation: _styles.appbarElevation,
          actions: <Widget>[trailingIcon()],
        ),
      ),
    );
  }

  Widget trailingIcon() {
    return GestureDetector(
      child: Container(
        margin: _styles.iconsMargin,
        padding: _styles.iconsPadding,
        height: _styles.iconsSize,
        width: _styles.iconsSize,
        decoration: _styles.iconsDecoration,
        child: Image.asset(AppImages.logoutWhite),
      ),
      onTap: AppModel().auth.logout,
    );
  }
}
