import 'dart:async';
import 'dart:math';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/add_stream.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/stream_item/stream_item.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:boldcast_v3/ui/widgets/permission/permissionMessage.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/notification/notification.dart' as model;
import 'package:boldcast_v3/ui/pages/streams_page/streams_page_styles.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';

class StreamsPage extends StatefulWidget {
  @override
  _StreamsPageState createState() => _StreamsPageState();
}

class _StreamsPageState extends State<StreamsPage>
    with TickerProviderStateMixin {
  // Search controller.
  final TextEditingController searchController = TextEditingController();

  // Localizations object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading value.
  bool isLoading = false;

  // List of notifications.
  Map<int?, model.Notification?> notifications = {};

  // Notifications Stream subscription object.
  StreamSubscription? notificationsStreamSubscription;

  bool showAll = true;

  // Animation properties.
  late Animation<double> animation;
  final Animatable<double> curveAnimation = CurveTween(curve: Curves.linear);
  late AnimationController animationController;
  final Animatable<double> angleAnimation = Tween<double>(begin: 0.0, end: pi);

  // Workspace permission stream subscription object.
  StreamSubscription? permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  final StreamsPageStyles _styles = StreamsPageStyles();

  @override
  void initState() {
    init();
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
        children: <Widget>[
          _permission?.read ?? true ? notificationsView() : PermissionMessage(),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  Widget showAndHideButtons({int? index}) {
    String text = locals.hideDelivered;
    if (!showAll) text = locals.showAll;

    return Container(
      margin: _styles.hideAndShowButtonsTopMargin,
      height: _styles.hideAndShowButtonsHeight,
      child: MaterialButton(
        onPressed: () {
          animation.isCompleted
              ? animationController.reverse()
              : animationController.forward();
          showAll = !showAll;
          searchController.notifyListeners();
          if (mounted) setState(() {});
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: _styles.hideAndShowIconHorizontalPadding,
              child: AnimatedBuilder(
                animation: animationController,
                builder: (context, child) => Transform.rotate(
                  angle: animation.value,
                  child: Icon(
                    CustomIcons.collapse,
                    color: Theme.of(context).colorScheme.secondary,
                    size: _styles.hideAndShowIconSize,
                  ),
                ),
              ),
            ),
            Text(text, style: Theme.of(context).primaryTextTheme.headlineLarge),
          ],
        ),
      ),
    );
  }

  Widget notificationsView() {
    // sort notifications
    List<model.Notification?> sortedNotifications =
        notifications.values.toList();
    sortedNotifications.sort((a, b) {
      if (b!.publishTimestamp == null) {
        return 1;
      } else if (a!.publishTimestamp == null) {
        return -1;
      } else {
        return b.publishTimestamp!.compareTo(a.publishTimestamp!);
      }
    });

    return Column(
      children: [
        showAndHideButtons(),
        Expanded(
          child: sortedNotifications.isNotEmpty
              ? ListView.builder(
                  itemCount: sortedNotifications.length,
                  itemBuilder: (BuildContext context, int index) {
                    if (showAll ||
                        sortedNotifications[index]?.deliveryType !=
                            NotificationDeliveryType.Delivered) {
                      return Container(
                        key:
                            ValueKey('$index${sortedNotifications[index]?.id}'),
                        child: StreamItem(
                          notification: sortedNotifications[index],
                          isLoading: _showLoading,
                        ),
                      );
                    } else {
                      return Container(
                        key:
                            ValueKey('$index${sortedNotifications[index]?.id}'),
                      );
                    }
                  },
                )
              : NoItems(
                  title:
                      locals.itLooksLikeYouHaventSentAnyStreamsInYourWorkspaces,
                  subtitle: locals.wantSomeHelpSendingOutYourFirstStream,
                ),
        )
      ],
    );
  }

  void _showLoading(bool value) {
    if (mounted) setState(() => isLoading = value);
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
          decoration: InputDecoration(
              enabledBorder: InputBorder.none,
              hintText: locals.search,
              hintStyle: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
              prefixIcon: Icon(Icons.search, color: Colors.white)),
          controller: searchController,
          onChanged: (_) {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void init() {
    // Add listener.
    searchController.addListener(searchListener);

    // API call.
    AppModel().notifications.getNotifications();
    AppModel().notifications.getDisplayTypes();
    AppModel().notifications.getTypes();
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      if (mounted)
        setState(() => _permission = _permissions?[AppRoutes.streams]);
    });
    notificationsStreamSubscription =
        AppModel().notifications.notificationsStream.listen((_notifications) {
      if (mounted) setState(() => notifications = _notifications);
    });

    // Change route.
    AppModel().ui.changePage(newPage: AppRoutes.streams);

    // Initial animation controller.
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Combine animation objects.
    animation = animationController.drive(angleAnimation.chain(curveAnimation));
  }

  Widget fab() {
    return AddButton(
      onPressed: _permission?.create ?? false
          ? () {
              Dialogs().showMainDialog(
                expandedByHeight: false,
                content: AddStream(isLoading: _showLoading),
              );
            }
          : null,
    );
  }

  ///
  /// [searchListener] function listening for `searchController`.
  ///
  /// The function must find `query` matches [Notification]
  /// by `name` or by `tags`.
  ///
  /// If query is empty, function show all [Notification]s.
  ///
  /// Function is void.
  ///
  void searchListener() {
    // Get wuery.
    String query = searchController.text.trim().toLowerCase();

    // If query is empty, show all recipientGroups.
    if (query.isEmpty && mounted) {
      setState(
        () => notifications = AppModel().notifications.notifications,
      );
      return;
    }

    // Empty object.
    Map<int?, model.Notification?> _notifications = {};

    /// Get each [RecipientGroup].
    for (model.Notification? item
        in AppModel().notifications.notifications.values.toList()) {
      /// Get notificationName
      String notificationName = item!.notificationName!.trim().toLowerCase();

      // When notification Name and query has matches, add to [_notifications].
      if (notificationName.contains(query)) {
        _notifications[item.id] = item;
        continue;
      }

      // Get each tag and check matches.
      for (String tag in item.tags as List) {
        // When tag and query has matches, add to [_notifications].
        if (tag.contains(query)) {
          _notifications[item.id] = item;
          break;
        }
      }
    }

    if (mounted) setState(() => notifications = _notifications);
  }

  @override
  void dispose() {
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.streams);
    notificationsStreamSubscription?.cancel();
    permissionsStreamSubscription?.cancel();
    searchController.removeListener(searchListener);
    super.dispose();
  }
}
