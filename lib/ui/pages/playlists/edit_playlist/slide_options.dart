import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/apps.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/playlist_options_styles.dart';
import 'package:boldcast_v3/ui/pages/playlists/slide_shedule/slide_schedule_page.dart';
import 'package:url_launcher/url_launcher.dart';

class SlideOptions extends StatefulWidget {
  final Slide slide;
  final bool? isLocked;
  final int? playlistId;
  final Function(bool) isLoading;

  SlideOptions({
    required this.slide,
    required this.playlistId,
    required this.isLoading,
    required this.isLocked,
  });

  @override
  _SlideOptionsState createState() => _SlideOptionsState();
}

class _SlideOptionsState extends State<SlideOptions> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  bool isLoading = false;

  final PlaylistOptionsStyles _styles = PlaylistOptionsStyles();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Column(
          children: <Widget>[
            _header(),
            _schedule(),
            _edit(),
            _makeAnnouncement(),
            _duplicate(),
            _delete(),
          ],
        ),
        if (isLoading) Dialogs().showLoading(color: Colors.transparent)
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
            locals.slide,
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

  Widget _schedule() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          Icons.schedule,
          color: !widget.isLocked!
              ? Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)
              : Theme.of(context).disabledColor,
        ),
        title: Text(
          locals.schedule,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                color: !widget.isLocked!
                    ? Theme.of(context).secondaryHeaderColor
                    : Theme.of(context).disabledColor,
              ),
        ),
        onTap: !widget.isLocked!
            ? () {
                Navigator.of(context).pop();
                Dialogs().showMainDialog(
                    content: SlideSchedulePage(slide: widget.slide),
                    expandedByHeight: false);
              }
            : null,
      ),
    );
  }

  Widget _makeAnnouncement() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          Icons.announcement,
          color: !widget.isLocked!
              ? Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)
              : Theme.of(context).disabledColor,
        ),
        title: Text(
          locals.makeAnnouncement,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: !widget.isLocked!
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).disabledColor),
        ),
        onTap: !widget.isLocked!
            ? () {
                Navigator.of(context).pop();
                Navigator.of(context)
                    .push(AppRoutes.makeAnnouncement(slide: widget.slide));
              }
            : null,
      ),
    );
  }

  Widget _delete() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(
          AppImages.delete,
          width: _styles.tileIconWidth,
          color: !widget.isLocked!
              ? Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)
              : Theme.of(context).disabledColor,
        ),
        title: Text(
          locals.delete,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: !widget.isLocked!
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).disabledColor),
        ),
        onTap: !widget.isLocked!
            ? () async {
                // Close playlist options dialog.
                Navigator.of(context).pop();

                // Show confirmation dialog and get status.
                final bool confirmed = await Dialogs().showConformationDialog(
                  title: locals.deleteSlide,
                  description: locals.youAreAboutToDeleteSlide,
                );

                // If request confirmed, delete slide.
                if (confirmed) {
                  widget.isLoading(true);
                  await AppModel().slide.deleteSlide(slide: widget.slide);
                  widget.isLoading(false);
                }
              }
            : null,
      ),
    );
  }

  Widget _duplicate() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.copy,
          size: _styles.tileIconWidth,
          color: !widget.isLocked!
              ? Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)
              : Theme.of(context).disabledColor,
        ),
        title: Text(
          locals.duplicate,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: !widget.isLocked!
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).disabledColor),
        ),
        onTap: !widget.isLocked!
            ? () async {
                if (mounted) {
                  setState(() {
                    isLoading = true;
                  });
                }

                await AppModel().slide.copySlide(
                      slide: widget.slide,
                      playlistId: widget.playlistId,
                    );
                if (mounted) {
                  setState(() {
                    isLoading = false;
                  });
                }

                Navigator.of(context).pop();
              }
            : null,
      ),
    );
  }

  Widget _edit() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.edit,
          size: _styles.tileIconWidth,
          color: !widget.isLocked!
              ? Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)
              : Theme.of(context).disabledColor,
        ),
        title: Text(
          locals.edit,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: !widget.isLocked!
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).disabledColor),
        ),
        onTap: !widget.isLocked!
            ? () async {
                Navigator.of(context).pop();
                if (widget.slide.slideType?.allowOnMobile ?? false) {
                  showGeneralDialog(
                    context:
                        AppKeys.navigatorKey.currentState!.overlay!.context,
                    transitionDuration: Duration(milliseconds: 300),
                    barrierLabel: 'barrierLabel',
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
                    String url =
                        '${BoldcastUrls().channelEdit}${widget.playlistId}';

                    await launch(url);
                  }
                }
              }
            : null,
      ),
    );
  }
}
