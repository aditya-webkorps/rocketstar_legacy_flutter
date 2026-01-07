import 'dart:async';

import 'package:boldcast_v3/model/timeline_report.dart';
import 'package:boldcast_v3/ui/pages/home/gantt_chart/event_view.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/schedule_event.dart';
import 'package:boldcast_v3/model/scheduled_playlist.dart';
import 'package:boldcast_v3/ui/pages/schedules/calendar_view/calendar_view_styles.dart';
import 'package:boldcast_v3/base/base.dart';

class CalendarView extends StatefulWidget {
  final TimelineReport? report;
  final List<ScheduledPlaylist>? scheduledPlaylists;
  final Device? device;
  final Function(ScheduledPlaylist) onTap;
  final num? height;

  CalendarView({
    required this.report,
    required this.onTap,
    required this.device,
    this.height,
    this.scheduledPlaylists,
  });

  @override
  _CalendarViewState createState() => _CalendarViewState(report: report);
}

class _CalendarViewState extends State<CalendarView> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final ThemeData theme = Theme.of(GlobalContext.context);
  BoxConstraints? size;
  double? hourSectionHeight;
  TimelineReport? report;
  List<Widget> playlistWidgets = [];
  StreamSubscription? scheduleStreamSubscription;
  StreamSubscription? playlistsStreamSubscription;
  StreamSubscription? devicesStreamSubscription;
  Map<int?, Schedule?> schedulesByIds = {};
  Map<int?, Playlist?> playlistsByIds = {};
  late DateTime startDate;
  late DateTime endDate;
  Device? device;
  List<ScheduledPlaylist>? scheduledPlaylists = [];
  final CalendarViewStyles _styles = CalendarViewStyles();
  final ScrollController weekdayScrollController = ScrollController();
  final ScrollController calendarScrollController = ScrollController();

  _CalendarViewState({required this.report, this.device});

  @override
  void initState() {
    setInitalValuesAndAddInitializeListeners();
    super.initState();
  }

  @override
  void didUpdateWidget(CalendarView oldWidget) {
    report = widget.report;
    scheduledPlaylists = widget.scheduledPlaylists;
    device = widget.device;
    playlistWidgets = getPlaylistWidgets(
      hourSectionHeight: hourSectionHeight,
      hourSectionWidth: _styles.hourSectionWidth,
    );
    setState(() {});
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    if ((_styles.hourSectionWidth * 12) + _styles.chartLeadingWidth <
        MediaQuery.of(context).size.width) {
      _styles.hourSectionWidth =
          ((MediaQuery.of(context).size.width - _styles.chartLeadingWidth - 2) /
              12);
    }
    return chartBody();
  }

  Widget chartBody() {
    if (widget.height != null) {
      return Container(
        height: widget.height as double?,
        child: chartColumn(),
      );
    }
    return Expanded(
      child: Container(
        margin: _styles.chartBodyMarginVertical,
        child: chartColumn(),
      ),
    );
  }

  Widget chartColumn() {
    // Generate rows list.
    final List<Widget> rows = List.generate(
      DateTime.daysPerWeek,
      (int index) => chartRow(rowIndex: index, rowsCount: DateTime.daysPerWeek),
    );

    // Generate each row days list.
    final List<Widget> weekdaysRowItems = List.generate(
        DateHelper.hours.length,
        (int index) => Expanded(
              child: Container(
                width: _styles.chartLeadingWidth,
                padding: _styles.hoursHorizontalPadding,
                alignment: Alignment.topCenter,
                child: Text(
                  '${DateHelper.hours[index]}',
                  style: theme.primaryTextTheme.titleSmall!?.copyWith(
                      color: theme.secondaryHeaderColor,
                      fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD),
                ),
              ),
            ));

    return Column(
      children: [
        Row(children: [
          Container(width: _styles.chartLeadingWidth),
          Expanded(child: weekdays())
        ]),
        Expanded(
          child: Row(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: weekdaysRowItems,
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  controller: calendarScrollController,
                  physics: ClampingScrollPhysics(),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Column(children: rows),
                    ]..addAll(playlistWidgets),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget weekdays() {
    _styles.chartHoursSectionHeight = _styles.chartHoursSectionHeight;
    if (AppModel().ui.deviceIsIpad)
      _styles.chartHoursSectionHeight = _styles.chartHoursSectionMaxHeight;
    return SizedBox(
      height: _styles.weekdaysSectionHeight,
      child: ListView(
        controller: weekdayScrollController,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        children: List.generate(
          DateTime.daysPerWeek,
          (index) => Container(
            width: _styles.hourSectionWidth,
            child: Container(
              width: _styles.chartLeadingWidth,
              alignment: Alignment.center,
              child: Text(
                '${DateHelper.weekdays[index].substring(0, 3)}',
                textAlign: TextAlign.center,
                style: theme.primaryTextTheme.titleSmall!?.copyWith(
                    color: theme.primaryColorDark,
                    fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget chartRow({
    required int rowIndex,
    required int rowsCount,
  }) {
    List<Widget> rows = List.generate(
        DateHelper.weekdays.length,
        (int itemIndex) => Container(
              width: _styles.hourSectionWidth,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    width: _styles.chartItemsBorderWidth,
                    color: theme.disabledColor,
                  ),
                ),
              ),
            ));

    return Expanded(child: Row(children: rows));
  }

  ///
  /// [getEventAndWeekMatchingDays] function should be get week's
  /// start and end dates and ScheduledEvent as argumen.
  ///
  /// Function will return that days which matching in week's
  /// date range and event date range.
  ///
  /// When days doesn't exists function will return empty list.
  ///
  List<int> getEventAndWeekMatchingDays({
    required DateTime weekStartDate,
    required DateTime weekEndDate,
    required ScheduleEvent event,
  }) {
    // Event days group in years, months, days.
    Map<int, Map<int, Map<int, bool>>> _eventsList = {};

    // Days list.
    List<int> _days = [];

    // Get events start and end dates.
    DateTime _eventStartDate =
        DateTime.fromMillisecondsSinceEpoch(event.startDate!);
    DateTime _eventEndDate =
        DateTime.fromMillisecondsSinceEpoch(event.endDate!);

    int differenceInDays = 0;

    // Get difference between event's date range.
    differenceInDays =
        (_eventEndDate.difference(_eventStartDate).inHours / 24).ceil();

    // Iterate event dates range and.
    for (int dateIndex = 0; dateIndex <= differenceInDays; dateIndex++) {
      DateTime _date = DateTime(_eventStartDate.year, _eventStartDate.month,
          _eventStartDate.day + dateIndex);
      try {
        _eventsList[_date.year] ??= {};
        _eventsList[_date.year]![_date.month] ??= {};
        _eventsList[_date.year]![_date.month]![_date.day] ??= true;
        _eventsList[_date.year]![_date.month]![_date.day] = true;
      } catch (e) {}
    }

    // Get weekdays dates range.
    final daysToGenerate = weekEndDate.difference(weekStartDate).inDays;
    List<DateTime> weekDays = List.generate(
      daysToGenerate,
      (i) => DateTime(
          weekStartDate.year, weekStartDate.month, weekStartDate.day + (i)),
    );

    // Get each weekday.
    for (DateTime _day in weekDays) {
      // Initial values.
      bool yearIsExist = false;
      bool monthIsExist = false;
      bool dayIsExist = false;
      try {
        // Check event which group contains.
        yearIsExist = _eventsList.keys.contains(_day.year);
        monthIsExist = _eventsList[_day.year]!.keys.contains(_day.month);
        dayIsExist =
            _eventsList[_day.year]![_day.month]!.keys.contains(_day.day);
      } catch (e) {}

      // If event's date range and week's date range have a matches
      // day add to matches days list.
      if (yearIsExist &&
          monthIsExist &&
          dayIsExist &&
          _eventsList[_day.year]![_day.month]![_day.day]!) {
        _days.add(_day.day);
      }
    }
    return _days;
  }

  List<Widget> getPlaylistWidgets({
    required num? hourSectionHeight,
    required num hourSectionWidth,
  }) {
    hourSectionHeight ??= 0;
    List<Widget> children = [];
    if (report != null) {
      report?.timeline?.forEach((key, value) {
        double left = key * _styles.hourSectionWidth;
        for (TimelineEvent? event in value) {
          if (event != null) {
            double height = (event.end.millisecondsSinceEpoch -
                    event.start.millisecondsSinceEpoch) /
                DateHelper.dayWithMilliseconds *
                widget.height!.toDouble();

            double top = (event.start.millisecondsSinceEpoch /
                DateHelper.dayWithMilliseconds *
                widget.height!.toDouble());
            if (height.isInfinite || height.isNaN || height.isNaN) height = 0;
            if (top.isInfinite || top.isNaN || top.isNaN) top = 0;

            children.add(
              ScheduledEventView(
                  event: event,
                  top: top,
                  left: left,
                  width: hourSectionWidth.toDouble(),
                  height: height),
            );
          }
        }
      });
    } else if (scheduledPlaylists?.isNotEmpty ?? false) {
      for (ScheduledPlaylist? playlist in scheduledPlaylists ?? []) {
        if (playlist != null) {
          List<bool> _selectedDays = [
            playlist.onMonday!,
            playlist.onTuesday!,
            playlist.onWednesday!,
            playlist.onThursday!,
            playlist.onFriday!,
            playlist.onSaturday!,
            playlist.onSunday!,
          ];

          double _differenceWithMilliseconds =
              (playlist.endSeconds! - playlist.startSeconds!) * 1000;

          double height = _differenceWithMilliseconds /
              DateHelper.dayWithMilliseconds *
              widget.height!.toDouble();

          double top = playlist.startSeconds! *
              1000 /
              DateHelper.dayWithMilliseconds *
              widget.height!.toDouble();

          if (height.isInfinite || height.isNaN || height.isNaN) height = 0;
          if (top.isInfinite || top.isNaN || top.isNaN) top = 0;
          List<Playlist?>? _playlists = AppModel()
              .playlist
              .playlistsStream
              .value
              ?.where((element) => element?.id == playlist.playlist?.id)
              .toList();

          TimelineEvent event = TimelineEvent.fromMap({
            'start': playlist.startSeconds,
            'end': playlist.endSeconds,
            'id': playlist.id,
            'conflict': false,
            'name': _playlists?.isNotEmpty ?? false
                ? _playlists?.first?.playlistName
                : '',
            'color': playlist.colorCode,
          });

          for (int index = 0; index < _selectedDays.length; index++) {
            bool value = _selectedDays[index];
            if (value) {
              double left = index * _styles.hourSectionWidth;
              children.add(
                ScheduledEventView(
                    event: event,
                    top: top,
                    left: left,
                    width: hourSectionWidth.toDouble(),
                    height: height),
              );
            }
          }
        }
      }
    }

    return children;
  }

  // List<Positioned> _getPlaylistWidgets({
  //   required num? hourSectionHeight,
  //   required num hourSectionWidth,
  // }) {
  //   List<Positioned> children = [];

  //   // if (schedulesByIds.isEmpty || playlistsByIds.isEmpty && device != null)
  //   if (device != null && report != null) return children;

  //   Map<int, List<ScheduleEvent>> eventsSortedByDays = {};
  //   Map<int, DateTime> eventsSortedByDaysInDate = {};

  //   // Get Scheduled events.
  //   // Map<String, dynamic> items = AppModel().ui.prepareTimelineItems(
  //   //       currentDevice: device!,
  //   //       startDate: startDate.millisecondsSinceEpoch,
  //   //       endDate: endDate.millisecondsSinceEpoch,
  //   //       playlistsByIds: playlistsByIds,
  //   //       scheduleByIds: schedulesByIds,
  //   //     );

  //   // Week days.
  //   List<int> days = [];

  //   // Get difference between start and end date in week.
  //   int differenceInWeekDays = endDate.difference(startDate).inDays;

  //   // Iterate in week days and add days in Objects
  //   for (int dateIndex = 0; dateIndex <= differenceInWeekDays; dateIndex++) {
  //     DateTime _date =
  //         DateTime(startDate.year, startDate.month, startDate.day + dateIndex);
  //     days.add(_date.day);
  //     eventsSortedByDaysInDate[_date.day] = _date;
  //     eventsSortedByDays[_date.day] ??= [];
  //   }

  //   // Sortdays.
  //   days = days..sort();

  //   // Get each event.
  //   for (ScheduleEvent item in (items['events'] as List<ScheduleEvent>)) {
  //     // Get events days list.
  //     for (int i in getEventAndWeekMatchingDays(
  //       weekStartDate: DateTime.fromMillisecondsSinceEpoch(
  //           startDate.millisecondsSinceEpoch),
  //       weekEndDate:
  //           DateTime.fromMillisecondsSinceEpoch(endDate.millisecondsSinceEpoch),
  //       event: item,
  //     )) {
  //       // Get each day and add event add in matching day.
  //       eventsSortedByDays[i] ??= [];
  //       eventsSortedByDays[i]!.add(item);
  //     }
  //   }

  //   List<int> _eventDays = eventsSortedByDays.keys.toList();
  //   List<int> _firstMonthDays = [];
  //   List<int> _lastMonthDays = eventsSortedByDays.keys.toList();

  //   // Iteration will separate week days when week contains in two months.
  //   for (int _dayIndex = 0; _dayIndex < _eventDays.length; _dayIndex++) {
  //     int _eachDay = _eventDays[_dayIndex];
  //     int? _nextDay;
  //     if (_dayIndex + 1 < _eventDays.length) {
  //       _nextDay = _eventDays[_dayIndex + 1];
  //     }
  //     if (_nextDay != null && _nextDay - _eachDay > 13) {
  //       _firstMonthDays = _eventDays.sublist(0, _dayIndex + 1);
  //       _lastMonthDays = _eventDays.sublist(_dayIndex + 1, _eventDays.length);
  //       break;
  //     }
  //   }

  //   List<int> _sortedKeys = _lastMonthDays..addAll(_firstMonthDays);

  //   // Get each day.
  //   for (int day in _sortedKeys) {
  //     int dayIndex = _sortedKeys.indexOf(day);
  //     double top = dayIndex * (hourSectionHeight as double);

  //     // Get events for selected day.
  //     for (ScheduleEvent event in eventsSortedByDays[day]!) {
  //       // Get each event start and end dates.
  //       DateTime _fullStartDate =
  //           DateTime.fromMillisecondsSinceEpoch(event.startDate!);
  //       DateTime _startDate =
  //           DateTime.fromMillisecondsSinceEpoch(event.startDate!);
  //       DateTime _endDate = DateTime.fromMillisecondsSinceEpoch(event.endDate!);

  //       // Change start date when event contains in previous day.
  //       if (_startDate.millisecondsSinceEpoch <
  //           eventsSortedByDaysInDate[day]!.millisecondsSinceEpoch) {
  //         _startDate = DateTime(eventsSortedByDaysInDate[day]!.year,
  //             eventsSortedByDaysInDate[day]!.month, day);
  //       }

  //       // Change end date when event contains in next day.
  //       if (_endDate.millisecondsSinceEpoch >
  //           eventsSortedByDaysInDate[day]!.millisecondsSinceEpoch +
  //               DateHelper.dayWithMilliseconds) {
  //         _endDate = DateTime(_endDate.year, _endDate.month, day, 23, 59);
  //       }

  //       // Get milliseconds.
  //       int _startMillieconds = _startDate.millisecondsSinceEpoch -
  //           startDate.millisecondsSinceEpoch;
  //       int _endMilliseconds =
  //           _endDate.millisecondsSinceEpoch - startDate.millisecondsSinceEpoch;

  //       // Get positions.
  //       double diff = (_startMillieconds / DateHelper.dayWithMilliseconds) -
  //           (_startMillieconds / DateHelper.dayWithMilliseconds).floor();
  //       double left = diff * (12 * hourSectionWidth);
  //       double width = (_endMilliseconds - _startMillieconds) /
  //           DateHelper.dayWithMilliseconds *
  //           (12 * hourSectionWidth);
  //       width -= _styles.scheduledPlaylistSpace;
  //       if (left.isNegative) left = 0.0;
  //       if (width.isNegative) width = 0.0;

  //       // Add widget to widgets list.
  //       children.add(
  //         _scheduleEventWidget(
  //           event: event,
  //           width: width,
  //           left: left,
  //           top: top,
  //           showPlaylistName: _fullStartDate.day == day,
  //         ) as Positioned,
  //       );
  //     }
  //   }

  //   return children;
  // }

  Widget _scheduleEventWidget({
    required double top,
    required double left,
    required double width,
    bool showPlaylistName = false,
    required ScheduleEvent event,
  }) {
    return Positioned(
      top: top + _styles.chartHoursSectionHeight,
      left: left + _styles.scheduledPlaylistSpace,
      child: Container(
        width: width,
        height: hourSectionHeight! - _styles.scheduledPlaylistSpace,
        padding: _styles.scheduledPlaylistNamePadding,
        decoration: BoxDecoration(
          color: event.color,
          borderRadius: _styles.scheduledPlaylistBorderRadius,
        ),
        child: event.overlapped!
            ? Align(
                alignment: Alignment.center,
                child: Icon(Icons.report_problem,
                    color: Theme.of(
                            AppKeys.navigatorKey.currentState!.overlay!.context)
                        .scaffoldBackgroundColor),
              )
            : Text(
                showPlaylistName ? event.playlistName! : '',
                style: theme.primaryTextTheme.displaySmall!?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_BOLD,
                    color: theme.scaffoldBackgroundColor),
              ),
      ),
    );
  }

  void setInitalValuesAndAddInitializeListeners() {
    report = widget.report;
    scheduledPlaylists = widget.scheduledPlaylists;
    playlistWidgets = [];
    device = widget.device;
    playlistsStreamSubscription =
        AppModel().playlist.playlistsStream.listen((_playlists) {
      if (mounted) {
        playlistsByIds = {};
        for (Playlist? item in _playlists ?? [])
          playlistsByIds[item!.id] = item;
        setState(() {});
      }
    });

    calendarScrollController.addListener(
        () => weekdayScrollController.jumpTo(calendarScrollController.offset));
    devicesStreamSubscription =
        AppModel().devices.devicesStream.listen((_devices) {
      if (mounted) {
        for (Device? _device in _devices ?? []) {
          if (device?.id != null && device?.id == _device?.id) {
            setState(() => device = _device);
            break;
          }
        }
        setState(() {});
      }
    });

    scheduleStreamSubscription =
        AppModel().schedules.schedulesStream.listen((_schedules) {
      if (mounted) {
        schedulesByIds = {};
        List<int?> scheduleIdentifiers = [];
        if (report?.timeline?.isEmpty ?? true)
          // scheduledPlaylists = widget.scheduledPlaylists;

          // scheduledPlaylists ??= [];
          // for (ScheduledPlaylist _scheduledPlaylist in scheduledPlaylists ?? []) {
          //   if (_scheduledPlaylist.schedule?.id != null &&
          //       !scheduleIdentifiers.contains(_scheduledPlaylist.schedule?.id)) {
          //     scheduleIdentifiers.add(_scheduledPlaylist.schedule!.id as int?);
          //   }
          // }
          // scheduledPlaylists = [];
          // for (Schedule? schedule in _schedules ?? []) {
          //   schedulesByIds[schedule!.id] = schedule;
          //   if (scheduleIdentifiers.contains(schedule.id)) {
          //     scheduledPlaylists?.addAll(schedule.scheduledPlaylists ?? []);
          //   }
          // }
          // if (widget.mayOverlap) {
          playlistWidgets = getPlaylistWidgets(
            hourSectionHeight: hourSectionHeight,
            hourSectionWidth: _styles.hourSectionWidth,
          );
        // } else {
        //   playlistWidgets = AppModel().ui.getDeviceEventsView(
        //         report: report,
        //         hourSectionHeight: hourSectionHeight,
        //         hourSectionWidth: _styles.hourSectionWidth,
        //         onTap: widget.onTap,
        //       );
        // // }
        setState(() {});
      }
    });
    final DateTime now = DateTime.now();
    startDate = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1,
    );
    endDate = DateTime(
      now.year,
      now.month,
      now.day + DateTime.daysPerWeek - now.weekday + 1,
    );
  }

  @override
  void dispose() {
    scheduleStreamSubscription?.cancel();
    playlistsStreamSubscription?.cancel();
    devicesStreamSubscription?.cancel();
    calendarScrollController.dispose();
    weekdayScrollController.dispose();
    super.dispose();
  }
}
