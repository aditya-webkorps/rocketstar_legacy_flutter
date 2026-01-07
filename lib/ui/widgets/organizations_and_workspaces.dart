import 'dart:async';

import 'package:boldcast_v3/ui/widgets/organizations_and_workspaces_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/model/workspace.dart';
import 'package:boldcast_v3/utils/secure_storage.dart';

class OrganizationsAndWorkspaces extends StatefulWidget {
  final String? origin;
  final Function(bool, String)? onWorkspaceChanged;
  final bool ignoreViewProfileAction;
  final int? accountId;
  final int? workspaceId;

  OrganizationsAndWorkspaces({
    this.origin,
    this.onWorkspaceChanged,
    this.accountId,
    this.ignoreViewProfileAction = false,
    this.workspaceId,
  });

  @override
  State<StatefulWidget> createState() {
    return _OrganizationsAndWorkspacesState();
  }
}

class _OrganizationsAndWorkspacesState
    extends State<OrganizationsAndWorkspaces> {
  late AppLocalizations locals;
  Function? workspaceChanged;
  int? selectedWorkspaceId;
  bool isLoading = false;

  StreamSubscription? workspacesStream;
  StreamSubscription? accountStream;
  StreamSubscription? userStream;

  List<Workspace?> workspaces = [];
  List<Account?> accounts = [];
  UserPersonal? userPersonal;
  final OrganizationsAndWorkspacesStyles _styles =
      OrganizationsAndWorkspacesStyles();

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: _styles.headerPadding,
          child: Text(
            AppLocalizations.of(context)!.myWorkspaces,
            style: Theme.of(context)
                .primaryTextTheme
                .headlineSmall
                ?.copyWith(color: Theme.of(context).primaryColorDark),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: accounts.length,
            itemBuilder: (BuildContext context, int index) {
              List<Workspace?>? matchesList = [];

              if (workspaces != null) {
                matchesList = workspaces.where((Workspace? workspace) {
                  return workspace?.account.id == accounts[index]?.id
                      ? true
                      : false;
                }).toList();
              }

              return accountTile(
                account: accounts[index],
                workspaceChanged: workspaceChanged as dynamic Function(String)?,
                workspaces: matchesList,
                context: context,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget accountTile({
    required Account? account,
    required Function(String)? workspaceChanged,
    required List<Workspace?>? workspaces,
    required BuildContext context,
  }) {
    if (account == null) return Container();
    bool selectedWorkspaceContainsInAccount = false;

    workspaces?.forEach((Workspace? workspace) {
      if (workspace?.id == selectedWorkspaceId) {
        selectedWorkspaceContainsInAccount = true;
      }
    });

    return Stack(
      children: <Widget>[
        if (selectedWorkspaceContainsInAccount)
          Positioned(
            top: _styles.expansionTileIndicatorTopPosition,
            bottom: _styles.expansionTileIndicatorBottomPosition,
            child: Container(
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ExpansionTile(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                account.accountName ?? '',
                style: selectedWorkspaceContainsInAccount
                    ? Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).primaryTextTheme.labelLarge?.color) ?? TextStyle()
                    : Theme.of(context).primaryTextTheme.bodyMedium,
              ),
            ],
          ),
          leading: Container(
            height: _styles.workspaceImageSize,
            width: _styles.workspaceImageSize,
            child: ClipOval(
              child: CachedNetworkImage(
                fit: BoxFit.cover,
                width: _styles.workspaceImageSize,
                height: _styles.workspaceImageSize,
                errorWidget: (_, __, ___) =>
                    Container(color: Theme.of(context).hintColor),
                placeholder: (_, __) =>
                    Container(color: Theme.of(context).hintColor),
                imageUrl:
                    '${BoldcastUrls().accountsUrl}${account.id}${BoldcastUrls().logo}',
                httpHeaders: {'Authorization': ApiHeaders.authorization},
              ),
            ),
          ),
          children: List.generate((workspaces ?? []).length, (int index) {
            return workspaceTile(
                chengeWorkspaceValue: workspaceChanged,
                workspace: workspaces![index]!,
                account: account);
          }),
        )
      ],
    );
  }

  Widget workspaceTile({
    required Function(String)? chengeWorkspaceValue,
    required Workspace workspace,
    required Account account,
  }) {
    bool activeWorkspace = selectedWorkspaceId == workspace.id ? true : false;

    return GestureDetector(
      onTap: () async {
        if (mounted && !activeWorkspace) {
          List<Account?> _accounts =
              AppModel().accounts.receivedAccountsStream.value ??
                  [];
          late int accountIndex;
          for (var item in _accounts) {
            if (item?.id == account.id) {
              accountIndex = _accounts.indexOf(item);
              break;
            }
          }

          _accounts.removeAt(accountIndex);
          _accounts.insert(0, account);
          setState(() {
            accounts = _accounts;
            selectedWorkspaceId = workspace.id as int?;
          });
          if (widget.onWorkspaceChanged != null) {
            widget.onWorkspaceChanged!(false, selectedWorkspaceId.toString());
          }
          AppModel().assets.emptyingRootFolder();
          SecureStorage()
              .write(StorageKeys.CURRENT_WORKSPACE_ID, '${workspace.id}');
          SecureStorage()
              .write(StorageKeys.CURRENT_ACCOUNT_ID, '${account.id}');
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setInt(
              StorageKeys.CURRENT_WORKSPACE_ID, workspace.id as int);
          await prefs.setInt(StorageKeys.CURRENT_ACCOUNT_ID, account.id as int);

          AppModel().accounts.getAccounts(firstAddAnEmptyStream: false);
          AppModel().accounts.getAccountBilling(accountId: account.id as int?);
          AppModel().workspaces.getSelectedWorkspace();
          AppModel().workspaces.getPermissions();
          AppModel().playlist.getPlaylistsByWorkspaceId();
          AppModel().playlist.getFavorites();

          AppModel().player.getPlayerStatusByWorkspaceId();
          AppModel().slide.getFavorites();
          AppModel().assets.dispose();
          AppModel().assets.getFolders(firstAddAnEmptyStream: false);
          AppModel().assets.getFiles(firstAddAnEmptyStream: false);
          AppModel().devices.getDevicesByWorkspaceId();
          AppModel().recipientsGroups.getRecipientsGroups();
          AppModel().recipients.getGroupsRecipients();
          AppModel().recipients.getRecipients();
          AppModel().recipients.getInvitationsRecipients();
          AppModel().user.getInvitations();
          AppModel().workspaces.getConnections();
          AppModel().integrations.getWorkspaceIntegrations();
          AppModel().notifications.getNotifications();
          AppModel().devicesGroups.getDevicesGroupsByWorkspaceId();
          AppModel().schedules.getSchedulesByWorkspaceId();
          AppModel().reports.getWorkspaceTimeline();
          AppModel().reports.getSlideReportsByWorkspaceId();
          AppModel().reports.getPlaylistReportsByWorkspaceId();
          AppModel().reports.getSystemMessages();

          if (widget.onWorkspaceChanged != null) {
            widget.onWorkspaceChanged!(true, selectedWorkspaceId.toString());
          }

          Future.delayed(
            Duration(milliseconds: 400),
            Navigator.of(context).pop,
          );
        }
      },
      child: Container(
        color: activeWorkspace
            ? Theme.of(context).primaryColorDark
            : Theme.of(context).hintColor,
        padding: EdgeInsets.only(
          left: _styles.workspaceTileMarginLeft,
          top: _styles.workspaceTileMarginTop,
          bottom: _styles.workspaceTileMarginBottom,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Container(
                margin: _styles.workspaceNameLeftMargin,
                child: Text(
                  workspace.workspaceName!,
                  overflow: TextOverflow.ellipsis,
                  style: activeWorkspace
                      ? Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                          color:
                              Theme.of(context).primaryTextTheme.labelLarge?.color) ?? TextStyle()
                      : Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                            fontWeight: AppThemes.FONTWEIGHT_LIGHT,
                            color: Theme.of(context).secondaryHeaderColor,
                          ),
                ),
              ),
            ),
          ],
        ),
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
  }

  Future<void> getSelectedWorkspace() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    accountStream?.cancel();
    workspacesStream?.cancel();
    userStream?.cancel();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    locals = AppLocalizations.of(context)!;
  }
}
