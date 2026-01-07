import 'dart:async';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:rxdart/subjects.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/ui/widgets/expansion_tile.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/tabs_styles.dart';

class MyChannelsAndSlides extends StatefulWidget {
  final Function(bool, String) loading;
  final BehaviorSubject<String>? queryStream;
  final int? playlistId;
  MyChannelsAndSlides({
    required this.loading,
    required this.queryStream,
    required this.playlistId,
  });

  @override
  _MyChannelsAndSlidesState createState() => _MyChannelsAndSlidesState();
}

class _MyChannelsAndSlidesState extends State<MyChannelsAndSlides>
    with TickerProviderStateMixin {
  // Playlists stream subscription object.
  late StreamSubscription playlistsStream;

  // Search querye subscription object.
  late StreamSubscription searchQuery;

  // List of Playlist objects.
  List<Playlist?> playlists = [];

  // Search query.
  String? query;

  // Localization objects.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // All tiles are expanded.
  bool expandedTiles = true;

  // Arrow animation controller object.
  late AnimationController animationController;

  // Arrow animation value.
  late Animation<double> animation;

  // Arrow animation Curve.
  final Animatable<double> curveAnimation = CurveTween(curve: Curves.linear);

  // Animation start and end values/
  final Animatable<double> angleAnimation = Tween<double>(begin: 0.0, end: pi);

  bool searchInPlaylists = false;

  final TabsStyles _styles = TabsStyles();

  @override
  void initState() {
    // Listen search query.
    searchQuery = widget.queryStream!.listen((_query) {
      query = _query.trim().toLowerCase();
      searchInPlaylists = true;
      if (mounted) setState(() {});
    });

    // Listen playlist stream changes.
    playlistsStream = AppModel()
        .playlist
        .playlistsStream
        .listen((List<Playlist?>? _playlists) {
      if (mounted) setState(() => playlists = _playlists ?? []);
    });

    // Initial animation controller.
    animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );

    // Combine animation objects.
    animation = animationController.drive(angleAnimation.chain(curveAnimation));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    search();
    return Column(
      children: <Widget>[
        expandAndCollapseButtons(),
        Expanded(
          child: ListView.builder(
            itemCount: playlists.length,
            itemBuilder: (BuildContext context, int index) =>
                playlistExpansionTile(playlist: playlists[index]),
          ),
        ),
      ],
    );
  }

  void search() {
    if (searchInPlaylists) {
      // Get all playlists.
      playlists = AppModel().playlist.playlistsStream.value ?? [];
      // If playlists is not empty.
      if (mounted && playlists.isNotEmpty) {
        // Get all playlists.
        List<Playlist?> _playlists =
            AppModel().playlist.playlistsStream.value ?? [];
        // If query not empty.
        if (query != null && query!.isNotEmpty) {
          // Initial values.
          playlists = [];

          for (var _playlist in _playlists) {
            bool hasMatchingWithTags = _playlist!.tags!.contains(query);
            bool hasMatchingWithPlaylistName =
                _playlist.playlistName!.toLowerCase().contains(query!);

            // If the query and the playlist name/tag match.
            if (hasMatchingWithTags || hasMatchingWithPlaylistName) {
              // Add playlist to the funded slides.
              playlists.add(_playlist);
              continue;
            } else {
              List<Slide> _slides = [];
              for (var _slide in _playlist.slides!) {
                // If the query and the slide name match.
                if (_slide.slideName!.toLowerCase().contains(query!)) {
                  // Add slide to the funded slides.
                  _slides.add(_slide);
                }
              }

              // If founded slides exists,
              // overwrite playlist's slides and add to the funded playlists.
              if (_slides.isNotEmpty) {
                Playlist newPLaylist = Playlist.fromMap(_playlist.toMap());
                newPLaylist.slides = _slides;
                playlists.add(newPLaylist);
              }
            }
          }
          searchInPlaylists = false;
        }
      }
    }
  }

  Widget slideItem({required Slide slide, required int? playlistId}) {
    return InkWell(
      onTap: () async {
        widget.loading(true, 'playlistsAndSlides');
        await AppModel().slide.copySlide(
              slide: slide,
              playlistId: playlistId,
            );
        widget.loading(true, 'playlistsAndSlides');
        Navigator.of(context).pop();
      },
      child: Container(
        height: _styles.slideTypeHeight,
        alignment: Alignment.centerLeft,
        padding: _styles.slideTypePaddingVertical,
        child: Row(
          children: <Widget>[
            Container(
              width: _styles.slideTypeImageWidth,
              padding: _styles.appIconhorizontalPadding,
              child: CachedNetworkImage(
                fit: BoxFit.fitHeight,
                placeholder: (_, __) =>
                    Image.asset(AppImages.boldcastLargeLogo),
                errorWidget: (_, __, ___) =>
                    Image.asset(AppImages.boldcastLargeLogo),
                alignment: Alignment.center,
                imageUrl:
                    '${slide.location}${BoldcastUrls().preview}?time=${slide.modifiedTimestamp}',
                httpHeaders: {'Authorization': ApiHeaders.authorization},
              ),
            ),
            Text(
              slide.slideName!,
              style: TextStyle(color: Theme.of(context).secondaryHeaderColor),
            )
          ],
        ),
      ),
    );
  }

  Widget playlistExpansionTile({required Playlist? playlist}) {
    String? imageLocation;
    List<Slide>? _allSlides = [];

    for (var _playlist
        in AppModel().playlist.playlistsStream.value ?? []) {
      if (_playlist!.id == playlist!.id) {
        _allSlides = _playlist.slides;
        break;
      }
    }

    if (_allSlides!.isNotEmpty) {
      for (int index = 0; index < _allSlides.length; index++) {
        bool _slideIsEnable =
            AppModel().slide.slideIsEnables(slide: _allSlides[index]);

        if (_slideIsEnable) {
          imageLocation = _allSlides[index].location;
          break;
        }
      }
    }

    return CustomExpansionTile(
      initiallyExpanded: expandedTiles,
      title: Row(
        children: <Widget>[
          Container(
            width: _styles.slideTypeImageWidth,
            height: 50,
            padding: _styles.appIconhorizontalPadding,
            child: CachedNetworkImage(
              fit: BoxFit.cover,
              placeholder: (_, __) => Image.asset(AppImages.boldcastLargeLogo),
              errorWidget: (_, __, ___) =>
                  Image.asset(AppImages.boldcastLargeLogo),
              alignment: Alignment.center,
              imageUrl: '$imageLocation${BoldcastUrls().preview}',
              httpHeaders: {'Authorization': ApiHeaders.authorization},
            ),
          ),
          Expanded(
            child: Text(
              playlist!.playlistName!,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .primaryTextTheme
                  .titleMedium
                  ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
            ),
          )
        ],
      ),
      children: List.generate(
        playlist.slides!.length,
        (int index) => slideItem(
            slide: playlist.slides![index], playlistId: widget.playlistId),
      ),
    );
  }

  Widget expandAndCollapseButtons() {
    String text = locals.collapseAll;
    if (!expandedTiles) text = locals.expandAll;

    return Container(
      margin: _styles.expandAndCollapseButtonsTopMargin,
      height: _styles.expandAndCollapseButtonsHeight,
      child: MaterialButton(
        onPressed: () async {
          animation.isCompleted
              ? animationController.reverse()
              : animationController.forward();
          if (mounted) setState(() => expandedTiles = !expandedTiles);
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: _styles.expandAndCollapseIconHorizontalPadding,
              child: AnimatedBuilder(
                animation: animationController,
                builder: (context, child) => Transform.rotate(
                  angle: animation.value,
                  child: Icon(
                    CustomIcons.collapse,
                    color: Theme.of(context).colorScheme.secondary,
                    size: _styles.expandAndCollapseIconSize,
                  ),
                ),
              ),
            ),
            Text(text),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    playlistsStream.cancel();
    searchQuery.cancel();
    super.dispose();
  }
}
