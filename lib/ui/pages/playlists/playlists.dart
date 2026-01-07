import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:boldcast_v3/ui/widgets/permission/permissionMessage.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/playlist_tile.dart';
import 'package:boldcast_v3/ui/pages/playlists/playlist_tile_styles.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/widgets/reorderable_list_view.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_playlist/add_playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/playlists_styles.dart';
import 'package:boldcast_v3/ui/widgets/account_status/account_status.dart';

class PlaylistsPage extends StatefulWidget {
  @override
  _PlaylistsPageState createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  // Localization object.
  final AppLocalizations? locals = AppLocalizations.of(GlobalContext.context)!;

  // Playlists.
  List<Playlist?> playlists = [];

  // Playlists ordering object.
  List<Map<String, int?>> playlistsOrdering = [];

  // Favorite playlist id's.
  List<int?> favoriteIds = [];

  // Loading status.
  bool isLoading = false;

  // Playlist stream object.
  late StreamSubscription playlistStreamSubscription;

  // Favorite playlist stream object.
  late StreamSubscription favoritePlaylistStreamSubscription;

  // Permissions stream object.
  late StreamSubscription permissionsStreamSubscription;

  // Search field controller.
  final TextEditingController _searchController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  WorkspacePermission? _permission;

  bool enableColumnView = false;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final PlaylistTileStyles _tileStyles = PlaylistTileStyles();
  final PlaylistStyles _styles = PlaylistStyles();

  @override
  void initState() {
    AppModel().ui.changePage(newPage: AppRoutes.playlists);

    // Fetch playlists.
    fetchData();

    // Add listener in search controller.
    _searchController.addListener(_searchFieldHandler);

    final double screenWidth = MediaQuery.of(GlobalContext.context).size.width;
    enableColumnView = screenWidth < DynamicSize.smallScreenWidth;
    if (enableColumnView ||
        MediaQuery.of(GlobalContext.context).orientation ==
            Orientation.landscape) {
      _tileStyles.playlistTileHeight =
          _tileStyles.landscapeOrientationTileHeight;
    } else {
      _tileStyles.playlistTileHeight =
          _tileStyles.portraitOrientationTileHeight;
      _tileStyles.playlistTileHeight = DynamicSize.size(
          screenWidth: screenWidth, size: _tileStyles.playlistTileHeight);
    }

    // Listen playlist stream.
    playlistStreamSubscription = AppModel()
        .playlist
        .playlistsStream
        .listen((List<Playlist?>? _playlists) {
      playlists = _playlists ?? [];
      if (mounted) setState(() {});
    });

    // Listen favorite playlists stream.
    favoritePlaylistStreamSubscription = AppModel()
        .playlist
        .favoritePlaylistIds
        .listen((List<int?>? _favorites) {
      favoriteIds = _favorites ?? [];
      if (mounted) setState(() {});
    });

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.playlists];
      if (mounted) setState(() {});
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      floatingActionButton: fab(),
      appBar: topBar(),
      body: Stack(
        children: <Widget>[
          body(),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  Widget body() {
    String _title = locals!.itLooksLikeYouDontHaveAnyItemsInYourWorkspaces;
    _title = _title.replaceFirst('%%%', locals!.channels);
    String _subTitle = locals!.wantSomeHelpSettingUpYourFirstItem;
    _subTitle = _subTitle.replaceFirst(
        '%%%', locals!.channels.substring(0, locals!.channels.length - 1));

    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const AccountStatusBar(),
        if (!(_permission?.read ?? false)) const PermissionMessage(),
        if (_permission?.read ?? false)
          Expanded(
            child: playlists.isNotEmpty
                ? RefreshIndicator(
                    onRefresh: () async =>
                        await fetchData(showFullscreenLoading: false),
                    child: CustomReorderableListView(
                      physics: ClampingScrollPhysics(),
                      controller: _scrollController,
                      onReorder: _onReorder,
                      children: List.generate(
                        playlists.length,
                        (index) => Container(
                          key: ValueKey('${playlists[index]?.id}${playlists[index]?.playlistName}'),
                          height: _tileStyles.playlistTileHeight +
                              _tileStyles.tileShadowSectionHeight,
                          child: Column(
                            children: [
                              Expanded(
                                child: PlaylistTile(
                                  playlist: playlists[index],
                                  playlistIsFavorite: favoriteIds
                                      .contains(playlists[index]!.id),
                                  enableColumnView: enableColumnView,
                                  isLoading: (bool _status) {
                                    if (mounted)
                                      setState(() => isLoading = _status);
                                  },
                                ),
                              ),
                              Container(
                                height: _tileStyles.tileShadowSectionHeight,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Theme.of(context)
                                          .disabledColor
                                          .withOpacity(
                                              AppThemes.OPACITY_MIDDLE),
                                      Theme.of(context).scaffoldBackgroundColor,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : NoItems(
                    title: _title,
                    subtitle: _subTitle,
                  ),
          ),
      ],
    );
  }

  Widget fab() {
    return AddButton(
      onPressed: _permission?.create ?? false
          ? () => Dialogs().showMainDialog(
              content: AddPlaylist(), padding: _styles.addPlaylistPadding)
          : null,
    );
  }

  Future<void> fetchData({bool showFullscreenLoading = true}) async {
    if (showFullscreenLoading && mounted) setState(() => isLoading = true);

    AppModel().playlist.getPlaylistsByWorkspaceId();
    AppModel().slide.getFavorites();

    List<Playlist?> _favorites = await AppModel().playlist.getFavorites();

    favoriteIds = [];
    _favorites.forEach((_favorite) => favoriteIds.add(_favorite!.id));

    if (showFullscreenLoading) isLoading = false;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    playlistStreamSubscription.cancel();
    favoritePlaylistStreamSubscription.cancel();
    permissionsStreamSubscription.cancel();
    _searchController.removeListener(_searchFieldHandler);
    _searchController.clear();
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.playlists);
    super.dispose();
  }

  void _searchFieldHandler() {
    if (mounted) {
      String _query = _searchController.text.trim();

      if (_query.isEmpty) {
        playlists =
            AppModel().playlist.playlistsStream.value ?? [];
      } else if (_query.isNotEmpty) {
        List<Playlist?> _playlist = [];
        AppModel()
            .playlist
            .playlistsStream
            .value
            ?.forEach((item) {
          bool hasMatchingWithTags = item!.tags!.contains(_query);
          bool hasMatchingWithPlaylistName =
              item.playlistName!.toLowerCase().contains(_query);
          bool hasMatchingWithSlideNameOrTags = false;

          // disabling sarching user slide name and tags
          /*
          if (!hasMatchingWithTags && !hasMatchingWithPlaylistName) {
            item.slides.forEach((_slide) {
              bool _hasMatchingWithSlideName =
                  _slide.slideName.toLowerCase().contains(_query);
              bool _hasMatchingWithSlideTags = _slide.tags.contains(_query);
              if (_hasMatchingWithSlideName || _hasMatchingWithSlideTags) {
                hasMatchingWithSlideNameOrTags = true;
              }
            });
          }
          */

          if (hasMatchingWithTags ||
              hasMatchingWithPlaylistName ||
              hasMatchingWithSlideNameOrTags) {
            _playlist.add(item);
          }
        });
        playlists = _playlist;
      }
      if (mounted) setState(() {});
    }
  }

  PreferredSize topBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appbarHeight),
      child: TopBar(
        child: TextField(
          style: Theme.of(context)
              .primaryTextTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
          decoration: InputDecoration(
              border: InputBorder.none,
              hintText: locals!.searchChannels,
              hintStyle: Theme.of(context)
                  .primaryTextTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
              prefixIcon: Icon(Icons.search, color: Colors.white)),
          controller: _searchController,
        ),
      ),
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;

    // Selected playlist.
    Playlist? playlist = playlists[oldIndex];

    // Remove old index.
    playlists.removeAt(oldIndex);

    // Indert new index.
    playlists.insert(newIndex, playlist);

    // Emptying order numbers.
    playlistsOrdering = [];

    playlists.forEach((playlist) {
      // Get index.
      int index = playlists.indexOf(playlist);

      // Added reordered slide into reorder object.
      playlistsOrdering.add({"id": playlist!.id, "positionNumber": index});
    });

    // Reorder slides
    AppModel().playlist.reorderPlaylists(reorderedData: playlistsOrdering);

    if (mounted) setState(() {});
  }
}
