import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/notification/notification_read_confirmation.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/notification_responses/notification_responses_styles.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:flutter/material.dart';
import 'dart:async';

class NotificationResponses extends StatefulWidget {
  final int? notificationId;
  final Function(bool) isLoading;

  NotificationResponses({
    required this.notificationId,
    required this.isLoading,
  });

  @override
  State<StatefulWidget> createState() => _NotificationResponsesState();
}

class _NotificationResponsesState extends State<NotificationResponses> {
  List<NotificationReadConfirmation?> _records = [];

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
            itemCount: _records.length,
            separatorBuilder: (BuildContext context, int index) =>
                const Divider(),
            itemBuilder: (BuildContext context, int index) {
              if (_records[index]?.id != null) return row(_records[index]!);
              return Container();
            },
          ),
        ),
        resend(),
      ],
    );
  }

  Widget resend() {
    return custom.FilledButton(
      title: AppLocalizations().sendToUnread,
      onTap: () async {
        bool confirmed = await Dialogs().showConformationDialog(
          title: AppLocalizations().resendStream,
          description: AppLocalizations()
              .resendThisStreamToAllRecipientsWhoHaveNotYetReadIt,
        );

        if (confirmed) {
          // Close dialog.
          Navigator.of(context).pop();

          // Show loading.
          widget.isLoading(true);

          // Resend Notification.
          bool _sent = await AppModel()
              .notifications
              .resendNotification(notificationId: widget.notificationId);

          // Hide loading.
          widget.isLoading(false);

          if (_sent) {
            Dialogs().showMessage(
              title: AppLocalizations().successYourStreamHasBeenSent,
              showWarningTitle: false,
            );
          }
        }
      },
    );
  }

  Widget title() {
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);
    return Container(
      margin: _styles.titleMarginBottom,
      child: Text(
        AppLocalizations().streamResponses.toUpperCase(),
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
            AppLocalizations().recipient,
            maxLines: 3,
            textAlign: TextAlign.start,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Text(
            AppLocalizations().received,
            textAlign: TextAlign.center,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Text(
            AppLocalizations().read,
            textAlign: TextAlign.center,
            style: _textStyle,
          ),
        ),
      ],
    );
  }

  Widget row(NotificationReadConfirmation record) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            record.recipient?.streamUser?.email ?? '',
            maxLines: 3,
            style: Theme.of(context).primaryTextTheme.bodyMedium,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Icon(
            record.hasReceived! ? Icons.check_circle : Icons.error,
            color: record.hasReceived!
                ? Theme.of(context).indicatorColor
                : Theme.of(context).primaryColorDark,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Icon(
            record.hasRead! ? Icons.check_circle : Icons.error,
            color: record.hasRead!
                ? Theme.of(context).indicatorColor
                : Theme.of(context).primaryColorDark,
          ),
        ),
      ],
    );
  }

  void init() {
    // Get records/
    AppModel()
        .notifications
        .getNotificationRecords(notificationId: widget.notificationId);

    // Listen Record changes.
    notificationsRecordStream =
        AppModel().notifications.notificationsRecordsStream.listen((_) {
      if (mounted) setState(() => _records = _[widget.notificationId] ?? []);
    });
  }

  @override
  void dispose() {
    notificationsRecordStream?.cancel();
    super.dispose();
  }
}
