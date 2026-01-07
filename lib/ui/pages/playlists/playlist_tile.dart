import 'dart:async';
import 'dart:ui';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/playlist_options.dart';
import 'package:boldcast_v3/ui/pages/playlists/playlist_tile_styles.dart';

import 'playlist_tile_styles.dart';

class PlaylistTile extends StatefulWidget {
  final Playlist? playlist;
  final bool playlistIsFavorite;
  final Function(bool) isLoading;
  final bool? enableColumnView;

  PlaylistTile({
    required this.playlist,
    required this.isLoading,
    this.playlistIsFavorite = false,
    this.enableColumnView = false,
  });

  @override
  _PlaylistTileState createState() =>
      _PlaylistTileState(playlistIsFavorite: playlistIsFavorite);
}

class _PlaylistTileState extends State<PlaylistTile> {
  _PlaylistTileState({required this.playlistIsFavorite});

  bool playlistIsFavorite = false;

  bool isLocked = true;

  Playlist? playlist;

  late StreamSubscription playlistStreamSubscription;

  late StreamSubscription favoritePlaylistStreamSubscription;

  final GlobalKey playlistTileKey = GlobalKey();

  late StreamSubscription permissionsStreamSubscription;

  WorkspacePermission? _permission;

  final PlaylistTileStyles _styles = PlaylistTileStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (playlist?.isLocked != null) isLocked = playlist?.isLocked ?? false;

    List<Widget> children = [
      _image(),
      _meta(),
      _lockButton(),
      _preview(),
      _favoriteButton(),
      _options(),
    ];

    if (widget.enableColumnView!) {
      children = [
        Expanded(
          child: Column(
            children: <Widget>[
              Expanded(
                child: Row(
                  children: [
                    _image(),
                    _meta(),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _lockButton(),
                  _preview(),
                  _favoriteButton(),
                  _options(),
                ],
              ),
            ],
          ),
        ),
      ];
    }

    return Container(
      key: playlistTileKey,
      height: _styles.playlistTileHeight,
      child: InkWell(
        onTap: _permission?.update ?? false
            ? () {
                Navigator.of(context)
                    .push(AppRoutes.editPlaylist(playlist: widget.playlist));
              }
            : null,
        child: Row(children: children),
      ),
    );
  }

  Widget _image() {
    Widget image = Image.asset(
      AppImages.boldcastLargeLogo,
      fit: BoxFit.fitWidth,
    );

    if (playlist!.slides!.isNotEmpty) {
      String? imageLocation;
      for (int index = 0; index < playlist!.slides!.length; index++) {
        bool _slideIsEnable =
            AppModel().slide.slideIsEnables(slide: playlist!.slides![index]);
        if (_slideIsEnable) {
          imageLocation = playlist!.slides![index].location;
          break;
        }
      }

      if (imageLocation != null) {
        image = CachedNetworkImage(
          width: MediaQuery.of(context).size.width * _styles.imageWidthFactor,
          placeholder: (_, __) => Image.asset(
            AppImages.boldcastLargeLogo,
            fit: BoxFit.fitWidth,
          ),
          fit: BoxFit.fitWidth,
          imageUrl: '$imageLocation${BoldcastUrls().preview}',
          httpHeaders: {'Authorization': ApiHeaders.authorization},
        );
      }
    }

    return Container(
      width: MediaQuery.of(context).size.width * _styles.imageWidthFactor,
      padding: EdgeInsets.all(_styles.imageMarginAll),
      child: ClipRRect(
        child: image,
        borderRadius: _styles.imageBorderRadius,
      ),
    );
  }

  Widget _meta() {
    final String playlistDuration =
        AppModel().playlist.playlistDuration(playlist: playlist);
    return Expanded(
      child: Padding(
        padding: _styles.playlistTileMetadataPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Tooltip(
              message: widget.playlist?.playlistName ?? '',
              child: Text(
                widget.playlist?.playlistName ?? "",
                overflow: TextOverflow.ellipsis,
                maxLines: _styles.channelNameMaxLine,
                style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    fontSize: !AppModel().ui.deviceIsIpad
                        ? Theme.of(context).primaryTextTheme.titleMedium?.fontSize
                        : Theme.of(context).primaryTextTheme.labelLarge?.fontSize,
                    color: Theme.of(context).secondaryHeaderColor),
              ),
            ),
            if (AppModel().ui.deviceIsIpad)
              Text(
                playlist!.description ?? "",
                overflow: TextOverflow.fade,
                maxLines: _styles.descriptionMaxLine,
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_LIGHT,
                    color: Theme.of(context).secondaryHeaderColor),
              ),
            Text(playlistDuration)
          ],
        ),
      ),
    );
  }

  Widget _lockButton() {
    final Icon lockOpen =
        Icon(Icons.lock_open, color: Theme.of(context).disabledColor);
    final Icon lock =
        Icon(Icons.lock, color: Theme.of(context).scaffoldBackgroundColor);
    return Container(
      decoration: BoxDecoration(
          color: isLocked
              ? Theme.of(context).primaryColor
              : Theme.of(context).scaffoldBackgroundColor,
          shape: BoxShape.circle),
      child: IconButton(
        alignment: Alignment.center,
        constraints: _styles.lockButtonConstraints,
        splashRadius: _styles.lockButtonSplashRadius,
        icon: isLocked ? lock : lockOpen,
        color: isLocked
            ? Theme.of(context).primaryColor
            : Theme.of(context).scaffoldBackgroundColor,
        onPressed: () {
          isLocked = !isLocked;
          if (mounted) setState(() {});
          AppModel()
              .playlist
              .lockPlaylist(playlistId: playlist!.id, isLocked: isLocked);
        },
      ),
    );
  }

  Widget _favoriteButton() {
    final Color favoriteButtonColor = playlistIsFavorite
        ? Theme.of(context).primaryColorDark
        : Theme.of(context).secondaryHeaderColor;

    return GestureDetector(
        child: Icon(
          playlistIsFavorite ? Icons.favorite : Icons.favorite_border,
          color: favoriteButtonColor,
          size: _styles.favoriteIconSize,
        ),
        onTap: () {
          if (playlistIsFavorite) {
            AppModel()
                .playlist
                .deletePlaylistFromFavorites(playlistId: playlist!.id);
          } else if (!playlistIsFavorite) {
            AppModel()
                .playlist
                .addPlaylistToFavorites(resourceId: playlist!.id);
          }
          playlistIsFavorite = !playlistIsFavorite;
          if (mounted) setState(() {});
        });
  }

  Widget _options() {
    return IconButton(
      icon: Icon(Icons.more_vert),
      color: Theme.of(context).secondaryHeaderColor,
      onPressed: () {
        Dialogs().showMainDialog(
          content: PlaylistOptions(
            playlist: playlist,
            isLoading: widget.isLoading,
          ),
        );
      },
    );
  }

  Widget _preview() => IconButton(
        icon: Icon(CustomIcons.preview),
        color: Theme.of(context).secondaryHeaderColor,
        onPressed: onPreview,
      );

  Future onPreview() async {
    UsersResponse<String> data = await AppModel().auth.getToken();
    String url = '${BoldcastUrls().playerUrl}${playlist?.urlPlayerKey}';
    if (data.error?.message == null &&
        (data.response?.trim().isNotEmpty ?? false)) {
      url += '?token=${data.response}';
    }
    await launch(
      url,
      headers: {"Authorization": ApiHeaders.authorization},
      forceSafariVC: false,
      forceWebView: false,
    );
  }

  @override
  void dispose() {
    playlistStreamSubscription.cancel();
    favoritePlaylistStreamSubscription.cancel();
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  void init() {
    playlist = widget.playlist;
    isLocked = playlist?.isLocked ?? true;
    favoritePlaylistStreamSubscription = AppModel()
        .playlist
        .favoritePlaylistIds
        .listen((List<int?>? _favorites) {
      if (mounted)
        setState(() =>
            playlistIsFavorite = (_favorites ?? []).contains(playlist!.id));
    });

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.playlists];
      if (mounted) setState(() {});
    });

    playlistStreamSubscription =
        AppModel().playlist.playlistsStream.listen((_playlists) {
      if (mounted) {
        for (var _playlist in _playlists ?? []) {
          if (_playlist!.id == playlist!.id) {
            setState(() => playlist = _playlist);
            break;
          }
        }
      }
    });
  }

  @override
  void didUpdateWidget(PlaylistTile oldWidget) {
    if (oldWidget.playlist!.id != widget.playlist!.id && mounted)
      setState(() => playlist = widget.playlist);
    super.didUpdateWidget(oldWidget);
  }
}
