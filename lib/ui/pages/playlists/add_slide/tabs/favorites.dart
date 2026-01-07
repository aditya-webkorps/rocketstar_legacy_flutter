import 'package:rxdart/rxdart.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/favorite_slides.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/favorites_playlist.dart';

class FavoritesTab extends StatefulWidget {
  final Function(bool, String) loading;
  final BehaviorSubject<String>? queryStream;
  final int? playlistId;
  FavoritesTab({
    required this.loading,
    required this.queryStream,
    required this.playlistId,
  });

  @override
  _FavoritesTabState createState() => _FavoritesTabState();
}

class _FavoritesTabState extends State<FavoritesTab>
    with TickerProviderStateMixin {
  // Tab's controller.
  late TabController _tabController;

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  @override
  void initState() {
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _tabs(),
        _tabsView(),
      ],
    );
  }

  Widget _tabs() {
    return TabBar(
      controller: _tabController,
      indicatorColor: Theme.of(context).primaryColorLight,
      tabs: <Widget>[
        Tab(child: Text(locals.favoriteChannels)),
        Tab(child: Text(locals.favoriteSlides)),
      ],
    );
  }

  Widget _tabsView() {
    return Expanded(
      child: TabBarView(
        controller: _tabController,
        children: <Widget>[
          FavoritesPlaylistsTab(
            loading: widget.loading,
            queryStream: widget.queryStream,
            playlistId: widget.playlistId,
          ),
          FavoritesSlidesTab(
            loading: widget.loading,
            queryStream: widget.queryStream,
            playlistId: widget.playlistId,
          ),
        ],
      ),
    );
  }
}
