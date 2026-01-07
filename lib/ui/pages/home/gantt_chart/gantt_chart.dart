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
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/ui/pages/home/gantt_chart/gantt_chart_styles.dart';

class GanttChart extends StatefulWidget {
  final DateTime date;
  GanttChart({required this.date});

  @override
  _GanttChartState createState() => _GanttChartState();
}

class _GanttChartState extends State<GanttChart> {
  final ThemeData theme = Theme.of(GlobalContext.context);
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  List<Playlist> playlists = [];
  List<Widget> playlistWidgets = [];
  List<Device?> devices = [];
  List<Schedule?> schedules = [];

  // Scroll controllers.
  final ScrollController chartVerticalScrollController = ScrollController();
  final ScrollController chartHorizontalScrollController = ScrollController();
  final ScrollController weekdaysScrollController = ScrollController();
  final ScrollController devicesScrollController = ScrollController();

  bool dontMoveMainVerticalScroll = false;
  bool dontMoveMainHorizontalScroll = false;

  late StreamSubscription schedulesStreamSubscription;
  late StreamSubscription devicesStreamSubscription;
  late StreamSubscription playlistsStreamSubscription;
  late StreamSubscription timelineStreamSubscription;

  late DateTime startDate;
  late DateTime endDate;

  final GanttChartStyles _styles = GanttChartStyles();

  @override
  void initState() {
    startDate = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day - widget.date.weekday + 1,
    );
    endDate = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day + DateTime.daysPerWeek - widget.date.weekday + 1,
    );
    initSubscriptions();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if ((_styles.hourSectionWidth * 7) + _styles.chartLeadingWidth <
        MediaQuery.of(context).size.width) {
      _styles.hourSectionWidth =
          ((MediaQuery.of(context).size.width - _styles.chartLeadingWidth - 2) /
              7);
    }
    double _bodyHeight = (_styles.hourSectionHeight * devices.length);
    double _height =
        _bodyHeight + _styles.chartHeaderHeight + _styles.weekdaysRowHeight;
    if (_height >
        MediaQuery.of(context).size.height * _styles.chartHeightFactor) {
      _height = MediaQuery.of(context).size.height * _styles.chartHeightFactor;
      _bodyHeight =
          _height - _styles.chartHeaderHeight - _styles.weekdaysRowHeight;
    }

    return OrientationBuilder(
      builder: (BuildContext context, Orientation orientation) {
        _styles.hourSectionHeight = _styles.hourSectionMinHeight;
        if (AppModel().ui.deviceIsIpad) {
          _styles.hourSectionHeight = _styles.hourSectionMaxHeight;
        }
        return Container(
          constraints: BoxConstraints(maxHeight: _height),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              chartHeader(),
              if (devices.isNotEmpty)
                SizedBox(
                  height: _bodyHeight + _styles.weekdaysRowHeight,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      getWeeekdaysWidget(),
                      Expanded(
                        child: Row(
                          children: [
                            devicesWidget(),
                            Expanded(
                              child: SingleChildScrollView(
                                physics: ClampingScrollPhysics(),
                                scrollDirection: Axis.vertical,
                                controller: chartVerticalScrollController,
                                child: chartColumn(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget chartHeader() {
    List<Widget> children = [
      dateRangeWidget(),
      devicesCount(),
    ];

    if (AppModel().ui.deviceIsIpad) {
      children = [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            dateRangeWidget(),
            devicesCount(),
          ],
        )
      ];
    }

    return Container(
      height: _styles.chartHeaderHeight,
      padding: EdgeInsets.symmetric(horizontal: _styles.chartLeadingWidth),
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            locals.currentWeek,
            style: theme.primaryTextTheme.headlineLarge?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: theme.primaryColorLight,
            ),
          ),
        ]..addAll(children),
      ),
    );
  }

  Widget devicesCount() {
    return Text(
      '${devices.length} ${locals.players}',
      style: theme.primaryTextTheme.titleLarge?.copyWith(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
      ),
    );
  }

  Widget dateRangeWidget() {
    String dateRange =
        '${DateHelper.monthAndDay.format(startDate)} - ${DateHelper.monthAndDay.format(endDate)}';
    return Padding(
      padding: _styles.chartHeaderDatePaddingVertical,
      child: Text(
        dateRange,
        style: theme.primaryTextTheme.bodyLarge
            ?.copyWith(color: theme.secondaryHeaderColor),
      ),
    );
  }

  Widget chartColumn() {
    // Generate rows list.
    final List<Widget> rows = List.generate(
      devices.length,
      (int index) => chartRow(rowIndex: index, rowsCount: DateTime.daysPerWeek),
    );

    return Row(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: chartHorizontalScrollController,
            physics: ClampingScrollPhysics(),
            child: Stack(
              children: <Widget>[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: rows,
                ),
              ]..addAll(playlistWidgets),
            ),
          ),
        ),
      ],
    );
  }

  Widget getWeeekdaysWidget() {
    final List<Widget> weekdaysRowItems = List.generate(
      DateHelper.weekdays.length,
      (int index) {
        return Container(
          width: _styles.hourSectionWidth,
          height: _styles.weekdaysRowHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                width: _styles.chartItemsBorderWidth,
                color: theme.colorScheme.secondary,
              ),
            ),
          ),
          child: Text(
            '${DateHelper.weekdays[index].substring(0, 3)}',
            style: theme.primaryTextTheme.titleSmall!
                ?.copyWith(color: theme.secondaryHeaderColor),
          ),
        );
      },
    );

    return Container(
      height: _styles.weekdaysRowHeight,
      child: Row(
        children: [
          Container(
            width: _styles.chartLeadingWidth,
            height: _styles.weekdaysRowHeight,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: weekdaysScrollController,
              physics: NeverScrollableScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Container(
                height: _styles.weekdaysRowHeight,
                child: Row(children: weekdaysRowItems),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget devicesWidget() {
    return SingleChildScrollView(
        controller: devicesScrollController,
        scrollDirection: Axis.vertical,
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            devices.length,
            (index) {
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    AppModel().ui.changePage(newPage: AppRoutes.players);
                    await Navigator.of(context)
                        .push(AppRoutes.editDevice(device: devices[index]));
                    AppModel().ui.changePage(
                        remove: true, currentPage: AppRoutes.players);
                  },
                  child: Container(
                    width: _styles.chartLeadingWidth,
                    height: _styles.hourSectionHeight,
                    alignment: Alignment.center,
                    child: RotationTransition(
                      turns: const AlwaysStoppedAnimation(90 / 360),
                      child: Text(
                        '${devices[index]!.deviceName}',
                        overflow: TextOverflow.fade,
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: theme.primaryTextTheme.titleSmall!
                            ?.copyWith(color: theme.secondaryHeaderColor),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ));
  }

  Widget chartRow({
    required int rowIndex,
    required int rowsCount,
  }) {
    final List<Widget> rows = List.generate(
      DateHelper.weekdays.length,
      (int itemIndex) => Container(
        width: _styles.hourSectionWidth,
        height: _styles.hourSectionHeight,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              width: _styles.chartItemsBorderWidth,
              color: theme.colorScheme.secondary,
            ),
          ),
        ),
      ),
    );

    return Container(
      height: _styles.hourSectionHeight,
      child: Row(children: rows),
    );
  }

  Map<int?, Schedule?> schedulesByIds = {};
  Map<int?, Playlist?> playlistsByIds = {};
  Map<int?, Device?> devicesByIds = {};

  List<Widget> getDeviceEvents({
    required Device device,
    required TimelineReport report,
    required double hourSectionHeight,
    required double hourSectionWidth,
  }) {
    List<Widget> children = [];
    final int _deviceIndex = devices.indexOf(device);
    if (_deviceIndex < 0) return children;

    for (List<TimelineEvent?> events
        in report.timeline?.values.toList() ?? []) {
      int? _index = report.timeline?.values.toList().indexOf(events);
      int _weekDay = 0;
      if (_index != null && _index >= 0)
        _weekDay = report.timeline?.keys.toList()[_index] ?? 0;
      double left = _weekDay * hourSectionWidth;
      for (TimelineEvent? event in events) {
        if (event == null) continue;
        double top = ((event.start.millisecondsSinceEpoch /
                    DateHelper.dayWithMilliseconds) *
                hourSectionHeight) +
            (hourSectionHeight * _deviceIndex);

        double height = (event.end.millisecondsSinceEpoch -
                event.start.millisecondsSinceEpoch) /
            DateHelper.dayWithMilliseconds *
            hourSectionHeight;

        children.add(ScheduledEventView(
          left: left,
          top: top,
          height: height,
          width: _styles.hourSectionWidth,
          event: event,
        ));
      }
    }

    return children;
  }

  List<Widget> getPlaylistWidgets() {
    num hourSectionHeight = _styles.hourSectionHeight;
    num hourSectionWidth = _styles.hourSectionWidth;
    List<Widget> children = [];
    List<TimelineReport> _allReports =
        AppModel().reports.timelineStream.value ?? [];

    // Get each device and depend on it get selected device's Timeline details.
    for (Device? _device in devices) {
      List<TimelineReport?> _reports = _allReports
          .where((element) =>
              element.id == _device?.id && element.name == _device?.deviceName)
          .toList();
      TimelineReport? _report;
      if (_reports.isNotEmpty) _report = _reports.first;
      if (_report?.id != null)
        children.addAll(getDeviceEvents(
          device: _device!,
          report: _report!,
          hourSectionHeight: hourSectionHeight.toDouble(),
          hourSectionWidth: hourSectionWidth.toDouble(),
        ));
    }

    return children;
  }

  // List<Positioned> _getPlaylistWidgets({
  //   required num hourSectionHeight,
  //   required num hourSectionWidth,
  // }) {
  //   List<Positioned> children = [];

  //   if (schedulesByIds.isEmpty ||
  //       playlistsByIds.isEmpty ||
  //       devicesByIds.isEmpty) return children;

  //   // Get all schedules.
  //   List<Map<String, dynamic>> overlappedEvents = devices.map((_device) {
  //     return AppModel().ui.prepareTimelineItems(
  //           currentDevice: _device!,
  //           startDate: startDate.millisecondsSinceEpoch,
  //           endDate: endDate.millisecondsSinceEpoch,
  //           playlistsByIds: playlistsByIds,
  //           scheduleByIds: schedulesByIds,
  //         );
  //   }).toList();

  //   for (Map<String, dynamic> overlappedEvent in overlappedEvents) {
  //     int _deviceIndex = overlappedEvents.indexOf(overlappedEvent);
  //     double top = _deviceIndex * (hourSectionHeight as double);
  //     if (overlappedEvent['device'].runtimeType == Device) {
  //       for (ScheduleEvent item
  //           in (overlappedEvent['events'] as List<ScheduleEvent>)) {
  //         DateTime _startDate =
  //             DateTime.fromMillisecondsSinceEpoch(item.startDate!);
  //         DateTime _endDate =
  //             DateTime.fromMillisecondsSinceEpoch(item.endDate!);

  //         int _startMillieconds = (_startDate.millisecondsSinceEpoch -
  //             startDate.millisecondsSinceEpoch);
  //         int _endMilliseconds = _endDate.millisecondsSinceEpoch -
  //             startDate.millisecondsSinceEpoch;

  //         double left = (_startMillieconds / DateHelper.dayWithMilliseconds) *
  //             hourSectionWidth;
  //         double width = (_endMilliseconds - _startMillieconds) /
  //             DateHelper.dayWithMilliseconds *
  //             hourSectionWidth;

  //         children.add(
  //           Positioned(
  //             top: top,
  //             left: left + 3,
  //             child: Container(
  //               width: (width - 3).isNegative ? 0 : width - 3,
  //               height: hourSectionHeight - 3,
  //               padding: _styles.sceheduledPlaylistPaddingLeft,
  //               decoration: BoxDecoration(
  //                 color: item.color,
  //                 borderRadius: _styles.sceheduledPlaylistBorderRadius,
  //               ),
  //               child: item.overlapped!
  //                   ? Align(
  //                       alignment: Alignment.center,
  //                       child: Icon(
  //                         Icons.report_problem,
  //                         color: Theme.of(AppKeys
  //                                 .navigatorKey.currentState!.overlay!.context)
  //                             .scaffoldBackgroundColor,
  //                       ),
  //                     )
  //                   : Text(
  //                       item.playlistName!,
  //                       style: theme.primaryTextTheme.display3!?.copyWith(
  //                         fontWeight: AppThemes.FONTWEIGHT_BOLD,
  //                         color: theme.scaffoldBackgroundColor,
  //                         fontSize:
  //                             theme.primaryTextTheme.display3!?.fontSize! - 2 > 0
  //                                 ? theme.primaryTextTheme.display3!?.fontSize! -
  //                                     2
  //                                 : theme.primaryTextTheme.display3!?.fontSize,
  //                       ),
  //                     ),
  //             ),
  //           ),
  //         );
  //       }
  //     }
  //   }
  //   return children;
  // }

  void initSubscriptions() {
    schedulesStreamSubscription =
        AppModel().schedules.schedulesStream.listen((_schedules) {
      if (mounted) {
        schedules = _schedules ?? [];
        schedulesByIds = {};
        for (Schedule? item in _schedules ?? [])
          schedulesByIds[item!.id] = item;
        playlistWidgets = getPlaylistWidgets();
        if (mounted) setState(() {});
      }
    });
    playlistsStreamSubscription =
        AppModel().playlist.playlistsStream.listen((_playlists) {
      if (mounted) {
        playlistsByIds = {};
        for (Playlist? item in _playlists ?? []) {
          playlistsByIds[item!.id] = item;
        }
        playlistWidgets = getPlaylistWidgets();
        if (mounted) setState(() {});
      }
    });
    devicesStreamSubscription =
        AppModel().devices.devicesStream.listen((_devices) {
      if (mounted) {
        devices = _devices ?? [];
        devicesByIds = {};
        for (Device? item in _devices ?? []) {
          devicesByIds[item!.id] = item;
        }
        playlistWidgets = getPlaylistWidgets();
        if (mounted) setState(() {});
      }
    });
    timelineStreamSubscription = AppModel().reports.timelineStream.listen((_) {
      playlistWidgets = getPlaylistWidgets();
      if (mounted) setState(() {});
    });
    chartVerticalScrollController.addListener(() {
      if (mounted)
        devicesScrollController.jumpTo(chartVerticalScrollController.offset);
    });
    chartHorizontalScrollController.addListener(() {
      if (mounted)
        weekdaysScrollController.jumpTo(chartHorizontalScrollController.offset);
    });
  }

  @override
  void dispose() {
    chartHorizontalScrollController.dispose();
    chartVerticalScrollController.dispose();
    weekdaysScrollController.dispose();
    devicesScrollController.dispose();
    devicesStreamSubscription.cancel();
    playlistsStreamSubscription.cancel();
    schedulesStreamSubscription.cancel();
    timelineStreamSubscription.cancel();
    super.dispose();
  }
}
