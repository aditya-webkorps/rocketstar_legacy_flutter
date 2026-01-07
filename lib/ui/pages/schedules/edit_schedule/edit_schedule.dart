import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/schedules/calendar_view/calendar_view_styles.dart';
import 'package:boldcast_v3/ui/widgets/circle_button/circle_button.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:flutter/material.dart';


import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/scheduled_playlist.dart';
import 'package:boldcast_v3/ui/pages/schedules/assign_schedule/assign_schedule.dart';
import 'package:boldcast_v3/ui/pages/schedules/calendar_view/calendar_view.dart';
import 'package:boldcast_v3/ui/pages/schedules/edit_schedule/schedule_date_page/schedule_date_page.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/pages/schedules/edit_schedule/edit_schedule_styles.dart';

class EditSchedule extends StatefulWidget {
  final Schedule? schedule;
  EditSchedule({this.schedule});

  @override
  _EditScheduleState createState() => _EditScheduleState(schedule: schedule);
}

class _EditScheduleState extends State<EditSchedule> {
  _EditScheduleState({this.schedule});

  // Selected schedule.
  Schedule? schedule;

  // Localizations object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Schedule name controller object.
  final TextEditingController scheduleNameController = TextEditingController();

  // Schedule date controller object.
  final TextEditingController scheduleDateController = TextEditingController();

  // Schedule stream subscription.
  late StreamSubscription schedulesStreamSubscription;
  late StreamSubscription scheduledPlaylistsStreamSubscription;

  DateTime? startDate;
  DateTime? endDate;
  List<DateTime> selectedDates = [];
  List<Playlist?> playlists = [];
  bool isLoading = false;
  bool newScheduleCreated = false;
  Timer? timer;
  Schedule? createdSchedule;
  late StreamSubscription permissionsStreamSubscription;
  WorkspacePermission? _permission;
  final EditScheuleStyles _styles = EditScheuleStyles();
  List<ScheduledPlaylist> _scheduledPlaylists = [];

  @override
  void initState() {
    getPlaylists();
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.schedules];
      if (mounted) setState(() {});
    });

    schedulesStreamSubscription = AppModel()
        .schedules
        .schedulesStream
        .listen((List<Schedule?>? _schedules) {
      for (Schedule? _schedule in _schedules ?? []) {
        if (_schedule!.id == schedule?.id) {
          setState(() => schedule = _schedule);
          break;
        }
      }
    });

    scheduledPlaylistsStreamSubscription = AppModel()
        .schedules
        .scheduledPlaylistsStream
        .listen((Map<int, List<ScheduledPlaylist>>? _value) {
      setState(() => _scheduledPlaylists = (_value ?? {})[schedule?.id] ?? []);
    });

    if (schedule != null) {
      scheduleNameController.text = schedule!.scheduleName ?? '';

      // If start date is exists, get date.
      if (schedule!.startDate != null)
        startDate =
            DateTime.fromMillisecondsSinceEpoch(schedule!.startDate!.toInt());

      // If end date is exists, get date.
      if (schedule!.endDate != null)
        endDate =
            DateTime.fromMillisecondsSinceEpoch(schedule!.endDate!.toInt());
    } else {
      scheduleNameController.text = ' New Schedule';
      setInitialValues();
    }

    scheduleNameController.addListener(() {
      if (timer != null) timer!.cancel();

      timer = Timer(Duration(seconds: 1), () async {
        if (mounted) {
          timer!.cancel();
          FocusScope.of(context).requestFocus(FocusNode());
          await setInitialValues(willRequest: true);
          timer!.cancel();
        }
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      appBar: topBar(),
      floatingActionButton: fab(),
      body: Stack(
        clipBehavior: Clip.antiAlias,
        children: <Widget>[
          GestureDetector(
            onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
            child: Column(
              children: <Widget>[
                _name(),
                _date(),
                Divider(color: Colors.transparent),
                Expanded(
                  child: LayoutBuilder(
                      builder: (context, size) => CalendarView(
                            report: null,
                            device: null,
                            onTap: onEventTap,
                            scheduledPlaylists: _scheduledPlaylists,
                            height: size.maxHeight -
                                CalendarViewStyles().weekdaysSectionHeight,
                          )),
                ),
              ],
            ),
          ),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  void onEventTap(ScheduledPlaylist _selected) {
    ScheduledPlaylist? _selectedScheduledPlaylist;
    for (ScheduledPlaylist item in schedule!.scheduledPlaylists!) {
      if (item.id == _selected.id) {
        _selectedScheduledPlaylist = item;
        break;
      }
    }

    if (_selectedScheduledPlaylist != null) {
      Dialogs().showMainDialog(
        content: ScheduleDatePage(
          scheduledPlaylist: _selectedScheduledPlaylist,
          scheduleId: schedule!.id,
        ),
        expandedByHeight: false,
      );
    }
  }

  Widget _name() {
    return Padding(
      padding: _styles.textFieldPadding,
      child: TextField(
        controller: scheduleNameController,
        decoration: InputDecoration(
          labelText: locals.scheduleName,
          labelStyle: Theme.of(context).primaryTextTheme.labelLarge?.copyWith(
                color: Theme.of(context).disabledColor,
                fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
              ),
        ),
      ),
    );
  }

  Widget _date() {
    String _dateText = '';
    // If schedule have start and end dates.
    if (startDate != null) _dateText += '${DateHelper.mmmd.format(startDate!)}';
    if (endDate != null) _dateText += ' - ${DateHelper.mmmd.format(endDate!)}';
    scheduleDateController.text = _dateText;

    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: _styles.textFieldPadding,
            child: TextField(
              controller: scheduleDateController,
              decoration: InputDecoration(
                labelText: locals.dateRange,
                labelStyle: Theme.of(context).primaryTextTheme.labelLarge?.copyWith(
                      color: Theme.of(context).disabledColor,
                      fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                    ),
                suffixIcon: Theme(
                  data: Theme.of(context).copyWith(
                    primaryColor: Theme.of(context).scaffoldBackgroundColor,
                    colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
                    primaryTextTheme: TextTheme(),
                  ),
                  child: Builder(
                    builder: (context) => IconButton(
                      icon: Icon(Icons.event),
                      onPressed: () async {
                        DateTime datetimeNow = DateTime.now();

                        final DateTimeRange? picked =
                            await showDateRangePicker(
                          context: context,
                          initialDateRange: (startDate != null && endDate != null)
                              ? DateTimeRange(start: startDate!, end: endDate!)
                              : null,
                          firstDate: DateTime(datetimeNow.year - 1),
                          lastDate: DateTime(datetimeNow.year + 1),
                          initialEntryMode: DatePickerEntryMode.calendar,
                        );
                        if (picked != null && mounted) {
                          setState(() {
                            startDate = picked.start;
                            endDate = picked.end;
                            setInitialValues(willRequest: true);
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
              readOnly: true,
            ),
          ),
        ),
        _playWeekly(),
      ],
    );
  }

  Widget _playWeekly() {
    return Padding(
      padding: _styles.playWeeklyButtonPaddingHorizontal,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.playWeeklyButtonBorderRadius,
          ),
          side: BorderSide(
              color: Theme.of(context).primaryColor,
              width: _styles.playWeeklyButtonBorderWidth),
          backgroundColor: Theme.of(context).primaryColorDark,
        ),
        child: Container(
          child: Text(
            AppLocalizations.of(context)!.playWeekly.toUpperCase(),
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).primaryColor),
          ),
        ),
        onPressed: () {
          setState(() {
            startDate = null;
            endDate = null;
            FocusNode().requestFocus(FocusNode());
          });
        },
      ),
    );
  }

  Future<void> setInitialValues({bool willRequest = false}) async {
    if (scheduleNameController.text.isEmpty) {
      scheduleNameController.text = schedule!.scheduleName!;
      return;
    }
    AppModel().schedules.newScheduleData.sink.add(Schedule(
          id: 1,
          endDate: endDate?.millisecondsSinceEpoch.toDouble(),
          startDate: startDate?.millisecondsSinceEpoch.toDouble(),
          scheduleName: scheduleNameController.text,
        ));
    if (willRequest) {
      if (!newScheduleCreated && widget.schedule == null) {
        Schedule? _schedule = await AppModel().schedules.addSchedule();
        if (_schedule?.id != null) {
          setState(() {
            newScheduleCreated = true;
            createdSchedule = _schedule;
            schedule = _schedule;
          });
        }
      } else if (schedule?.id != null) {
        await AppModel().schedules.updateSchedule(
              schedule: schedule!,
              end: endDate?.millisecondsSinceEpoch.toDouble(),
              start: startDate?.millisecondsSinceEpoch.toDouble(),
              scheduleName: scheduleNameController.text,
            );
      }
    }
  }

  PreferredSize topBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appbarHeight),
      child: TopBar(title: locals.schedules),
    );
  }

  Widget fab() {
    return AddButton(
      onPressed: () async {
        setInitialValues(willRequest: true);
        showModalBottomSheet(
          context: context,
          builder: (BuildContext context) => bottomSheetContent(),
        );
      },
    );
  }

  Widget bottomSheetContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: _styles.bottomSheetTitlePadding,
          child: Text(
            locals.createNew,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            CircleButton(
              onTap: _permission?.update ?? false
                  ? () {
                      Navigator.of(context).pop();
                      Dialogs().showMainDialog(
                        expandedByHeight: false,
                        content: AssignSchedule(schedule: schedule),
                      );
                    }
                  : null,
              color: Theme.of(context).primaryColor,
              imageName: AppImages.assignASchedule,
              title: locals.assignASchedule,
            ),
            CircleButton(
              onTap: _permission?.create ?? false
                  ? () {
                      Navigator.of(context).pop();
                      Dialogs().showMainDialog(
                        content: ScheduleDatePage(scheduleId: schedule?.id),
                        expandedByHeight: false,
                      );
                    }
                  : null,
              color: Theme.of(context).primaryColorDark,
              imageName: AppImages.createSchedule,
              title: locals.scheduleChannel,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> getPlaylists() async {
    if (mounted) setState(() => isLoading = true);

    List<Playlist?> _playlists =
        await AppModel().playlist.getPlaylistsByWorkspaceId();
    playlists = _playlists;

    _scheduledPlaylists = await AppModel()
        .schedules
        .getScheduledPlaylists(scheduleId: schedule?.id);

    if (mounted) setState(() => isLoading = false);
  }

  @override
  void dispose() {
    AppModel().schedules.newScheduleData.sink.add(null);
    schedulesStreamSubscription.cancel();
    permissionsStreamSubscription.cancel();
    scheduledPlaylistsStreamSubscription.cancel();
    super.dispose();
  }
}
