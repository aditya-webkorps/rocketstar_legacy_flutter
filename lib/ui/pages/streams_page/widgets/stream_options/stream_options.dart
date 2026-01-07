import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/edit_stream.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/notification_responses/notification_responses.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/stream_options/stream_options_styles.dart';
import 'package:flutter/material.dart';
import 'package:boldcast_v3/localization/localization.dart';

import 'package:boldcast_v3/base/base.dart';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/notification/notification.dart' as model;

class StreamOptions extends StatefulWidget {
  final Function(bool) isLoading;
  final model.Notification? notification;

  StreamOptions({
    required this.isLoading,
    required this.notification,
  });

  @override
  _StreamOptionsState createState() =>
      _StreamOptionsState(notification: notification);
}

class _StreamOptionsState extends State<StreamOptions> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Selected notification.
  model.Notification? notification;

  // Lock value.
  bool isLocked = false;

  _StreamOptionsState({required this.notification});
  // Workspace permission stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  final StreamOptionsStyles _styles = StreamOptionsStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _header(),
        _edit(),
        _duplicate(),
        _response(),
        _delete(),
      ],
    );
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.streams,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.stream,
            size: _styles.playlistIconSize,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget _delete() {
    Function()? _deleteFn = () async {
      // Close playlist options dialog.
      Navigator.of(context).pop();

      // Showconfirmation dialog and get status.
      bool confirmed = await Dialogs().showConformationDialog(
        title: locals.deleteRecipientGroup,
        description: locals.youAreAboutToDeleteRecipientGroup,
      );

      // If request confirmed delete playlist
      if (confirmed) {
        widget.isLoading(true);
        await AppModel()
            .notifications
            .deleteNotification(notificationId: notification!.id);
        widget.isLoading(false);
      }
    };

    bool _enabled = (_permission?.delete ?? false) && !isLocked;
    if (!_enabled) _deleteFn = null;

    return Builder(
      builder: (context) => Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListTile(
          leading: Image.asset(
            AppImages.deleteLight,
            width: _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary,
          ),
          title: Text(
            locals.delete,
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                color: _enabled
                    ? Theme.of(context).secondaryHeaderColor
                    : Theme.of(context).colorScheme.secondary),
          ),
          onTap: _deleteFn,
        ),
      ),
    );
  }

  Widget _edit() {
    IconData icon = CustomIcons.edit;
    String title = locals.edit;

    Function()? fn = () {
      Navigator.of(context).pop();
      Dialogs().showMainDialog(
        expandedByHeight: false,
        content: EditStream(isLoading: widget.isLoading),
      );
    };
    bool _enabled = (_permission?.update ?? false) && !isLocked;

    if (!_enabled) fn = null;

    if (AppModel().notifications.selectedNotification!.deliveryType ==
        NotificationDeliveryType.Delivered) {
      title = locals.view;
      icon = Icons.remove_red_eye;
    }

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          icon,
          size: _styles.tileIconWidth,
          color: _enabled
              ? Theme.of(context).secondaryHeaderColor
              : Theme.of(context).colorScheme.secondary,
        ),
        title: Text(
          title,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: fn,
      ),
    );
  }

  Widget _response() {
    if (AppModel().notifications.selectedNotification!.deliveryType !=
        NotificationDeliveryType.Delivered) return Container();
    Function()? fn = () {
      Navigator.of(context).pop();
      Dialogs().showMainDialog(
        content: NotificationResponses(
          notificationId: notification!.id,
          isLoading: widget.isLoading,
        ),
      );
    };

    bool _enabled = !isLocked;

    if (!_enabled) fn = null;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          Icons.compare_arrows,
          size: _styles.tileIconWidth,
          color: _enabled
              ? Theme.of(context).secondaryHeaderColor
              : Theme.of(context).colorScheme.secondary,
        ),
        title: Text(
          locals.responses,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: fn,
      ),
    );
  }

  Widget _duplicate() {
    bool _enabled = _permission?.create ?? false;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(CustomIcons.copy,
            size: _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary),
        title: Text(
          locals.duplicate,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled
            ? () {
                Navigator.of(context).pop();
                Dialogs().showMainDialog(
                  expandedByHeight: false,
                  content: EditStream(
                    isLoading: widget.isLoading,
                    needsDuplicate: true,
                  ),
                );
              }
            : null,
      ),
    );
  }

  Widget _streamHistory() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.stream,
          size: _styles.tileIconWidth,
          color: Theme.of(context).secondaryHeaderColor,
        ),
        title: Text(
          locals.streamHistory,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () {},
      ),
    );
  }

  void init() {
    AppModel().notifications.setSelectedNotification(notification);
    isLocked = widget.notification?.isLocked ?? false;

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.streams];
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    permissionsStreamSubscription.cancel();
    super.dispose();
  }
}
