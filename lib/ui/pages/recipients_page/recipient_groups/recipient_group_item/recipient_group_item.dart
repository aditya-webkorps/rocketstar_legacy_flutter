import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/edit_recipient_group/edit_recipient_group.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/recipient_group_item/recipient_group_item_styles.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/recipient_group_options/recipient_group_options.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';

class RecipientGroupTile extends StatefulWidget {
  final RecipientGroup? recipientGroup;
  final Function(bool) isLoading;

  RecipientGroupTile({
    required this.recipientGroup,
    required this.isLoading,
  });

  @override
  _RecipientGroupTileState createState() =>
      _RecipientGroupTileState(recipientGroup: recipientGroup);
}

class _RecipientGroupTileState extends State<RecipientGroupTile> {
  // Selected RecipientGroup.
  RecipientGroup? recipientGroup;

  // Stream subscription object for RecipientGroups
  StreamSubscription? recipientGroupStreamSubscription;

  // Stream subscription object for Channels
  StreamSubscription? playlistsStreamSubscription;

  // RecipientGroup's Playlist.
  Playlist? playlist;

  // Lock value.
  bool isLocked = false;

  // Workspace permission stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Workspace permission object.
  WorkspacePermission? _permission;

  final RecipientGroupItemStyles _styles = RecipientGroupItemStyles();

  _RecipientGroupTileState({required this.recipientGroup});

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                    .recipientsGroups
                    .setRecipientGroup(group: recipientGroup);
                Dialogs().showMainDialog(
                  expandedByHeight: false,
                  content: EditRecipientGroup(
                    isLoading: widget.isLoading,
                    group: recipientGroup,
                  ),
                );
              }
            : null,
        child: Container(
          height: height,
          padding: _styles.leftPadding,
          child: Row(
            children: [
              metadata(),
              lockButton(),
              options(),
            ],
          ),
        ),
      );
    });
  }

  Widget metadata() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          groupName(),
          playlistName(),
        ],
      ),
    );
  }

  Widget playlistName() {
    if (playlist?.playlistName == null) return Container();
    return Text(
      playlist!.playlistName!,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
          fontWeight: AppThemes.FONTWEIGHT_REGULAR,
          color: Theme.of(context).secondaryHeaderColor),
    );
  }

  Widget groupName() {
    return Text(
      recipientGroup?.groupName ?? '',
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
          fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
          color: Theme.of(context).secondaryHeaderColor),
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
              borderRadius: _styles.lockButtonBorderRadius),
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
          content: RecipientGroupOptions(
            group: recipientGroup,
            isLoading: widget.isLoading,
          ),
        );
      },
    );
  }

  Future lock() async {
    AppModel()
        .recipientsGroups
        .lockGroup(isLocked: !isLocked, recipientGroupsId: recipientGroup!.id);
  }

  void init() {
    isLocked = recipientGroup!.isLocked ?? false;
    playlist = AppModel()
        .playlist
        .findPlaylistWithId(id: recipientGroup?.playlist?.id as int?);
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
     
      if (mounted) setState(() =>  _permission = _permissions?[AppRoutes.recipients]);
    });
    recipientGroupStreamSubscription =
        AppModel().recipientsGroups.recipientsGroupsStream.listen((_data) {
      if (_data.containsKey(recipientGroup?.id) && mounted) {
        setState(() {
          recipientGroup = _data[recipientGroup!.id];
          isLocked = recipientGroup!.isLocked ?? false;
          playlist = AppModel()
              .playlist
              .findPlaylistWithId(id: recipientGroup?.playlist?.id as int?);
        });
      }
    });

    playlistsStreamSubscription =
        AppModel().playlist.playlistsStream.listen((_data) {
      if (mounted)
        setState(() {
          playlist = AppModel()
              .playlist
              .findPlaylistWithId(id: recipientGroup?.playlist?.id as int?);
        });
    });
  }

  @override
  void dispose() {
    recipientGroupStreamSubscription?.cancel();
    playlistsStreamSubscription?.cancel();
    permissionsStreamSubscription.cancel();
    super.dispose();
  }
}
