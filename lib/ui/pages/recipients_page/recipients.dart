import 'dart:async';

import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/routes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/add_recipient_group/add_recipient_group.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/recipient_group.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/invite/invite_recipient.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipients_and_invitations.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients_styles.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:boldcast_v3/ui/widgets/permission/permissionMessage.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

class RecipientsPage extends StatefulWidget {
  @override
  _RecipientsPageState createState() => _RecipientsPageState();
}

class _RecipientsPageState extends State<RecipientsPage>
    with TickerProviderStateMixin {
  // Tab view controller
  late TabController controller;

  // Search controller.
  final TextEditingController searchController = TextEditingController();

  // Loading value.
  bool isLoading = false;

  // Stream for Search controller.
  final BehaviorSubject<String?> searchStream = BehaviorSubject<String?>();

  // Workspace permission stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;
  
  final RecipientsPageStyles _styles = RecipientsPageStyles();

  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  @override
  void initState() {
    controller = TabController(length: 2, initialIndex: 0, vsync: this);
    searchController.addListener(searchlistener);

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      if (mounted)
        setState(() => _permission = _permissions?[AppRoutes.recipients]);
    });
    AppModel().playlist.getPlaylistsByWorkspaceId();
    AppModel().recipientsGroups.getRecipientsGroups();
    AppModel().notifications.getNotifications();
    AppModel().recipients.getRecipients();
    AppModel().recipients.getInvitationsRecipients();
    AppModel().ui.changePage(newPage: AppRoutes.recipients);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      floatingActionButton: fab(),
      appBar: appBar(),
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                  child: TabBar(
                    controller: controller,
                    labelColor: Theme.of(context).scaffoldBackgroundColor,
                    unselectedLabelColor: Theme.of(context).primaryColor,
                    indicator:
                        BoxDecoration(color: Theme.of(context).primaryColor),
                    tabs: [
                      Tab(text: locals.viewRecipients),
                      Tab(text: locals.viewGroups),
                    ],
                  ),
                  decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                              color: Theme.of(context).primaryColor)))),
              Expanded(
                child: TabBarView(
                  controller: controller,
                  children: [
                    _permission?.read ?? false
                        ? RecipientsAndInvitations(searchStream: searchStream)
                        : const PermissionMessage(),
                    _permission?.read ?? false
                        ? RecipientGroupPage(searchStream: searchStream)
                        : const PermissionMessage(),
                  ],
                ),
              ),
            ],
          ),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  PreferredSize appBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appbarPreferredSize),
      child: TopBar(
        showBackButton: false,
        child: TextField(
          style: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
          autocorrect: false,
          decoration: InputDecoration(
              border: InputBorder.none,
              hintText: AppLocalizations().searchRecipient,
              hintStyle: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
              prefixIcon: Icon(Icons.search,
                  color: Theme.of(context).scaffoldBackgroundColor)),
          controller: searchController,
          onChanged: (_) {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void loadingFunction(bool value) {
    if (mounted) setState(() => isLoading = value);
  }

  Widget fab() {
    return AddButton(
      onPressed: _permission?.create ?? false
          ? () {
              if (controller.index == 0) {
                Dialogs().showMainDialog(
                  expandedByHeight: false,
                  content: InviteRecipient(
                    isLoading: loadingFunction,
                  ),
                );
              } else if (controller.index == 1) {
                Dialogs().showMainDialog(
                  expandedByHeight: false,
                  content: AddRecipientGroup(
                    isLoading: loadingFunction,
                  ),
                );
              }
            }
          : null,
    );
  }

  @override
  void dispose() {
    searchController.removeListener(searchlistener);
    searchStream.close();
    permissionsStreamSubscription.cancel();
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.recipients);
    super.dispose();
  }

  void searchlistener() => searchStream.sink.add(searchController.text);
}
