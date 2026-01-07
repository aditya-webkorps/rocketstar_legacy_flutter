import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/ui/pages/schedules/schedule_options/schedule_options.dart';
import 'package:boldcast_v3/ui/pages/schedules/schedule_tile/schedule_tile_styles.dart';

class ScheduleTile extends StatefulWidget {
  final Schedule? schedule;
  final Function(bool) isLoading;
  final WorkspacePermission? permission;

  ScheduleTile({
    required this.schedule,
    required this.isLoading,
    required this.permission,
  });

  @override
  _ScheduleTileState createState() => _ScheduleTileState();
}

class _ScheduleTileState extends State<ScheduleTile> {
  List<int?> scheduledPlaylist = [];
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final ScheduleTileStyles _styles = ScheduleTileStyles();

  @override
  void initState() {
    scheduledPlaylist = [];

    // Get scheduled playlist identifiers.
    scheduledPlaylist = List.generate(
        widget.schedule!.scheduledPlaylists!.length,
        (int index) =>
            widget.schedule!.scheduledPlaylists![index].playlist!.id as int?);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _styles.scheduleTileHeight = AppModel().ui.deviceIsIpad
        ? _styles.scheduleTileMaxHeight
        : _styles.scheduleTileMinHeight;
    return Container(
      height: _styles.scheduleTileHeight,
      child: InkWell(
        onTap: widget.permission?.update ?? false
            ? () {
                Navigator.of(context)
                    .push(AppRoutes.editSchedule(schedule: widget.schedule));
              }
            : null,
        child: Row(
          children: <Widget>[
            dragIcon(),
            image(),
            info(),
            options(),
          ],
        ),
      ),
    );
  }

  Widget options() {
    return IconButton(
      icon: Icon(Icons.more_vert),
      onPressed: () {
        Dialogs().showMainDialog(
          content: ScheduleOptions(
              schedule: widget.schedule, isLoading: widget.isLoading),
        );
      },
    );
  }

  Widget info() {
    bool enableColumnView =
        MediaQuery.of(context).size.width < DynamicSize.smallScreenWidth;

    // Schedule's start date.
    DateTime? startDate;

    // Schedule's end date.
    DateTime? endDate;

    // Get initial date value.
    String date = locals.weekly;

    // If start date is not null. milliseconds convert to DateTime.
    if (widget.schedule?.startDate != null)
      startDate = DateTime.fromMillisecondsSinceEpoch(
          widget.schedule!.startDate!.toInt());

    // If end date is not null. milliseconds convert to DateTime.
    if (widget.schedule?.endDate != null)
      endDate = DateTime.fromMillisecondsSinceEpoch(
          widget.schedule!.endDate!.toInt());

    // If schedule's have both dates, initialize date text.
    if (startDate != null && endDate != null)
      date =
          '${DateHelper.mmmd.format(startDate)} - ${DateHelper.mmmd.format(endDate)}';

    // Initial widgets list.
    List<Widget> widgets = [];

    // Inital styles/
    TextStyle headerTextStyle = Theme.of(context)
        .primaryTextTheme
        .bodyMedium
        ?.copyWith(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_BOLD) ?? TextStyle(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_BOLD);

    TextStyle scheduleNameTextStyle = Theme.of(context)
        .primaryTextTheme
        .bodyMedium
        ?.copyWith(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_REGULAR) ?? TextStyle(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_REGULAR);

    // Depends screen width set widgets list and styles.
    if (enableColumnView) {
      headerTextStyle = Theme.of(context).primaryTextTheme.labelSmall?.copyWith(
          color: Theme.of(context).secondaryHeaderColor,
          letterSpacing: 0,
          fontWeight: AppThemes.FONTWEIGHT_BOLD) ?? TextStyle(
          color: Theme.of(context).secondaryHeaderColor,
          letterSpacing: 0,
          fontWeight: AppThemes.FONTWEIGHT_BOLD);
      scheduleNameTextStyle = Theme.of(context)
          .primaryTextTheme
          .labelSmall
          ?.copyWith(
              color: Theme.of(context).secondaryHeaderColor,
              letterSpacing: 0,
              fontWeight: AppThemes.FONTWEIGHT_REGULAR) ?? TextStyle(
              color: Theme.of(context).secondaryHeaderColor,
              letterSpacing: 0,
              fontWeight: AppThemes.FONTWEIGHT_REGULAR);
      widgets = [
        Text(locals.scheduleName, style: headerTextStyle),
        Text(widget.schedule!.scheduleName!, style: scheduleNameTextStyle),
        Text(locals.dateRange, style: headerTextStyle),
        Text(date, style: scheduleNameTextStyle),
      ];
    } else {
      widgets = [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            Expanded(
              child: Text(
                locals.scheduleName,
                style: headerTextStyle,
                textAlign: TextAlign.start,
                overflow: TextOverflow.fade,
              ),
            ),
            Expanded(
              child: Text(
                locals.dateRange,
                style: headerTextStyle,
                textAlign: TextAlign.center,
                overflow: TextOverflow.fade,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                widget.schedule!.scheduleName ?? '',
                style: scheduleNameTextStyle,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.start,
              ),
            ),
            Expanded(
              child: Text(
                date,
                style: scheduleNameTextStyle,
                textAlign: TextAlign.center,
                overflow: TextOverflow.fade,
              ),
            )
          ],
        )
      ];
    }

    return Expanded(
      child: Container(
        margin: EdgeInsets.only(left: _styles.scheduleInfoMarginLeft),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: widgets,
        ),
      ),
    );
  }

  Widget image() {
    String? slideImage;
    if ((AppModel().playlist.playlistsStream.value ?? [])
        .isNotEmpty) {
      for (Playlist? playlist
          in AppModel().playlist.playlistsStream.value ?? []) {
        if (scheduledPlaylist.contains(playlist!.id)) {
          for (Slide slide in playlist.slides!) {
            bool slideIsEnable = AppModel().slide.slideIsEnables(slide: slide);
            if (slideIsEnable) {
              slideImage =
                  '${slide.location}${BoldcastUrls().preview}?time=${slide.modifiedTimestamp}';
              break;
            }
          }
        }
        if (slideImage != null && slideImage.trim().isNotEmpty) break;
      }
    }

    return Container(
      height: _styles.scheduleTileHeight - 20,
      width: DynamicSize.size(
          screenWidth: MediaQuery.of(context).size.width,
          size: _styles.scheduleImageSize),
      // width: scheduleImageSize,
      decoration:
          BoxDecoration(borderRadius: _styles.scheduleImageBorderRadius),
      // alignment: Alignment.center,
      child: slideImage != null
          ? CachedNetworkImage(
              fit: BoxFit.fitWidth,
              placeholder: (_, __) => Image.asset(
                AppImages.boldcastLargeLogo,
                fit: BoxFit.fitWidth,
              ),
              errorWidget: (_, __, ___) => Image.asset(
                AppImages.boldcastLargeLogo,
                fit: BoxFit.fitWidth,
              ),
              // alignment: Alignment.center,
              imageUrl: slideImage,
              httpHeaders: {'Authorization': ApiHeaders.authorization},
            )
          : Image.asset(
              AppImages.boldcastLargeLogo,
              fit: BoxFit.fitWidth,
            ),
    );
  }

  Widget dragIcon() {
    return Container(
      margin: _styles.scheduleItemIconMarginAll,
      child: Icon(
        Icons.menu,
        color: Theme.of(context)
            .secondaryHeaderColor
            .withOpacity(AppThemes.OPACITY_MIDDLE),
      ),
    );
  }
}
