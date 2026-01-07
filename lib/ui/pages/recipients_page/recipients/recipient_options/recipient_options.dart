import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/edit_recipient/edit_recipient.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_options/recipient_options_styles.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/recipient/recipient_brief.dart';

class RecipientOptions extends StatefulWidget {
  final RecipientBrief recipient;
  final Function(bool) isLoading;
  RecipientOptions({required this.recipient, required this.isLoading});

  @override
  _RecipientOptionsState createState() => _RecipientOptionsState();
}

class _RecipientOptionsState extends State<RecipientOptions> {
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
  void dispose() {
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _header(),
        _update(),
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
            locals.recipient,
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

  Widget _delete() {
    final Function() _deleteFn = () async {
      // Close options dialog.
      Navigator.of(context).pop();

      // Showconfirmation dialog and get status.
      bool confirmed = await Dialogs().showConformationDialog(
        title: locals.deleteRecipient,
        description: locals.youAreAboutToDeleteRecipient,
      );

      // If request confirmed delete playlist
      if (confirmed) {
        // Show loading.
        widget.isLoading(true);

        // Remove recipient.
        await AppModel().recipients.removeRecipient(
              recipientId: widget.recipient.id,
              recipientGroupId:
                  AppModel().recipientsGroups.selectedRecipientGroup?.id,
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
          leading: Image.asset(
            AppImages.deleteLight,
            width: _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary,
          ),
          title: Text(
            locals.removeRecipientFromWorkspace,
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

  Widget _update() {
    final Function() fn = () {
      Navigator.of(context).pop();
      Dialogs().showMainDialog(
        expandedByHeight: false,
        content: UpdateRecipient(isLoading: widget.isLoading),
      );
    };
    bool _enabled = _permission?.update ?? false;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.edit,
          size: _styles.tileIconWidth,
          color: _enabled
              ? Theme.of(context).secondaryHeaderColor
              : Theme.of(context).colorScheme.secondary,
        ),
        title: Text(
          locals.changeGroupMembership,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled ? fn : null,
      ),
    );
  }

  void init() {
    AppModel().recipients.setRecipient(recipient: widget.recipient);
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      if (mounted)
        setState(() => _permission = _permissions?[AppRoutes.recipients]);
    });
  }
}
