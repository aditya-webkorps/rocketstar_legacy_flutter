import 'dart:async';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/slide_errors/slide_errors.dart';
import 'package:boldcast_v3/ui/widgets/badges.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/apps.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/slide_options.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/draggable_slide_tile_style.dart';

class DraggableSlideTile extends StatefulWidget {
  final int? playlistId;
  final String? playlistPlayerKey;
  final Slide slide;
  final Function(bool) isLoading;

  DraggableSlideTile({
    required this.slide,
    required this.playlistId,
    required this.playlistPlayerKey,
    required this.isLoading,
  });

  @override
  _DraggableSlideTileState createState() => _DraggableSlideTileState();
}

class _DraggableSlideTileState extends State<DraggableSlideTile> {
  bool slideIsFavorite = false;
  Playlist? playlist;

  StreamSubscription? playlistStreamSubscription;
  final GlobalKey slideKey = GlobalKey();

  final DraggableSlideTileStyles _styles = DraggableSlideTileStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if ((AppModel().slide.favoriteSlidesIds.value ?? [])
        .isNotEmpty) {
      slideIsFavorite =
          (AppModel().slide.favoriteSlidesIds.value ?? [])
              .contains(widget.slide.id);
    }

    bool needsEnable = true;

    if (widget.slide.slideType?.requiresProfessional ?? false) {
      needsEnable = false;
      needsEnable = AppModel()
                  .accounts
                  .billingInfoStream
                  .value
                  ?.subscription
                  ?.id ==
              3 ||
          AppModel()
                  .accounts
                  .billingInfoStream
                  .value
                  ?.subscription
                  ?.id ==
              4;
    }

    return Opacity(
      opacity: needsEnable ? 1 : AppThemes.OPACITY_MIDDLE,
      child: AbsorbPointer(
        absorbing: !needsEnable,
        child: Container(
          height: _styles.slideTileHeight,
          width: MediaQuery.of(context).size.width,
          color: Colors.transparent,
          child: Stack(
            children: [
              slide(),
              if (!needsEnable) const StarBadge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget slide() {
    return GestureDetector(
      onTap: () async {
        if (!playlist!.isLocked) {
          showGeneralDialog(
            context: AppKeys.navigatorKey.currentState!.overlay!.context,
            transitionDuration: Duration(milliseconds: 300),
            barrierLabel:
                AppKeys.navigatorKey.currentState!.overlay!.context.toString(),
            barrierDismissible: true,
            barrierColor: Theme.of(context)
                .disabledColor
                .withOpacity(AppThemes.OPACITY_MIDDLE),
            pageBuilder: (BuildContext context2, anim1, anim2) =>
                SlideFormDialog(
              type: widget.slide.slideType,
              playlistId: widget.playlistId,
              slide: widget.slide,
            ),
          );
        } else if (!(widget.slide.slideType?.allowOnMobile ?? false)) {
          // Show confirmation dialog.
          bool accepted = await Dialogs().showConformationDialog(
            description:
                AppLocalizations().thisCastIsNotSupportedIntheMobileApp,
            title: '',
            acceptButtonName: AppLocalizations().goToBOLDcast,
            denyButtonName: AppLocalizations().cancel,
          );

          /// If user tapped `goToBOLDcast`, open url in browser.
          if (accepted) {
            String url = '${BoldcastUrls().channelEdit}${widget.playlistId}';
            await launch(url);
          }
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          dragIcon(),
          slideImage(),
          slideInfo(),
          errorIcon(),
          slidePreview(),
          slideFavorite(),
          slideOptions()
        ],
      ),
    );
  }

  Widget slideFavorite() {
    Color favoriteButtonColor = Theme.of(context).secondaryHeaderColor;
    if (slideIsFavorite)
      favoriteButtonColor = Theme.of(context).primaryColorDark;

    return GestureDetector(
      key: ValueKey(
          '${widget.playlistId}${widget.slide.id}${widget.slide.location}'),
      child: Icon(
        slideIsFavorite ? Icons.favorite : Icons.favorite_border,
        color: favoriteButtonColor,
        size: _styles.slideFavoriteIconSize,
      ),
      onTap: () {
        if (slideIsFavorite) {
          AppModel().slide.deleteSlideFromFavorites(slideId: widget.slide.id);
        } else if (!slideIsFavorite) {
          AppModel().slide.addPlaylistToFavorites(resourceId: widget.slide.id);
        }
        slideIsFavorite = !slideIsFavorite;
        if (mounted) setState(() {});
      },
    );
  }

  Widget slidePreview() {
    return Container(
      margin: _styles.slideItemIconMarginAll,
      child: IconButton(
        key: slideKey,
        icon: Icon(CustomIcons.preview),
        onPressed: () async {
          String url =
              '${BoldcastUrls().playerUrl}${widget.playlistPlayerKey}/${widget.slide.id}';
          UsersResponse<String> data = await AppModel().auth.getToken();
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
        },
      ),
    );
  }

  Widget slideOptions() {
    return Container(
      margin: _styles.slideItemIconMarginAll,
      child: IconButton(
        icon: Icon(Icons.more_vert),
        onPressed: () => Dialogs().showMainDialog(
          content: SlideOptions(
              isLocked: playlist!.isLocked,
              slide: widget.slide,
              playlistId: widget.playlistId,
              isLoading: widget.isLoading),
        ),
      ),
    );
  }

  Widget slideInfo() {
    final String _duration =
        AppModel().slide.slideDuration(slide: widget.slide);
    return Expanded(
      child: Container(
        margin: _styles.slideInfoMarginLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              widget.slide.slideName!,
              overflow: TextOverflow.clip,
              style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).secondaryHeaderColor,
                  fontSize:
                      (Theme.of(context).primaryTextTheme.bodyMedium?.fontSize ?? 14) - 2) ?? TextStyle(
                  color: Theme.of(context).secondaryHeaderColor),
            ),
            if (widget.slide.slideType?.name != null)
              Text(
                widget.slide.slideType!.name!,
                overflow: TextOverflow.clip,
                style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).secondaryHeaderColor,
                    fontSize:
                        (Theme.of(context).primaryTextTheme.bodyMedium?.fontSize ?? 14) -
                            2) ?? TextStyle(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).secondaryHeaderColor),
              ),
            Text(
              _duration,
              overflow: TextOverflow.clip,
              style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    fontSize:
                        (Theme.of(context).primaryTextTheme.bodyMedium?.fontSize ?? 14) - 2,
                    color: Theme.of(context).secondaryHeaderColor,
                  ) ?? TextStyle(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).secondaryHeaderColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget slideImage() {
    bool isEnabled = AppModel().slide.slideIsEnables(slide: widget.slide);

    return Container(
      height: _styles.slideImageSize,
      width: _styles.slideImageSize,
      decoration: BoxDecoration(borderRadius: _styles.slideImageBorderRadius),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CachedNetworkImage(
            fit: BoxFit.fitHeight,
            placeholder: (_, __) => Image.asset(AppImages.boldcastLargeLogo),
            errorWidget: (_, __, ___) =>
                Image.asset(AppImages.boldcastLargeLogo),
            alignment: Alignment.center,
            imageUrl:
                '${widget.slide.location}${BoldcastUrls().preview}?time=${widget.slide.modifiedTimestamp}',
            httpHeaders: {'Authorization': ApiHeaders.authorization},
          ),
          if (!isEnabled)
            Container(
              alignment: Alignment.center,
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
              child: Text(
                AppLocalizations.of(context)!.disabled,
                style: Theme.of(context)
                    .primaryTextTheme
                    .titleMedium
                    ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
              ),
            )
        ],
      ),
    );
  }

  Widget dragIcon() {
    return Container(
      margin: _styles.slideItemIconMarginAll,
      child: Icon(
        Icons.dehaze,
        color: Theme.of(context)
            .secondaryHeaderColor
            .withOpacity(AppThemes.OPACITY_MIDDLE),
      ),
    );
  }

  Widget errorIcon() {
    Widget child = Container();
    if (widget.slide.errors?.isNotEmpty ?? false) {
      child = GestureDetector(
        child: Icon(
          Icons.error_outline,
          color: Theme.of(context).primaryColorDark,
        ),
        onTap: () => Dialogs().showMainDialog(
          content: SlideErrors(
            slide: widget.slide,
            dispose: () {
              if (widget.slide.errors?.isEmpty ?? true) {
                Future.delayed(Duration(milliseconds: 300),
                    () => Navigator.of(context).pop());
              }
              if (mounted) setState(() {});
            },
          ),
        ),
      );
    }

    return child;
  }

  void init() {
    playlistStreamSubscription =
        AppModel().playlist.playlistsStream.listen((playlists) {
      for (var _playlist in playlists ?? []) {
        if (_playlist!.id == widget.playlistId) {
          if (mounted) setState(() => playlist = _playlist);
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    playlistStreamSubscription?.cancel();
    super.dispose();
  }
}
