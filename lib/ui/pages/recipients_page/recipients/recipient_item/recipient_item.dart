import 'dart:async';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/edit_recipient/edit_recipient.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_item/recipient_item_styles.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_options/recipient_options.dart';
import 'package:boldcast_v3/base/base.dart';

class RecipientTile extends StatefulWidget {
  final RecipientBrief recipient;
  final Function(bool) isLoading;

  RecipientTile({
    required this.recipient,
    required this.isLoading,
  });

  @override
  _RecipientTileState createState() =>
      _RecipientTileState(recipient: recipient);
}

class _RecipientTileState extends State<RecipientTile> {
  // Selected RecipientBrief.
  RecipientBrief recipient;

  _RecipientTileState({required this.recipient});

  // Workspace permission stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  final RecipientItemStyles _styles = RecipientItemStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return tile();
  }

  Widget tile() {
    return OrientationBuilder(
      builder: (BuildContext context, Orientation orientation) {
        orientation = MediaQuery.of(context).orientation;
        double height = DynamicSize.size(
            screenWidth: MediaQuery.of(context).size.width,
            size: _styles.tileHeight);
        if (orientation == Orientation.landscape)
          height = _styles.landscapeTileHeight;

        return InkWell(
          onTap: _permission?.update ?? false
              ? () {
                  AppModel()
                      .recipients
                      .setRecipient(recipient: widget.recipient);
                  Dialogs().showMainDialog(
                    expandedByHeight: false,
                    content: UpdateRecipient(isLoading: widget.isLoading),
                  );
                }
              : null,
          child: Container(
            height: height,
            padding: _styles.leftPadding,
            margin: EdgeInsets.all(
              DynamicSize.size(
                screenWidth: MediaQuery.of(context).size.width,
                size: _styles.marginAll,
              ),
            ),
            decoration: BoxDecoration(
              borderRadius: _styles.mainBorderRadius,
              border: Border.all(
                width: _styles.borderWidth,
                color: Theme.of(context)
                    .disabledColor
                    .withOpacity(AppThemes.OPACITY_HIGH),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                icon(),
                metadata(),
                options(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget icon() {
    Color color = AppThemes.lightBlue;
    if (recipient.lastCheckinTimestamp != null) {
      bool needsChangeColor = DateTime.now()
              .difference(DateTime.fromMillisecondsSinceEpoch(
                  recipient.lastCheckinTimestamp!.toInt()))
              .inDays >
          DateTime.daysPerWeek;
      if (needsChangeColor) color = AppThemes.lightGrey;
    }
    return Padding(
      padding: _styles.iconPadding,
      child: Icon(
        Icons.check_circle,
        color: color,
      ),
    );
  }

  Widget metadata() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          email(),
          fullname(),
        ],
      ),
    );
  }

  Widget fullname() {
    if (recipient.streamUser?.firstName == null &&
        recipient.streamUser?.lastName == null) return Container();
    return Text(
      '${recipient.streamUser?.firstName ?? ""}  ${recipient.streamUser?.lastName ?? ""}',
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            fontWeight: AppThemes.FONTWEIGHT_REGULAR,
            color: Theme.of(context)
                .secondaryHeaderColor
                .withOpacity(AppThemes.OPACITY_MIDDLE),
          ),
    );
  }

  Widget email() {
    return Text(
      recipient.streamUser?.email ?? '',
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
            color: Theme.of(context).secondaryHeaderColor,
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
          content: RecipientOptions(
            recipient: recipient,
            isLoading: widget.isLoading,
          ),
        );
      },
    );
  }

  void init() {
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      if (mounted)
        setState(() => _permission = _permissions?[AppRoutes.recipients]);
    });
  }

  @override
  void dispose() {
    permissionsStreamSubscription.cancel();
    super.dispose();
  }
}
