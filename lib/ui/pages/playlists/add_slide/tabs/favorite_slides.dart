import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:rxdart/subjects.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/tabs_styles.dart';

class FavoritesSlidesTab extends StatefulWidget {
  final Function(bool, String) loading;
  final BehaviorSubject<String>? queryStream;
  final int? playlistId;
  FavoritesSlidesTab({
    required this.loading,
    required this.queryStream,
    required this.playlistId,
  });

  @override
  _FavoritesSlidesTabState createState() => _FavoritesSlidesTabState();
}

class _FavoritesSlidesTabState extends State<FavoritesSlidesTab>
    with TickerProviderStateMixin {
  // Favorite slides subscription object.
  late StreamSubscription favoriteSlidesStream;

  // Search querye subscription object.
  late StreamSubscription searchQuery;

  // List of Slide objects.
  List<Slide?> slides = [];

  // Search query.
  String? query;

  // Localization objects.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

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

    // Listen favorite slide stream changes.
    favoriteSlidesStream =
        AppModel().slide.favoriteSlides.listen((List<Slide?>? _slides) {
      // Get favorite slides.
      if (mounted) setState(() => slides = _slides ?? []);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    search();
    if (slides.isEmpty)
      return Center(child: Text('${locals.no} ${locals.favoriteSlides}'));
    return ListView.builder(
      itemCount: slides.length,
      itemBuilder: (BuildContext context, int index) =>
          slideItem(slide: slides[index]!, playlistId: widget.playlistId),
    );
  }

  void search() {
    if (searchInPlaylists && mounted) {
      // Initial slides list.
      slides = [];
      for (var _slide
          in AppModel().slide.favoriteSlides.value ?? []) {
        bool hasMatchingWithTags = _slide!.tags!.contains(query);
        bool hasMatchingWithSlideName =
            _slide.slideName!.toLowerCase().contains(query!);
        bool isFavorite =
            (AppModel().slide.favoriteSlidesIds.value ?? [])
                .contains(_slide.id);

        // If slide is favorite and has some matching, add to founded slides.
        if (isFavorite && (hasMatchingWithSlideName || hasMatchingWithTags)) {
          slides.add(_slide);
        }
      }
      setState(() => searchInPlaylists = false);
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

  @override
  void dispose() {
    favoriteSlidesStream.cancel();
    searchQuery.cancel();
    super.dispose();
  }
}
