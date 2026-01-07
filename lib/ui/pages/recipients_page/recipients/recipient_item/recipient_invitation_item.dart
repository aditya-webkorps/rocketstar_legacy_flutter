import 'package:boldcast_v3/model/recipient/recipient_invitataion.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_options/recipient_invitation_options.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_item/recipient_item_styles.dart';
import 'package:boldcast_v3/base/base.dart';

class RecipientInvitationTile extends StatefulWidget {
  final RecipientInvitation recipient;
  final Function(bool) isLoading;

  RecipientInvitationTile({
    required this.recipient,
    required this.isLoading,
  });

  @override
  _RecipientInvitationTileState createState() =>
      _RecipientInvitationTileState(recipient: recipient);
}

class _RecipientInvitationTileState extends State<RecipientInvitationTile> {
  // Selected RecipientBrief.
  RecipientInvitation recipient;

  _RecipientInvitationTileState({required this.recipient});

  final RecipientItemStyles _styles = RecipientItemStyles();

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (BuildContext context, Orientation orientation) {
        Orientation orientation = MediaQuery.of(context).orientation;
        double height = DynamicSize.size(
            screenWidth: MediaQuery.of(context).size.width,
            size: _styles.tileHeight);
        if (orientation == Orientation.landscape)
          height = _styles.landscapeTileHeight;

        return Container(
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
              Padding(
                padding: _styles.iconPadding,
                child: Icon(
                  Icons.email,
                  color: Theme.of(context).primaryColorLight,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [email()],
                ),
              ),
              IconButton(
                icon: Icon(Icons.more_vert),
                color: Theme.of(context).secondaryHeaderColor,
                onPressed: () {
                  Dialogs().showMainDialog(
                    expandedByHeight: false,
                    content: RecipientInvitationOptions(
                      recipient: recipient,
                      isLoading: widget.isLoading,
                    ),
                  );
                },
              )
            ],
          ),
        );
      },
    );
  }

  Widget email() {
    if (recipient.email == null) return Container();
    return Text(
      '${recipient.email ?? ""}',
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
            color: Theme.of(context).secondaryHeaderColor,
          ),
    );
  }
}
