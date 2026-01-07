import 'dart:async';

import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/edit_recipients/edit_recipients_styles.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/management/app_model.dart';

class EditGroupRecipients extends StatefulWidget {
  final RecipientGroup? group;
  final Function(bool) isLoading;
  EditGroupRecipients({required this.group, required this.isLoading});

  @override
  _EditGroupRecipientsState createState() => _EditGroupRecipientsState();
}

class _EditGroupRecipientsState extends State<EditGroupRecipients> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Stream subscription for RecipientGroups
  late StreamSubscription recipientGroupStreamSubscription;

  // List of Recipients.
  List<RecipientBrief?> recipients = [];

  final EditRecipientsStyles _styles = EditRecipientsStyles();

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
        _body(),
        _close(),
      ],
    );
  }

  Widget _body() {
    if (recipients.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(locals.noRecipientsInThisGroup),
        ),
      );
    }
    return Expanded(
      child: ListView.builder(
          itemCount: recipients.length,
          itemBuilder: (BuildContext context, int index) =>
              _recipientItem(recipient: recipients[index]!)),
    );
  }

  Widget _recipientItem({required RecipientBrief recipient}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(recipient.streamUser?.email ?? ''),
        TextButton(
          onPressed: () async {
            // Show confirmat,ion dialog.
            bool confirmed = await Dialogs().showConformationDialog(
              title: locals.removeRecipient,
              description:
                  locals.thisRecipientWillBeRemovedfromthisRecipientGroup,
            );

            // When user confirmed, delete recipient in selected group.
            if (confirmed) {
              // Close dialog.
              Navigator.of(context).pop();

              // Show loading.
              widget.isLoading(true);

              // Remove recipient.
              await AppModel().recipients.removeRecipient(
                  recipientId: recipient.id,
                  recipientGroupId: widget.group?.id);

              // Hide loading.
              widget.isLoading(false);
            }
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: Theme.of(context).primaryColor,
            shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).primaryColor),
                borderRadius: _styles.mainBorderRadius),
          ),
          child: Icon(
            Icons.delete,
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
        )
      ],
    );
  }

  Widget _close() {
    return custom.FilledButton(
      title: locals.close,
      onTap: () => Navigator.of(context).pop(),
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
            locals.recipienGroups,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.recipient,
            size: _styles.playlistIconSize,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  void init() {
    recipients = [];
    AppModel()
        .recipients
        .getGroupRecipients(recipientGroupId: widget.group!.id);
    recipientGroupStreamSubscription =
        AppModel().recipients.recipientsStream.listen(
      (_recipients) {
        if (mounted && _recipients.containsKey(widget.group!.id)) {
          setState(() => recipients = _recipients[widget.group!.id] ?? []);
        }
      },
    );
  }

  @override
  void dispose() {
    recipientGroupStreamSubscription.cancel();
    super.dispose();
  }
}
