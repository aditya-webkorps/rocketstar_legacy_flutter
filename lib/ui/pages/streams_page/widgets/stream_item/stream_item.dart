import 'dart:async';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/edit_stream.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/stream_item/stream_item_styles.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/stream_options/stream_options.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';

import 'package:boldcast_v3/model/notification/notification.dart' as model;

class StreamItem extends StatefulWidget {
  final model.Notification? notification;
  final Function(bool) isLoading;

  StreamItem({
    required this.notification,
    required this.isLoading,
  });

  @override
  _StreamItemState createState() =>
      _StreamItemState(notification: notification);
}

class _StreamItemState extends State<StreamItem> {
  // Selected notification.
  model.Notification? notification;

  // Lock value.
  bool isLocked = false;

  // Notifications stream subscription object.
  StreamSubscription? notificationsStreamSubscription;

  bool enableColumnView = false;

  // Workspace permission stream subscription object.
  StreamSubscription? permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  _StreamItemState({required this.notification});

  final StreamItemsStyles _styles = StreamItemsStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    enableColumnView =
        MediaQuery.of(context).size.width < DynamicSize.smallScreenWidth;

    return tile();
  }

  Widget tile() {
    return OrientationBuilder(
        builder: (BuildContext context, Orientation orientation) {
      orientation = MediaQuery.of(context).orientation;
      double height = _styles.tileHeight;
      if (orientation == Orientation.landscape ||
          AppModel().ui.deviceIsIpad ||
          enableColumnView) height = _styles.landscapeTileHeight;

      Widget child = Row(
        children: [
          image(),
          metadata(),
          deliveryType(),
          lockButton(),
          options(),
        ],
      );

      if (enableColumnView) {
        child = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                image(),
                metadata(),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                lockButton(),
                deliveryType(),
                options(),
              ],
            ),
          ],
        );
      }

      return InkWell(
        onTap: _permission?.update ?? false
            ? () {
                AppModel().notifications.setSelectedNotification(notification);
                Dialogs().showMainDialog(
                  expandedByHeight: false,
                  content: EditStream(isLoading: widget.isLoading),
                );
              }
            : null,
        child: Container(
          height: height,
          padding: _styles.leftPadding,
          child: child,
        ),
      );
    });
  }

  Widget deliveryType() {
    List<Widget> children = [];
    TextStyle? _textStyle = Theme.of(context).primaryTextTheme.titleMedium;

    switch (widget.notification!.deliveryType!) {
      case NotificationDeliveryType.Repeating:
        Color _color = Theme.of(context).primaryColorLight;
        children.add(Padding(
          padding: _styles.deliveryTypeIconPadding,
          child: Icon(Icons.event, color: _color),
        ));
        if (AppModel().ui.deviceIsIpad) {
          children.add(
            Padding(
              padding: _styles.ipadDeliveryTypePadding,
              child: Text(
                AppLocalizations().repeating,
                style: _textStyle!?.copyWith(color: _color),
              ),
            ),
          );
        }
        break;
      case NotificationDeliveryType.Delivered:
        Color _color = Theme.of(context).indicatorColor;
        children.add(
          Padding(
            padding: _styles.deliveryTypeIconPadding,
            child: Icon(Icons.check_circle, color: _color),
          ),
        );
        if (AppModel().ui.deviceIsIpad) {
          children.add(
            Padding(
              padding: _styles.ipadDeliveryTypePadding,
              child: Text(
                AppLocalizations().delivered,
                style: _textStyle!?.copyWith(color: _color),
              ),
            ),
          );
        }
        break;
      case NotificationDeliveryType.Scheduled:
        Color _color = Theme.of(context).primaryColorDark;
        children.add(
          Padding(
            padding: _styles.deliveryTypeIconPadding,
            child: Icon(Icons.schedule, color: _color),
          ),
        );
        if (AppModel().ui.deviceIsIpad) {
          children.add(
            Padding(
              padding: _styles.ipadDeliveryTypePadding,
              child: Text(
                AppLocalizations().schedule,
                style: _textStyle!?.copyWith(color: _color),
              ),
            ),
          );
        }
        break;
    }

    return Row(children: children);
  }

  Widget image() {
    return Container(
      width: MediaQuery.of(context).size.width * _styles.imageSizeFactor,
      height: MediaQuery.of(context).size.width * _styles.imageSizeFactor,
      margin: _styles.imageMargin,
      padding: AppModel().ui.deviceIsIpad ||
              MediaQuery.of(context).orientation == Orientation.landscape
          ? _styles.ipadImagePadding
          : EdgeInsets.zero,
      child: CachedNetworkImage(
        imageUrl: notification!.notificationType!.icon!,
        fit: BoxFit.fitHeight,
        placeholder: (_, __) => imagePlaceHolder(),
        errorWidget: (_, __, ___) => imagePlaceHolder(),
      ),
    );
  }

  Widget imagePlaceHolder() {
    return Image.asset(
      AppImages.boldcastLargeLogo,
      fit: BoxFit.fitWidth,
    );
  }

  Widget metadata() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            notification?.notificationName ?? '',
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          Text(
            notification?.author?.email ?? '',
            style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
                fontWeight: AppThemes.FONTWEIGHT_REGULAR),
          ),
        ],
      ),
    );
  }

  Widget lockButton() {
    Color buttonBorderColor = Theme.of(context).secondaryHeaderColor;
    Color buttonColor = Theme.of(context).scaffoldBackgroundColor;
    Icon lockOpen =
        Icon(Icons.lock_open, color: Theme.of(context).disabledColor);
    Icon icon =
        Icon(Icons.lock, color: Theme.of(context).scaffoldBackgroundColor);
    return Container(
      height: _styles.outlineButtonsHeight,
      width: _styles.outlineButtonsWidth,
      decoration: BoxDecoration(
          color: isLocked ? Theme.of(context).primaryColor : buttonColor,
          borderRadius: _styles.lockButtonBorderRadius),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.lockButtonBorderRadius,
          ),
          side: BorderSide(
            width: _styles.lockButtonBorderWidth,
            color: isLocked
                ? Theme.of(context)
                    .primaryColor
                    .withOpacity(AppThemes.OPACITY_MIDDLE)
                : Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
        child: isLocked ? icon : lockOpen,
        onPressed: lock,
      ),
    );
  }

  Widget options() {
    return IconButton(
      icon: Icon(Icons.more_vert),
      color: Theme.of(context).secondaryHeaderColor,
      onPressed: () {
        Dialogs().showMainDialog(
          expandedByHeight: false,
          content: StreamOptions(
            isLoading: widget.isLoading,
            notification: notification,
          ),
        );
      },
    );
  }

  Future lock() async {
    await AppModel().notifications.lock(
          isLocked: !isLocked,
          notificationId: notification?.id,
        );
  }

  void init() {
    isLocked = notification!.isLocked ?? false;
    notificationsStreamSubscription =
        AppModel().notifications.notificationsStream.listen((_data) {
      if (_data.containsKey(notification?.id) && mounted) {
        setState(() {
          notification = _data[notification!.id];
          isLocked = notification!.isLocked ?? false;
        });
      }
    });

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
    notificationsStreamSubscription?.cancel();
    permissionsStreamSubscription?.cancel();
    super.dispose();
  }
}
