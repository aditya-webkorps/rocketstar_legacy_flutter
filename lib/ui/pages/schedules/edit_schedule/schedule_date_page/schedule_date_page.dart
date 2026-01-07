import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/management/schedules/schedules.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/scheduled_playlist.dart';
import 'package:boldcast_v3/ui/pages/schedules/edit_schedule/schedule_date_page/schedule_date_page_styles.dart';

class ScheduleDatePage extends StatefulWidget {
  final ScheduledPlaylist? scheduledPlaylist;
  final int? scheduleId;

  ScheduleDatePage({
    this.scheduledPlaylist,
    required this.scheduleId,
  });

  @override
  _ScheduleDatePageState createState() => _ScheduleDatePageState();
}

class _ScheduleDatePageState extends State<ScheduleDatePage> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Selected values.
  // int? selectedStartWeekday;
  // int? selectedEndWeekday;
  int? selectedStartHour;
  int? selectedEndHour;
  int? selectedStartMinute;
  int? selectedEndMinute;
  int? selectedPlaylistId;

  // Dropdown items.
  List<DropdownMenuItem<int>> playlistsDropdownItems = [];
  List<DropdownMenuItem<int>> weekdaysDropdownItems = [];
  List<DropdownMenuItem<int>> hoursDropdownItems = [];
  List<DropdownMenuItem<int>> minutesDropdownItems = [];
  ScheduledPlaylist? changedScheduledPlaylist;
  Map<int, bool> selectedDays = {};
  final ScheduleDatePageStyles _styles = ScheduleDatePageStyles();

  String rangeErrorMessage = '';

  @override
  void initState() {
    // Get selected playlist id.
    selectedPlaylistId ??= widget.scheduledPlaylist?.playlist?.id?.toInt();

    // Generate dropdown items.
    playlistsDropdownItems = List.generate(
        (AppModel().playlist.playlistsStream.value ?? []).length,
        (int index) {
      return DropdownMenuItem<int>(
        value:
            AppModel().playlist.playlistsStream.value?[index]!.id,
        child: Text(AppModel()
                .playlist
                .playlistsStream
                .value?[index]!
                .playlistName ??
            ''),
      );
    });

    initializeDropdowns();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _playlists(),
          Container(height: _styles.dateDividerHeight),
          checkboxes(),
          Container(height: _styles.dateDividerHeight),
          _startDate(),
          Container(height: _styles.dateDividerHeight),
          _endDate(),
          _buttons(),
        ],
      ),
    );
  }

  final List<String> _days = ['M', 'T', 'W', 'Th', 'F', 'S', 'Su'];

  Widget checkboxes() {
    return Row(
      children: List.generate(_days.length, (index) {
        selectedDays[index] ??= false;

        return Expanded(
            child: Column(
          children: [
            Text(
              _days[index],
              style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_BOLD,
                    color: Theme.of(context).secondaryHeaderColor,
                  ),
            ),
            Checkbox(
              activeColor: Theme.of(context).primaryColorDark,
              value: selectedDays[index],
              onChanged: (_) =>
                  setState(() => selectedDays[index] = _ ?? false),
            ),
          ],
        ));
      }),
    );
  }

  Widget _startDate() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          locals.start,
          style: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        Row(
          children: <Widget>[
            // Expanded(
            //   flex: 2,
            //   child: DropdownButton<int>(
            //     isExpanded: true,
            //     items: weekdaysDropdownItems,
            //     value: selectedStartWeekday,
            //     disabledHint: Container(),
            //     hint: Text(locals.weekday,
            //         style: Theme.of(context)
            //             .primaryTextTheme
            //             .displaySmall
            //             ?.copyWith(
            //                 color: Theme.of(context).disabledColor,
            //                 fontSize: Theme.of(context)
            //                     .primaryTextTheme
            //                     .titleSmall
            //                     ?.fontSize)),
            //     onChanged: (selected) {
            //       if (mounted) setState(() => selectedStartWeekday = selected);
            //     },
            //   ),
            // ),
            // SizedBox(width: _styles.dateDividerWidth),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                items: hoursDropdownItems,
                value: selectedStartHour,
                disabledHint: Container(),
                hint: Text(locals.hour,
                    style: Theme.of(context)
                        .primaryTextTheme
                        .displaySmall
                        ?.copyWith(
                            color: Theme.of(context).disabledColor,
                            fontSize: Theme.of(context)
                                .primaryTextTheme
                                .titleSmall
                                ?.fontSize)),
                onChanged: (selected) {
                  if (mounted) setState(() => selectedStartHour = selected);
                },
              ),
            ),
            SizedBox(width: _styles.dateDividerWidth),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                items: minutesDropdownItems,
                value: selectedStartMinute,
                disabledHint: Container(),
                hint: Text(
                  locals.minutes,
                  style: Theme.of(context).primaryTextTheme.displaySmall?.copyWith(
                      color: Theme.of(context).disabledColor,
                      fontSize: Theme.of(context)
                          .primaryTextTheme
                          .titleSmall
                          ?.fontSize),
                ),
                onChanged: (selected) {
                  if (mounted) setState(() => selectedStartMinute = selected);
                },
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _endDate() {
    if (selectedStartHour != null &&
        selectedStartMinute != null &&
        selectedEndHour != null &&
        selectedEndMinute != null) {
      Duration _start =
          Duration(hours: selectedStartHour!, minutes: selectedStartMinute!);
      Duration _end =
          Duration(hours: selectedEndHour!, minutes: selectedEndMinute!);
      if (_start.inMilliseconds > _end.inMilliseconds) {
        rangeErrorMessage = locals.endDateCantBeLessThenStartDate;
      } else {
        rangeErrorMessage = '';
      }
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(locals.end,
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor)),
        Row(
          children: <Widget>[
            // Expanded(
            //   flex: 2,
            //   child: DropdownButton<int>(
            //     isExpanded: true,
            //     items: weekdaysDropdownItems,
            //     value: selectedEndWeekday,
            //     disabledHint: Container(),
            //     hint: Text(locals.weekday,
            //         style: Theme.of(context)
            //             .primaryTextTheme
            //             .displaySmall
            //             ?.copyWith(
            //                 color: Theme.of(context).disabledColor,
            //                 fontSize: Theme.of(context)
            //                     .primaryTextTheme
            //                     .titleSmall
            //                     ?.fontSize)),
            //     onChanged: (selected) {
            //       if (mounted) {
            //         setState(() {
            //           selectedEndWeekday = selected;
            //         });
            //       }
            //     },
            //   ),
            // ),
            // SizedBox(width: _styles.dateDividerWidth),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                items: hoursDropdownItems,
                value: selectedEndHour,
                disabledHint: Container(),
                hint: Text(locals.hour,
                    style: Theme.of(context)
                        .primaryTextTheme
                        .displaySmall
                        ?.copyWith(
                            color: Theme.of(context).disabledColor,
                            fontSize: Theme.of(context)
                                .primaryTextTheme
                                .titleSmall
                                ?.fontSize)),
                onChanged: (selected) {
                  if (mounted) setState(() => selectedEndHour = selected);
                },
              ),
            ),
            SizedBox(width: _styles.dateDividerWidth),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                items: minutesDropdownItems,
                value: selectedEndMinute,
                disabledHint: Container(),
                hint: Text(locals.minutes,
                    style: Theme.of(context)
                        .primaryTextTheme
                        .displaySmall
                        ?.copyWith(
                            color: Theme.of(context).disabledColor,
                            fontSize: Theme.of(context)
                                .primaryTextTheme
                                .titleSmall
                                ?.fontSize)),
                onChanged: (selected) {
                  if (mounted) {
                    setState(() {
                      selectedEndMinute = selected;
                    });
                  }
                },
              ),
            ),
          ],
        ),
        Text(
          rangeErrorMessage,
          style: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).primaryColorDark),
        )
      ],
    );
  }

  Widget _buttons() {
    return Container(
      margin: _styles.buttonsMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _saveButton(),
          _cancelButton(),
        ],
      ),
    );
  }

  Widget _saveButton() {
    bool buttonIsEnabled = selectedPlaylistId != null &&
        selectedStartHour != null &&
        selectedEndHour != null &&
        selectedStartMinute != null &&
        selectedEndMinute != null &&
        rangeErrorMessage.trim().isEmpty;

    return Container(
      width: MediaQuery.of(context).size.width * _styles.buttonWidthFactor,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.buttonBorderRadius,
          ),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: buttonIsEnabled ? null : Theme.of(context).disabledColor,
        ),
        child: Container(
          padding: _styles.buttonverticalPadding,
          child: Text(
            locals.save,
            style: Theme.of(context)
                .primaryTextTheme
                .labelLarge
                ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_REGULAR),
          ),
        ),
        onPressed: buttonIsEnabled
            ? () async {
                ScheduleType scheduleType = ScheduleType.Update;
                Schedule? newSchedule;
                if (widget.scheduleId == null) {
                  newSchedule = await AppModel().schedules.addSchedule();
                }

                if (widget.scheduledPlaylist?.id == null)
                  scheduleType = ScheduleType.Add;

                ScheduledPlaylist _playlist;

                if (widget.scheduledPlaylist != null) {
                  _playlist = widget.scheduledPlaylist!.copyWith(
                    playlist: Location(
                        id: selectedPlaylistId,
                        location: '$selectedPlaylistId'),
                    startSeconds: (selectedStartHour! * 60 * 60) +
                        (selectedStartMinute! * 60),
                    schedule: Location(
                        id: widget.scheduleId,
                        location: '${widget.scheduleId}'),
                    endSeconds: (selectedEndHour! * 60 * 60) +
                        (selectedEndMinute! * 60),
                  );
                } else {
                  _playlist = ScheduledPlaylist(
                    playlist: Location(
                        id: selectedPlaylistId,
                        location: '$selectedPlaylistId'),
                    schedule: Location(
                        id: widget.scheduleId,
                        location: '${widget.scheduleId}'),
                    startSeconds: (selectedStartHour! * 60 * 60) +
                        (selectedStartMinute! * 60),
                    endSeconds: (selectedEndHour! * 60 * 60) +
                        (selectedEndMinute! * 60),
                  );
                }

                // List<ScheduledPlaylist> slicesScheduledPlaylists =
                //     AppModel().schedules.cutCrossedPlaylists(
                //           selectedPlaylist: _playlist,
                //           scheduleType: scheduleType,
                //           scheduleId: widget.scheduleId,
                // );
                // if (slicesScheduledPlaylists != null) {
                int? scheduleId;
                if (widget.scheduleId != null) {
                  scheduleId = widget.scheduleId;
                } else if (newSchedule?.id != null) {
                  scheduleId = newSchedule!.id;
                }
                AppModel().schedules.updateScheduledPlaylists(
                  playlists: [_playlist],
                  scheduleId: scheduleId,
                  selectedDays: selectedDays,
                  selectedPlaylistId: _playlist.playlist?.id?.toInt(),
                );

                Navigator.of(context).pop();
              }
            // }
            : null,
      ),
    );
  }

  Widget _cancelButton() {
    return Container(
      width: MediaQuery.of(context).size.width * _styles.buttonWidthFactor,
      child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: _styles.buttonBorderRadius),
            side: BorderSide(
                color: Theme.of(context).primaryColor,
                width: _styles.outlineButtonBorderWidth),
            backgroundColor: Theme.of(context).primaryColorDark,
          ),
          child: Container(
            child: Text(
              AppLocalizations.of(context)!.cancel.toUpperCase(),
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                  color: Theme.of(context).primaryColor),
            ),
          ),
          onPressed: () => Navigator.of(context).pop()),
    );
  }

  Widget _playlists() {
    if (playlistsDropdownItems.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.channels,
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: Theme.of(context).secondaryHeaderColor,
                ),
          ),
          DropdownButton<int>(
            items: playlistsDropdownItems,
            value: selectedPlaylistId,
            isExpanded: true,
            onChanged: (_playlistId) {
              if (mounted) setState(() => selectedPlaylistId = _playlistId);
            },
          )
        ],
      );
    }
    return Container();
  }

  void initializeDropdowns() async {
    weekdaysDropdownItems = AppModel().ui.generateWeekdaysDropdown();
    hoursDropdownItems = AppModel().ui.generateHoursDropdown();
    minutesDropdownItems = AppModel().ui.generateMinutesDropdown();

    if (widget.scheduledPlaylist == null) return;

    int _startHour =
        Duration(seconds: widget.scheduledPlaylist!.startSeconds!).inHours;
    int _startMinute = Duration(
            seconds: widget.scheduledPlaylist!.startSeconds! -
                (_startHour * 60 * 60))
        .inMinutes;
    int _endHour =
        Duration(seconds: widget.scheduledPlaylist!.endSeconds!).inHours;
    int _endMinute = Duration(
            seconds:
                widget.scheduledPlaylist!.endSeconds! - (_endHour * 60 * 60))
        .inMinutes;
    selectedStartHour = _startHour;
    selectedStartMinute = _startMinute;
    selectedEndHour = _endHour;
    selectedEndMinute = _endMinute;
  }
}
