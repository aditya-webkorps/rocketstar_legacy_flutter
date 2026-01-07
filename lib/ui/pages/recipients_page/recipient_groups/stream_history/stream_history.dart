import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/notification_responses/notification_responses_styles.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:boldcast_v3/model/notification/notification.dart' as model;

class StreamHistory extends StatefulWidget {
  final int? groupId;
  final Function(bool) isLoading;

  StreamHistory({
    required this.groupId,
    required this.isLoading,
  });

  @override
  State<StatefulWidget> createState() => _StreamHistoryState();
}

class _StreamHistoryState extends State<StreamHistory> {
  List<model.Notification?> _notifications = [];

  StreamSubscription? notificationsRecordStream;

  final NotificationResponseStyles _styles = NotificationResponseStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        title(),
        header(),
        Expanded(
          child: ListView.separated(
            padding: _styles.scrollableSpacePaddingVertical,
            itemCount: _notifications.length,
            separatorBuilder: (BuildContext context, int index) => Divider(),
            itemBuilder: (BuildContext context, int index) {
              if (_notifications[index] != null)
                return row(_notifications[index]!);
              return Container();
            },
          ),
        ),
      ],
    );
  }

  Widget title() {
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);
    return Container(
      margin: _styles.titleMarginBottom,
      child: Text(
        AppLocalizations().streamHistory.toUpperCase(),
        style:
            theme.primaryTextTheme.bodySmall?.copyWith(color: theme.primaryColor),
      ),
    );
  }

  Widget header() {
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);

    TextStyle _textStyle = theme.primaryTextTheme.bodyMedium?.copyWith(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_BOLD) ?? TextStyle(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_BOLD);

    return Row(
      children: <Widget>[
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            AppLocalizations().notification,
            maxLines: 3,
            textAlign: TextAlign.start,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            AppLocalizations().author,
            textAlign: TextAlign.start,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Text(
            AppLocalizations().delivered,
            textAlign: TextAlign.center,
            style: _textStyle,
          ),
        ),
      ],
    );
  }

  Widget row(model.Notification notification) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            notification.notificationName ?? '',
            maxLines: 3,
            style: Theme.of(context).primaryTextTheme.bodyMedium,
          ),
        ),
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            notification.author?.email ?? '',
            maxLines: 3,
            style: Theme.of(context).primaryTextTheme.bodyMedium,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Icon(
            notification.deliveryType == NotificationDeliveryType.Scheduled
                ? Icons.error
                : Icons.check_circle,
            color:
                notification.deliveryType == NotificationDeliveryType.Scheduled
                    ? Theme.of(context).primaryColorDark
                    : Theme.of(context).indicatorColor,
          ),
        ),
      ],
    );
  }

  void init() {
    // Get records/
    AppModel().recipientsGroups.getGroupNotification(groupId: widget.groupId);

    // Listen Record changes.
    notificationsRecordStream =
        AppModel().recipientsGroups.groupNotificationsStream.listen((_) {
      if (mounted) setState(() => _notifications = _[widget.groupId] ?? []);
    });
  }

  @override
  void dispose() {
    notificationsRecordStream?.cancel();
    super.dispose();
  }
}
