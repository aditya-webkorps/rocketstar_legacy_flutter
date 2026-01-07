import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/edit_recipient_group/edit_recipient_group.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/edit_recipients/edit_recipients.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/recipient_group_options/recipient_group_options_styles.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/stream_history/stream_history.dart';
import 'package:flutter/material.dart';
import 'package:boldcast_v3/localization/localization.dart';

import 'package:boldcast_v3/base/base.dart';

import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/management/app_model.dart';

class RecipientGroupOptions extends StatefulWidget {
  final RecipientGroup? group;
  final Function(bool) isLoading;
  RecipientGroupOptions({required this.group, required this.isLoading});

  @override
  _RecipientGroupOptionsState createState() => _RecipientGroupOptionsState();
}

class _RecipientGroupOptionsState extends State<RecipientGroupOptions> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  // Stream subscription for RecipientGroups
  StreamSubscription? recipientGroupStreamSubscription;

  // Selected RecipientGroup.
  RecipientGroup? group;

  // Lock value.
  bool isLocked = false;

  // Workspace permission stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  final RecipientGroupOptionsStyles _styles = RecipientGroupOptionsStyles();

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
        _editRecipients(),
        _streamHistory(),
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
            .recipientsGroups
            .deleteRecipientGroup(recipientGroupId: group!.id);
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
    Function()? fn = () {
      Navigator.of(context).pop();
      Dialogs().showMainDialog(
        expandedByHeight: false,
        content: EditRecipientGroup(
          isLoading: widget.isLoading,
          group: group,
        ),
      );
    };
    bool _enabled = (_permission?.update ?? false) && !isLocked;

    if (!_enabled) fn = null;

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
          locals.edit,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: fn,
      ),
    );
  }

  Widget _editRecipients() {
    bool _enabled = (_permission?.update ?? false);

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(AppImages.recipients,
            width: _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary),
        title: Text(
          locals.editRecipiens,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                color: _enabled
                    ? Theme.of(context).secondaryHeaderColor
                    : Theme.of(context).colorScheme.secondary,
              ),
        ),
        onTap: _enabled
            ? () {
                AppModel()
                    .recipientsGroups
                    .setRecipientGroup(group: widget.group);
                Navigator.of(context).pop();
                Dialogs().showMainDialog(
                  content: EditGroupRecipients(
                    isLoading: widget.isLoading,
                    group: widget.group,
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
          color: Theme.of(context)
              .secondaryHeaderColor
              .withOpacity(AppThemes.OPACITY_MIDDLE),
        ),
        title: Text(
          locals.streamHistory,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () {
          AppModel().recipientsGroups.setRecipientGroup(group: widget.group);
          Navigator.of(context).pop();
          Dialogs().showMainDialog(
            content: StreamHistory(
              isLoading: widget.isLoading,
              groupId: widget.group!.id,
            ),
          );
        },
      ),
    );
  }

  void init() {
    group = widget.group;
    isLocked = widget.group?.isLocked ?? false;

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      if (mounted)
        setState(() => _permission = _permissions?[AppRoutes.recipients]);
    });
    recipientGroupStreamSubscription =
        AppModel().recipientsGroups.recipientsGroupsStream.listen(
      (_recipients) {
        if (mounted && _recipients.containsKey(widget.group!.id)) {
          setState(() {
            group = _recipients[widget.group!.id];
            isLocked = group!.isLocked ?? false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    recipientGroupStreamSubscription?.cancel();
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(RecipientGroupOptions oldWidget) {
    if (oldWidget.group!.id != widget.group!.id && mounted)
      setState(() => group = widget.group);
    super.didUpdateWidget(oldWidget);
  }
}
