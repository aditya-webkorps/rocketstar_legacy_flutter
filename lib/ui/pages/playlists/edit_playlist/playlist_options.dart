import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/tags/playlist_tags.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/playlist_options_styles.dart';

class PlaylistOptions extends StatefulWidget {
  final Playlist? playlist;
  final Function(bool) isLoading;
  PlaylistOptions({required this.playlist, required this.isLoading});

  @override
  _PlaylistOptionsState createState() => _PlaylistOptionsState();
}

class _PlaylistOptionsState extends State<PlaylistOptions> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  StreamSubscription? playlistStreamSubscription;
  StreamSubscription? permissionsStreamSubscription;
  Playlist? playlist;
  bool isLocked = false;
  WorkspacePermission? _permission;
  final TextStyle _buttonTextStyle = Theme.of(GlobalContext.context)
      .primaryTextTheme
      .bodyLarge
      ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD) ?? TextStyle(
      fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD);
  final PlaylistOptionsStyles _styles = PlaylistOptionsStyles();

  @override
  void initState() {
    playlist = widget.playlist;
    playlistStreamSubscription =
        AppModel().playlist.playlistsStream.listen((playlists) {
      if (mounted)
        for (var _playlist in playlists ?? []) {
          if (_playlist!.id == widget.playlist!.id) {
            setState(() {
              playlist = _playlist;
              isLocked = playlist?.isLocked ?? false;
            });
            break;
          }
        }
    });

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.playlists];
      if (mounted) setState(() {});
    });

    isLocked = playlist!.isLocked;
    super.initState();
  }

  @override
  void dispose() {
    playlistStreamSubscription?.cancel();
    permissionsStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(PlaylistOptions oldWidget) {
    if (oldWidget.playlist!.id != widget.playlist!.id && mounted) {
      setState(() => playlist = widget.playlist);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Column(
          children: !isLocked
              ? <Widget>[
                  _header(),
                  _edit(),
                  _tag(),
                  _duplicate(),
                  _delete(),
                ]
              : [
                  _header(),
                  _preview(),
                  _tag(),
                  _duplicate(),
                  _delete(),
                ],
        ),
      ],
    );
  }

  Widget _header() {
    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: _styles.headerPaddingHorizontal),
      margin: EdgeInsets.symmetric(vertical: _styles.headerMarginVertical),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.channel,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.playlist,
            size: _styles.playlistIconSize,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget _delete() {
    bool _enabled = (_permission?.delete ?? false) && !isLocked;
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
              style: _buttonTextStyle?.copyWith(
                color: _enabled
                    ? Theme.of(context).secondaryHeaderColor
                    : Theme.of(context).colorScheme.secondary,
              ),
            ),
            onTap: _enabled
                ? () async {
                    // Close playlist options dialog.
                    Navigator.of(context).pop();

                    // Showconfirmation dialog and get status.
                    bool confirmed = await Dialogs().showConformationDialog(
                      title: locals.deleteFavorite,
                      description: locals
                          .youAreAboutToRemoveThisPlaylistFromYourFavorites,
                    );

                    // If request confirmed delete playlist
                    if (confirmed) {
                      widget.isLoading(true);
                      await AppModel()
                          .playlist
                          .deletePlaylist(playlist: playlist!);
                      widget.isLoading(false);
                    }
                  }
                : null),
      ),
    );
  }

  Widget _edit() {
    bool _enabled = (_permission?.update ?? false) && !isLocked;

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
          style: _buttonTextStyle?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).disabledColor),
        ),
        onTap: _enabled
            ? () {
                Navigator.of(context).pop();
                Navigator.of(context)
                    .push(AppRoutes.editPlaylist(playlist: playlist));
              }
            : null,
      ),
    );
  }

  Widget _tag() {
    bool _enabled = (_permission?.update ?? false) && !isLocked;
    return Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListTile(
          leading: Image.asset(
            AppImages.tag,
            width: _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary,
          ),
          title: Text(
            locals.tags,
            style: _buttonTextStyle?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary,
            ),
          ),
          onTap: _enabled
              ? () {
                  Navigator.of(context).pop();
                  Dialogs().showMainDialog(
                    content: PlaylistTags(
                        playlist: playlist,
                        changedPlaylist: (Playlist? _playlist) {
                          playlist = _playlist;
                        }),
                    expandedByHeight: false,
                  );
                }
              : null,
        ));
  }

  Widget _preview() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.preview,
          size: _styles.tileIconWidth,
          color: Theme.of(context)
              .secondaryHeaderColor
              .withOpacity(AppThemes.OPACITY_MIDDLE),
        ),
        title: Text(
          locals.view,
          style: _buttonTextStyle?.copyWith(
              color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(AppRoutes.preview(
            url: '${BoldcastUrls().playerUrl}${playlist!.urlPlayerKey}',
            title: playlist!.playlistName,
          ));
        },
      ),
    );
  }

  Widget _duplicate() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(CustomIcons.copy,
            size: _styles.tileIconWidth,
            color: Theme.of(context)
                .secondaryHeaderColor
                .withOpacity(AppThemes.OPACITY_MIDDLE)),
        title: Text(
          locals.duplicate,
          style: _buttonTextStyle?.copyWith(
            color: _permission?.create ?? false
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary,
          ),
        ),
        onTap: _permission?.create ?? false
            ? () async {
                widget.isLoading(true);
                Navigator.of(context).pop();
                await AppModel()
                    .playlist
                    .copyPlaylist(playlistId: playlist!.id.toString());

                widget.isLoading(false);
              }
            : null,
      ),
    );
  }
}
