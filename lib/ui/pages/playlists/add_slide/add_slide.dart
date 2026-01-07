import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/OAuth_connection.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/add_slide_styles.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/apps.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/favorites.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/my_channels_and_slides.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';

class AddSlidePage extends StatefulWidget {
  final int? playlistId;
  AddSlidePage({required this.playlistId});

  @override
  _AddSlidePageState createState() => _AddSlidePageState();
}

class _AddSlidePageState extends State<AddSlidePage>
    with TickerProviderStateMixin {
  final BehaviorSubject<String> queryStream = BehaviorSubject<String>();

  StreamSubscription? playlistsStreamSubscription;
  // Loading status.
  bool isLoading = false;

  /// Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  /// Search text field controller.
  final TextEditingController _searchController = TextEditingController();

  TabController? _tabController;

  Playlist? playlist;

  OAuthConnection? connection;

  String? query;

  final AddSlideStyles _styles = AddSlideStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Scaffold(
          endDrawer: endDrawer(),
          appBar: topBar(),
          body: body(),
        ),
        if (isLoading) Dialogs().showLoading()
      ],
    );
  }

  Widget body() {
    return Column(
      children: <Widget>[
        TabBar(
          controller: _tabController,
          indicatorColor: Theme.of(context).primaryColor,
          tabs: <Widget>[
            Tab(text: locals.apps),
            Tab(text: locals.myChannelsAndSlides),
            Tab(text: locals.slideFavoritesTab),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: <Widget>[
              AppsTab(
                playlist: playlist,
                queryStream: queryStream,
                loading: (bool status, String origin) {
                  if (mounted) setState(() => isLoading = status);
                },
              ),
              MyChannelsAndSlides(
                queryStream: queryStream,
                playlistId: widget.playlistId,
                loading: (bool status, String origin) {
                  if (mounted) setState(() => isLoading = status);
                },
              ),
              FavoritesTab(
                queryStream: queryStream,
                playlistId: widget.playlistId,
                loading: (bool status, String origin) {
                  if (mounted) setState(() => isLoading = status);
                },
              )
            ],
          ),
        )
      ],
    );
  }

  @override
  void dispose() {
    playlistsStreamSubscription?.cancel();
    queryStream.close();
    super.dispose();
  }

  Future<void> fetchPlaylist() async {
    if (mounted) setState(() => isLoading = true);
    await AppModel().playlist.getPlaylist(playlistId: widget.playlistId);
    if (mounted) setState(() => isLoading = false);
  }

  PreferredSize topBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appbarPreferredSize),
      child: TopBar(
        showBackButton: true,
        child: TextField(
          style: Theme.of(context)
              .primaryTextTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: locals.search,
            hintStyle: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
          ),
          controller: _searchController,
          onChanged: (_) => queryStream.sink.add(_searchController.text),
        ),
      ),
    );
  }

  Widget endDrawer() {
    return EndDrawer(
      onWorkspaceChanged: (bool status, String newWorkspaceId) {
        if (mounted) setState(() => isLoading = !status);
      },
    );
  }

  Future<void> getSlideTypes() async {
    if (mounted) setState(() => isLoading = true);
    await AppModel().slide.getSlideTypes();
    if (mounted) setState(() => isLoading = false);
  }

  void init() {
    getSlideTypes();
    AppModel().slide.getFavorites();
    AppModel().playlist.getFavorites();

    _tabController = TabController(initialIndex: 0, length: 3, vsync: this);

    playlistsStreamSubscription =
        AppModel().playlist.playlistsStream.listen((_playlists) {
      if (mounted && (_playlists ?? []).isNotEmpty) {
        _playlists?.firstWhere(
          (_playlist) {
            if (widget.playlistId == _playlist!.id) {
              setState(() => playlist = _playlist);
              return true;
            }
            return false;
          },
          orElse: () => null,
        );
      }
    });
    getConnection();
  }

  Future<void> getConnection() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    OAuthConnection? _connection =
        await AppModel().workspaces.getConnections(workspaceId: '$workspaceId');
    connection = _connection;
    if (mounted) setState(() {});
  }
}
