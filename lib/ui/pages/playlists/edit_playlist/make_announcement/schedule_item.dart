import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/slide_schedule.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/make_announcement/schedule_item_styles.dart';
import 'package:flutter/material.dart';

class ScheduleItem extends StatefulWidget {
  final SlideSchedule schedule;
  final Function(SlideSchedule?) onRemove;
  final Function(SlideSchedule?) onChange;

  ScheduleItem({
    required this.schedule,
    required this.onRemove,
    required this.onChange,
  });

  @override
  _ScheduleItemState createState() => _ScheduleItemState();
}

class _ScheduleItemState extends State<ScheduleItem> {
  SlideSchedule? schedule;

  // Object for oublist date.
  DateTime? publishDate;

  // Object for oublist time.
  TimeOfDay? publishTime;

  // Selected dropdowns state value.
  int? _state;

  final ScheuleItemStyles _styles = ScheuleItemStyles();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: _styles.scheduleItemMargin,
      padding: _styles.scheduleItemMargin,
      decoration: BoxDecoration(
        borderRadius: _styles.itemBorderRadius,
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: _styles.itemBoxShadows,
      ),
      child: Row(
        children: [
          _dropdown(),
          _datePicker(),
          _timePicker(),
          _removeButton(schedule),
        ],
      ),
    );
  }

  Widget _dropdown() {
    Widget child = Padding(
      padding: _styles.inputRightPadding,
      // child: Text('dropdown'),

      /// TODO
      // child: dropdown.DropdownButton<int>(
      //   value: _state,
      //   style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
      //         color: Theme.of(context).secondaryHeaderColor,
      //       ),
      //   selectedItemBuilder: (_) {
      //     return [
      //       Container(
      //         alignment: Alignment.center,
      //         child: Text(
      //           AppLocalizations().show,
      //           style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
      //                 color: Theme.of(context).secondaryHeaderColor,
      //               ),
      //         ),
      //       ),
      //       Container(
      //         alignment: Alignment.center,
      //         child: Text(
      //           AppLocalizations().hide,
      //           style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
      //                 color: Theme.of(context).secondaryHeaderColor,
      //               ),
      //         ),
      //       ),
      //     ];
      //   },
      //   itemHeight: dropdownHeight,
      //   underline: Container(
      //     color: Theme.of(context)
      //         .secondaryHeaderColor
      //         .withOpacity(AppThemes.OPACITY_MIDDLE),
      //     height: underlineBorderWidth,
      //   ),
      //   items: [
      //     dropdown.DropdownMenuItem<int>(
      //       child: Text(
      //         AppLocalizations().show,
      //         textAlign: TextAlign.end,
      //         style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
      //               color: _state == 1
      //                   ? Theme.of(context).scaffoldBackgroundColor
      //                   : Theme.of(context).secondaryHeaderColor,
      //             ),
      //       ),
      //       value: 1,
      //     ),
      //     dropdown.DropdownMenuItem<int>(
      //       child: Text(
      //         AppLocalizations().hide,
      //         style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
      //               color: _state == 2
      //                   ? Theme.of(context).scaffoldBackgroundColor
      //                   : Theme.of(context).secondaryHeaderColor,
      //             ),
      //       ),
      //       value: 2,
      //     ),
      //   ],
      //   onChanged: (value) {
      //     if (mounted) {
      //       setState(() {
      //         _state = value;
      //         schedule.state.id = _state;
      //         widget.onChange(schedule);
      //       });
      //     }
      //   },
      // ),
    );

    if (AppModel().ui.deviceIsIpad) child = Expanded(child: child);

    return child;
  }

  Widget _removeButton(SlideSchedule? schedule) {
    return IconButton(
      color: Theme.of(context).primaryColorDark,
      icon: Icon(Icons.delete_outline),
      onPressed: () => widget.onRemove(schedule),
    );
  }

  void _onChange() {
    int _timeInMilliseconds = 0;

    if (publishTime != null) {
      _timeInMilliseconds =
          Duration(hours: publishTime!.hour, minutes: publishTime!.minute)
              .inMilliseconds;
    }

    publishDate =
        DateTime(publishDate!.year, publishDate!.month, publishDate!.day);
    schedule!.stateTimestamp = DateTime.fromMillisecondsSinceEpoch(
      publishDate!.millisecondsSinceEpoch + _timeInMilliseconds,
    ).millisecondsSinceEpoch;
    widget.onChange(schedule);
  }

  Widget _datePicker() {
    final DateTime now = DateTime.now();

    String _date = '';

    if (publishDate != null) _date = DateHelper.ddmmyyyy.format(publishDate!);

    return Expanded(
        child: Padding(
      padding: _styles.inputRightPadding,
      child: TextFormField(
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
                _onChange();
              });
            }
          });
        },
        controller: TextEditingController(text: _date),
        readOnly: true,
        decoration: InputDecoration(
          suffixIcon: Icon(Icons.calendar_today),
          hintText: AppLocalizations().date,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
              width: _styles.underlineBorderWidth,
            ),
          ),
          hintStyle: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
              ),
        ),
      ),
    ));
  }

  Widget _timePicker() {
    String _time = '';

    if (publishTime != null) _time = publishTime!.format(context);

    return Expanded(
      child: TextFormField(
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
                _onChange();
              });
            }
          });
        },
        controller: TextEditingController(text: _time),
        readOnly: true,
        decoration: InputDecoration(
          suffixIcon: Icon(Icons.schedule),
          hintText: AppLocalizations().time,
          hintStyle: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
              ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
              width: _styles.underlineBorderWidth,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    schedule = widget.schedule.copeyWith();
    DateTime _date = DateTime.fromMillisecondsSinceEpoch(
        widget.schedule.stateTimestamp?.toInt() ?? 0);
    publishDate = DateTime(_date.year, _date.month, _date.day);
    publishTime = TimeOfDay.fromDateTime(_date);
    _state = widget.schedule.state?.id ?? 2;
    super.initState();
  }
}
