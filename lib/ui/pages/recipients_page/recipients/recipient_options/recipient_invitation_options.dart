import 'dart:async';

import 'package:boldcast_v3/model/recipient/recipient_invitataion.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';

import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_options/recipient_options_styles.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/base/base.dart';

class RecipientInvitationOptions extends StatefulWidget {
  final RecipientInvitation recipient;
  final Function(bool) isLoading;

  RecipientInvitationOptions({
    required this.recipient,
    required this.isLoading,
  });

  @override
  _RecipientInvitationOptionsState createState() =>
      _RecipientInvitationOptionsState();
}

class _RecipientInvitationOptionsState
    extends State<RecipientInvitationOptions> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Workspace permission stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  final RecipientsOptionStyles _styles = RecipientsOptionStyles();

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
        _resendInvitation(),
        _deleteInvitation(),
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
            locals.invitations,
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

  Widget _deleteInvitation() {
    final Function() _deleteFn = () async {
      // Close options dialog.
      Navigator.of(context).pop();

      // Showconfirmation dialog and get status.
      bool confirmed = await Dialogs().showConformationDialog(
        title: locals.deleteInvitation,
        description: locals.youAreAboutToDeleteInvitation,
      );

      // If request confirmed delete playlist
      if (confirmed) {
        // Show loading.
        widget.isLoading(true);

        // Remove recipient.
        await AppModel().recipients.deleteInvitation(
              recipientId: widget.recipient.id,
            );

        // Remove selected recipient.
        AppModel().recipients.setRecipient(recipient: null);

        // Hode loading.
        widget.isLoading(false);
      }
    };

    bool _enabled = _permission?.delete ?? false;
    return Builder(
      builder: (context) => Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListTile(
          leading: Image.asset(AppImages.deleteLight,
              width: _styles.tileIconWidth,
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
          title: Text(
            locals.deleteInvitation,
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: _enabled
                      ? Theme.of(context).secondaryHeaderColor
                      : Theme.of(context).colorScheme.secondary,
                ),
          ),
          onTap: _enabled ? _deleteFn : null,
        ),
      ),
    );
  }

  Widget _resendInvitation() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          Icons.send,
          size: _styles.tileIconWidth,
          color: Theme.of(context).secondaryHeaderColor,
        ),
        title: Text(
          locals.resendInvitation,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () async {
          // Close options dialog.
          Navigator.of(context).pop();

          // Show loading.
          widget.isLoading(true);

          // Resend invitation.
          await AppModel()
              .recipients
              .resendInvitation(recipientId: widget.recipient.id);

          // Show loading.
          widget.isLoading(false);
        },
      ),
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
