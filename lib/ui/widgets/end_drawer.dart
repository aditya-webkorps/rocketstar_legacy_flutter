import 'dart:async';

import 'package:boldcast_v3/model/user_invitations.dart';
import 'package:boldcast_v3/ui/widgets/invitations/invitations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/ui/widgets/organizations_and_workspaces.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/model/workspace.dart';

class EndDrawer extends StatefulWidget {
  final String? origin;
  final Function(bool, String)? onWorkspaceChanged;
  final bool ignoreViewProfileAction;
  final int? accountId;
  final int? workspaceId;

  EndDrawer({
    this.origin,
    this.onWorkspaceChanged,
    this.accountId,
    this.ignoreViewProfileAction = false,
    this.workspaceId,
  });

  @override
  State<StatefulWidget> createState() {
    return _EndDrawerState();
  }
}

class _EndDrawerState extends State<EndDrawer> {
  late AppLocalizations locals;
  Function? workspaceChanged;
  int? selectedWorkspaceId;
  bool isLoading = false;

  late StreamSubscription workspacesStream;
  late StreamSubscription accountStream;
  late StreamSubscription userStream;
  late StreamSubscription invitationsStream;

  List<Workspace?> workspaces = [];
  List<Account?> accounts = [];
  List<UserInvitation?> pendingInvitations = [];
  UserPersonal? userPersonal;
  final EndDrawerStyles _styles = EndDrawerStyles();

  @override
  void initState() {
    super.initState();
    getSelectedWorkspace();
    isLoading = false;
    initListeners();
  }

  @override
  Widget build(BuildContext context) {
    _styles.drawerWidthFactor = _styles.drawerMaxWidthFactor;
    if (AppModel().ui.deviceIsIpad) {
      _styles.drawerWidthFactor = _styles.drawerMinWidthFactor;
    }
    return Container(
      width: MediaQuery.of(context).size.width * _styles.drawerWidthFactor,
      child: Drawer(
        child: SafeArea(
          bottom: false,
          child: Container(
            width:
                MediaQuery.of(context).size.width * _styles.drawerWidthFactor,
            height: MediaQuery.of(context).size.height,
            child: ListView(
              children: [
                drawerHeader(
                  height: MediaQuery.of(context).size.height *
                      _styles.drawerHeaderHeightFactor,
                ),
                account(),
                invitations(),
                myWorkspaces(),
                affiliatePortal(),
                myProfile(),
                support(),
                logout(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget logout() {
    return Material(
      child: ListTile(
        onTap: () async {
          if (mounted) {
            setState(() {
              isLoading = true;
            });
          }
          await AppModel().auth.logout();
          if (mounted) {
            setState(() {
              isLoading = false;
            });
          }
        },
        title: Row(
          children: <Widget>[
            Container(
              margin: _styles.iconMarginRight,
              child: Icon(Icons.exit_to_app, size: _styles.iconWidth),
            ),
            Expanded(
              child: Text(locals.logout),
            ),
          ],
        ),
      ),
    );
  }

  Widget invitations() {
    if (pendingInvitations.isEmpty) return Container();
    return Material(
      child: ListTile(
        onTap: () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(
            padding: _styles.organizationsAndWorkspacesDialogPadding,
            content: UserInvitationsDialog(),
            expandedByHeight: false,
          );
        },
        title: Row(
          children: <Widget>[
            Container(
              margin: _styles.iconMarginRight,
              child: Icon(
                Icons.mail_outline,
                size: _styles.iconWidth,
                color: Theme.of(context).primaryColorLight,
              ),
            ),
            Expanded(
              child: Text(
                  '${pendingInvitations.length} ${locals.pendingInvitations}'),
            ),
          ],
        ),
      ),
    );
  }

  Widget myWorkspaces() {
    return Material(
      child: ListTile(
        onTap: () async {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(
            padding: _styles.organizationsAndWorkspacesDialogPadding,
            content: OrganizationsAndWorkspaces(
              onWorkspaceChanged: widget.onWorkspaceChanged,
              ignoreViewProfileAction: widget.ignoreViewProfileAction,
              origin: widget.origin,
              accountId: widget.accountId,
              workspaceId: widget.workspaceId,
            ),
          );
        },
        title: Row(
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              margin: _styles.iconMarginRight,
              child: Icon(Icons.work_outline, size: _styles.iconWidth),
            ),
            Expanded(
              child: Text(locals.myWorkspaces),
            ),
          ],
        ),
      ),
    );
  }

  Widget account() {
    return Material(
      child: ListTile(
        onTap: () async {
          Navigator.of(context).pop();
          if (AppModel().accounts.selectedAccount?.id != null) {
            Navigator.of(context).pushAndRemoveUntil(
              AppRoutes.accountSettingsPage(
                  accountId: AppModel().accounts.selectedAccount!.id!),
              (_) {
                if (_.settings.name == AppRoutes.home) {
                  AppModel().ui.changePage(removeAll: true);
                  return true;
                }
                return false;
              },
            );
          }
        },
        title: Row(
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              margin: _styles.iconMarginRight,
              child: Icon(Icons.business_outlined, size: _styles.iconWidth),
            ),
            Expanded(
              child: Text(
                AppModel().accounts.selectedAccount?.accountName ?? '',
                style: Theme.of(context).primaryTextTheme.headlineSmall?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_BOLD,
                      color: Theme.of(context).secondaryHeaderColor,
                    ),
              ),
            ),
          ],
        ),
        subtitle: Row(
          children: <Widget>[
            Container(
              margin: _styles.iconMarginRight,
              width: _styles.iconWidth,
            ),
            Expanded(child: Text(locals.settingsAndBillings)),
          ],
        ),
      ),
    );
  }

  Widget affiliatePortal() {
    return Material(
      child: ListTile(
        onTap: () async {
          Navigator.of(context).pop();
          bool _canLaunch = await canLaunch(BoldcastUrls().affiliatePortal);
          if (_canLaunch) launch(BoldcastUrls().affiliatePortal);
        },
        title: Row(
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              margin: _styles.iconMarginRight,
              child: Icon(Icons.money_off, size: _styles.iconWidth),
            ),
            Expanded(child: Text(locals.affiliatePortal)),
          ],
        ),
      ),
    );
  }

  Widget myProfile() {
    return Material(
      child: ListTile(
        onTap: () async {
          Navigator.of(context).pop();
          if (!widget.ignoreViewProfileAction) {
            await Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.profile,
              (_) {
                if (_.settings.name == AppRoutes.home) {
                  AppModel().ui.changePage(removeAll: true);
                  return true;
                }
                return false;
              },
            );
          }
        },
        title: Row(
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              margin: _styles.iconMarginRight,
              child: Icon(Icons.perm_identity, size: _styles.iconWidth),
            ),
            Expanded(child: Text(locals.myProfile)),
          ],
        ),
      ),
    );
  }

  Widget support() {
    return Material(
      child: ListTile(
        onTap: () async {
          Navigator.of(context).pop();
          String url = BoldcastUrls().supportUrl;
          UsersResponse<String> data = await AppModel().auth.getToken();
          if (data.error?.message == null &&
              (data.response?.trim().isNotEmpty ?? false)) {
            url += '?token=${data.response}';
          }
          await launch(
            url,
            headers: {"Authorization": ApiHeaders.authorization},
            forceSafariVC: false,
            forceWebView: false,
          );
        },
        title: Row(
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              margin: _styles.iconMarginRight,
              child: Icon(CustomIcons.support, size: _styles.iconWidth),
            ),
            Expanded(child: Text(locals.support)),
          ],
        ),
      ),
    );
  }

  Widget drawerHeader({required num height}) {
    return Container(
      height: height as double?,
      child: Row(
        children: <Widget>[
          Container(
            height: _styles.headerSize,
            width: _styles.headerSize,
            margin: _styles.headerImageMarginAll,
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor,
              borderRadius:
                  BorderRadius.circular(_styles.headerImageBorderRadius),
            ),
            child: userPersonal?.picture?.isNotEmpty ?? false
                ? CircleAvatar(
                    backgroundColor: Theme.of(context).hintColor,
                    backgroundImage: NetworkImage(userPersonal?.picture ?? ''),
                  )
                : Container(
                    height: _styles.headerSize,
                    width: _styles.headerSize,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '${userPersonal?.email ?? ''}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .titleMedium
                      ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
                ),
                // CupertinoButton(
                //   minSize: 0,
                //   padding: EdgeInsets.only(top: 5),
                //   pressedOpacity: AppThemes.OPACITY_MIDDLE,
                //   child: Text(
                //     locals!.viewProfile,
                //     style: Theme.of(context)
                //         .primaryTextTheme
                //         .bodyMedium
                //         ?.copyWith(color: Theme.of(context).primaryColorDark),
                //   ),
                //   onPressed: () async {
                //     if (!widget.ignoreViewProfileAction) {
                //       if (Scaffold.hasDrawer(context)) {
                //         Navigator.of(context).pop();
                //       }
                //       AppModel().ui.changePage(newPage: AppRoutes.profile);
                //       await Navigator.of(context).pushNamedAndRemoveUntil(
                //         AppRoutes.profile,
                //         (_) {
                //           if (_.settings.name == AppRoutes.home) {
                //             AppModel().ui.changePage(removeAll: true);
                //             return true;
                //           }
                //           return false;
                //         },
                //       );

                //       AppModel().ui.changePage(
                //           remove: true, currentPage: AppRoutes.profile);
                //     }
                //   },
                // )
              ],
            ),
          ),
        ],
      ),
    );
  }

  void initListeners() {
    userStream =
        AppModel().user.userPersonalStream.listen((UserPersonal? _user) {
      if (mounted) {
        setState(() {
          userPersonal = _user;
          isLoading = false;
        });
      }
    });

    workspacesStream =
        AppModel().workspaces.workspacesStream.listen((List<Workspace?>? data) {
      // Change state.
      if (mounted)
        setState(() {
          workspaces = data ?? [];
          isLoading = false;
        });
    });
    // Listen accounts stream.
    accountStream =
        AppModel().accounts.accountsStream.listen((List<Account?>? data) {
      if (data != null && data.isNotEmpty && mounted) {
        setState(() {
          accounts = data;
        });
      }
    });
    // Listen accounts stream.
    invitationsStream = AppModel()
        .user
        .userInvitationsStream
        .listen((List<UserInvitation?>? data) {
      if (mounted) {
        setState(() {
          pendingInvitations = data ?? [];
        });
      }
    });
  }

  Future<void> getSelectedWorkspace() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    accountStream.cancel();
    workspacesStream.cancel();
    userStream.cancel();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    locals = AppLocalizations.of(context)!;
  }
}
