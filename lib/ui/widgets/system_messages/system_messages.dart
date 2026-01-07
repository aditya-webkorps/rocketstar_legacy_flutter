import 'dart:async';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/system_messages.dart';
import 'package:boldcast_v3/ui/widgets/system_messages/system_messages_styles.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';

class SystemMessagesWidget extends StatefulWidget {
  @override
  _SystemMessagesWidgetState createState() => _SystemMessagesWidgetState();
}

class _SystemMessagesWidgetState extends State<SystemMessagesWidget> {
  List<SystemMessages?> systemMessages = [];
  late StreamSubscription systemMessagesStreamSubscription;
  final SystemMessagesStyles _styles = SystemMessagesStyles();

  @override
  void initState() {
    super.initState();
    systemMessagesStreamSubscription =
        AppModel().reports.systemMessagesStream.listen((_) {
      if (mounted) {
        setState(() {
          systemMessages = _;
        });
      }
    });

    AppModel().reports.getSystemMessages();
  }

  @override
  void dispose() {
    systemMessagesStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        title(),
        Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height *
                _styles.systemMessageDialogContentMinHeight,
            maxHeight: MediaQuery.of(context).size.height *
                _styles.systemMessageDialogContentMaxHeight,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(
                  systemMessages.length,
                  (int index) =>
                      systemMessagesRow(message: systemMessages[index]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget title() {
    return Padding(
      padding: _styles.systemMessageTitlePadding,
      child: Row(
        children: [
          Text(
            AppLocalizations.of(context)!.systemMessages,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).primaryTextTheme.headlineMedium?.copyWith(
                color: Theme.of(context).primaryColorDark,
                fontWeight: AppThemes.FONTWEIGHT_BOLD),
          ),
        ],
      ),
    );
  }

  Widget systemMessagesRow({SystemMessages? message, int? index}) {
    Image? image;

    switch (message?.type?.id) {
      case 1:
        image = Image.asset(
          AppImages.maintenance,
          height: _styles.systemMessageIconSize,
        );
        break;
      case 2:
        image = Image.asset(
          AppImages.urgent,
          height: _styles.systemMessageIconSize,
        );
        break;
      case 3:
        image = Image.asset(
          AppImages.newFeatures,
          height: _styles.systemMessageIconSize,
        );
        break;
      case 4:
        image = Image.asset(
          AppImages.info,
          height: _styles.systemMessageIconSize,
        );
        break;
      default:
    }

    return Container(
      padding:
          EdgeInsets.symmetric(vertical: _styles.systemMessageVerticalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  message?.title ?? '',
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      color: Theme.of(context).secondaryHeaderColor,
                      fontWeight: AppThemes.FONTWEIGHT_BOLD),
                ),
                Text(
                  message?.message ?? '',
                  style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor,
                      ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              image ?? Container(),
              RichText(
                text: TextSpan(
                  recognizer: TapGestureRecognizer()
                    ..onTap = !(message?.read ?? true)
                        ? () {
                            AppModel().reports.systemMessageMarkAsRead(
                                messageId: message!.id!);
                          }
                        : null,
                  style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                        color: !(message?.read ?? true)
                            ? Theme.of(context).colorScheme.secondary
                            : Colors.transparent,
                      ),
                  text: AppLocalizations.of(context)!.markAsRead,
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
