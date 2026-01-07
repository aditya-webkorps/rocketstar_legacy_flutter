import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/notification/notification_schedule.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/schedule/schedule_stream_styles.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:flutter/material.dart';

class ScheduleStream extends StatefulWidget {
  final Function saveAndSchedule;

  ScheduleStream({
    required this.saveAndSchedule,
  });

  @override
  _ScheduleStreamState createState() => _ScheduleStreamState();
}

class _ScheduleStreamState extends State<ScheduleStream> {
  // Repeating mode value.
  late bool repeatingStream = false;

  // Selected day and times.
  Map<int?, TimeOfDay?> _selectedDaysAndTimes = {};

  // Loading mode.
  bool isLoading = false;

  // Object for oublist date.
  DateTime? publishDate;

  // Object for oublist time.
  TimeOfDay? publishTime;

  final ScheduleStreamStyles _styles = ScheduleStreamStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          header(),
          schedulingType(),
          schedules(),
          scheduleButton(),
        ],
      ),
      if (isLoading) Dialogs().showLoading(),
    ]);
  }

  Widget schedules() {
    Widget child;
    if (repeatingStream)
      child = scheduleRepeatingStream();
    else
      child = scheduleNonRepeatingStream();

    return Expanded(
      child: AnimatedSwitcher(
        duration: _styles.animationSwitcherDuration,
        switchInCurve: Curves.easeIn,
        switchOutCurve: Curves.easeInBack,
        child: child,
      ),
    );
  }

  Widget scheduleRepeatingStream() {
    return ListView.builder(
      itemCount: DateTime.daysPerWeek,
      itemBuilder: (BuildContext context, int index) => daySwitcher(index),
    );
  }

  Widget scheduleNonRepeatingStream() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: <Widget>[
          datePickerNonRepeatingMode(),
          Divider(),
          timePickerNonRepeatingMode(),
        ],
      ),
    );
  }

  Widget datePickerNonRepeatingMode() {
    DateTime now = DateTime.now();

    String _date = '';

    if (publishDate != null) {
      _date = DateHelper.ddmmyyyy.format(publishDate!);
    }
    return TextFormField(
      autovalidateMode: AutovalidateMode.always,
      onTap: () {
        showDatePicker(
            context: context,
            initialDate: publishDate ?? now,
            firstDate: DateTime(now.year - 1, now.month, now.day),
            lastDate: DateTime(now.year + 1, now.month, now.day),
            builder: (context, widget) {
              return Theme(
                data: ThemeData(
                  primaryColor: Theme.of(context).scaffoldBackgroundColor,
                  colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
                ),
                child: widget!,
              );
            }).then((value) {
          if (value == null) return;
          if (mounted) {
            setState(() {
              publishDate = value;
            });
          }
        });
      },
      controller: TextEditingController(text: _date),
      readOnly: true,
      decoration: InputDecoration(
        suffixIcon: Icon(Icons.calendar_today),
        hintText: AppLocalizations().selectADate,
        hintStyle: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
              color: Theme.of(context).secondaryHeaderColor,
            ),
      ),
    );
  }

  Widget timePickerNonRepeatingMode() {
    String _time = '';

    if (publishTime != null) _time = publishTime!.format(context);

    return TextFormField(
      autovalidateMode: AutovalidateMode.always,
      onTap: () {
        showTimePicker(
            context: context,
            initialTime: publishTime ?? TimeOfDay(hour: 12, minute: 0),
            builder: (context, widget) {
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: true),
                child: Theme(
                  data: ThemeData(
                    primaryColor: Theme.of(context).scaffoldBackgroundColor,
                    colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
                  ),
                  child: widget!,
                ),
              );
            }).then((value) {
          if (value == null) return;
          if (mounted) {
            setState(() {
              publishTime = value;
            });
          }
        });
      },
      controller: TextEditingController(text: _time),
      readOnly: true,
      decoration: InputDecoration(
        suffixIcon: Icon(Icons.schedule),
        hintText: AppLocalizations().selectATime,
        hintStyle: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
              color: Theme.of(context).secondaryHeaderColor,
            ),
      ),
    );
  }

  Widget scheduleButton() {
    bool formIsValid = false;
    if (repeatingStream) {
      formIsValid = !_selectedDaysAndTimes.values.contains(null);
    } else if (!repeatingStream) {
      formIsValid = publishDate != null && publishTime != null;
    }

    return custom.FilledButton(
      title: AppLocalizations().schedule,
      onTap: formIsValid
          ? () async {
              if (repeatingStream) {
                AppModel()
                    .notifications
                    .selectedNotification!
                    .publishTimestamp = null;
                AppModel().notifications.selectedNotification!.schedules =
                    List.generate(_selectedDaysAndTimes.length, (int index) {
                  int? day = _selectedDaysAndTimes.keys.toList()[index];
                  int _hourInMinutes =
                      _selectedDaysAndTimes.values.toList()[index]!.hour * 60;
                  int _minutes =
                      _selectedDaysAndTimes.values.toList()[index]!.minute;

                  return NotificationSchedule(
                    publishDay: day,
                    publishTimestamp: (_hourInMinutes + _minutes) * 60,
                  );
                });

                if (mounted) setState(() => isLoading = true);
                await widget.saveAndSchedule();
                if (mounted) setState(() => isLoading = false);
              } else {
                if (mounted) setState(() => isLoading = true);
                AppModel().notifications.selectedNotification!.schedules = [];

                int _dateMilliseconds = DateTime(
                        publishDate!.year, publishDate!.month, publishDate!.day)
                    .millisecondsSinceEpoch;
                int _timeMilliseconds = Duration(
                        minutes: publishTime!.minute, hours: publishTime!.hour)
                    .inMilliseconds;

                AppModel()
                        .notifications
                        .selectedNotification!
                        .publishTimestamp =
                    DateTime.fromMillisecondsSinceEpoch(
                        _dateMilliseconds + _timeMilliseconds);

                await widget.saveAndSchedule();
                if (mounted) setState(() => isLoading = false);
              }
            }
          : null,
    );
  }

  Widget schedulingType() {
    return GestureDetector(
      onTap: () {
        if (mounted) setState(() => repeatingStream = !repeatingStream);
      },
      child: Container(
        margin: _styles.switcherMargin,
        child: Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations().repeatingStream,
                style: Theme.of(context)
                    .primaryTextTheme
                    .titleLarge
                    ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
              ),
            ),
            Switch(
              value: repeatingStream,
              activeColor: Theme.of(context).primaryColor,
              onChanged: (value) {
                if (mounted) setState(() => repeatingStream = value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget daySwitcher(int dayIndex) {
    bool dayAlreadySelected = _selectedDaysAndTimes.containsKey(dayIndex);
    String time = '';
    if (_selectedDaysAndTimes[dayIndex] != null) {
      String dayPeriod = '';
      if (_selectedDaysAndTimes[dayIndex]!.period == DayPeriod.am) {
        dayPeriod = 'AM';
      } else if (_selectedDaysAndTimes[dayIndex]!.period == DayPeriod.pm) {
        dayPeriod = 'PM';
      }
      time =
          "${_selectedDaysAndTimes[dayIndex]!.hour}:${_selectedDaysAndTimes[dayIndex]!.minute}  $dayPeriod";
    }
    return Row(
      children: [
        Switch(
          value: dayAlreadySelected,
          activeColor: Theme.of(context).primaryColor,
          onChanged: (value) {
            if (value) {
              _selectedDaysAndTimes[dayIndex] = null;
            } else {
              _selectedDaysAndTimes.removeWhere((_, a) => _ == dayIndex);
            }
            if (mounted) setState(() {});
          },
        ),
        Expanded(
          flex: 2,
          child: Text(DateHelper.weekdays[dayIndex]),
        ),
        Expanded(
          flex: 3,
          child: TextFormField(
            autovalidateMode: AutovalidateMode.always,
            validator: (_) {
              if (dayAlreadySelected &&
                  _selectedDaysAndTimes[dayIndex] == null) {
                return AppLocalizations().timeCannotBeEmpty;
              } else
                return null;
            },
            onTap: () {
              if (dayAlreadySelected) {
                showTimePicker(
                    context: context,
                    initialTime:
                        _selectedDaysAndTimes[dayIndex] ?? TimeOfDay.now(),
                    builder: (a, widget) {
                      return MediaQuery(
                        data: MediaQuery.of(context)
                            .copyWith(alwaysUse24HourFormat: true),
                        child: Theme(
                          data: ThemeData(
                            primaryColor:
                                Theme.of(context).scaffoldBackgroundColor,
                            colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
                          ),
                          child: widget!,
                        ),
                      );
                    }).then((value) {
                  if (value == null) return;
                  if (mounted)
                    setState(() => _selectedDaysAndTimes[dayIndex] = value);
                });
              }
            },
            controller: TextEditingController(text: time),
            readOnly: true,
            decoration: InputDecoration(
              suffixIcon: Icon(Icons.schedule),
            ),
          ),
        ),
      ],
    );
  }

  Widget header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          AppLocalizations().scheduleStream,
          style: Theme.of(context).primaryTextTheme.headlineLarge
        ),
        Icon(
          Icons.schedule,
          size: _styles.tileIconWidth,
          color: Theme.of(context).primaryColorDark,
        )
      ],
    );
  }

  void init() {
    // Set initial repeting mode.
    repeatingStream =
        AppModel().notifications.selectedNotification?.schedules?.isNotEmpty ??
            false;

    // Get publist date.
    publishDate =
        AppModel().notifications.selectedNotification!.publishTimestamp;

    if (publishDate != null) {
      // get Time of day.
      publishTime = TimeOfDay.fromDateTime(publishDate!);
    }
    // Get selected notification's schedules ang get their day and time.
    for (NotificationSchedule item
        in AppModel().notifications.selectedNotification?.schedules ?? []) {
      int _hour = (item.publishTimestamp! / DateHelper.hourWithSeconds).floor();
      double _minute =
          (((item.publishTimestamp! / DateHelper.hourWithSeconds) - _hour) *
              60);
      if (_minute > 0 && _hour >= 24) {
        _minute = 0.0;
        _hour = 24;
      }
      TimeOfDay time = TimeOfDay(hour: _hour, minute: _minute.toInt());
      _selectedDaysAndTimes[item.publishDay] = time;
    }
  }
}
