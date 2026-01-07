import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/management/ui_functions/ui_functions.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/ui/pages/playlists/slide_shedule/slide_schedule_page_styles.dart';

class SlideSchedulePage extends StatefulWidget {
  final Slide slide;
  SlideSchedulePage({required this.slide});
  @override
  _SlideSchedulePageState createState() => _SlideSchedulePageState();
}

class _SlideSchedulePageState extends State<SlideSchedulePage> {
  // Loading status.
  bool isLoading = false;

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Selected date object.
  Map<DateType, Map<String, dynamic>> selectedDate = {};

  bool endDateIsLessThanStartDate = false;
  final SlideScheduleStyles _styles = SlideScheduleStyles();

  @override
  void initState() {
    initializeDateObjects();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _header(),
        _pickerTile(type: DateType.Start),
        _pickerTile(type: DateType.End),
        _validationMessage(),
        _saveButton()
      ],
    );
  }

  Widget _validationMessage() {
    Widget widget = Container();
    endDateIsLessThanStartDate = false;
    if (selectedDate[DateType.End]!['date'] != null &&
        selectedDate[DateType.Start]!['date'] != null) {
      DateTime endDate = selectedDate[DateType.End]!['date'] as DateTime;
      DateTime startDate = selectedDate[DateType.Start]!['date'] as DateTime;

      if (endDate.isBefore(startDate)) {
        endDateIsLessThanStartDate = true;
        widget = Text(
          locals.endDateCantBeLessThenStartDate,
          style: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).primaryColorDark),
        );
      }
    }

    return widget;
  }

  Widget _pickerTile({required DateType type}) {
    String? dateText = '';

    if (selectedDate[type] != null && selectedDate[type]!['text'] != null)
      dateText = selectedDate[type]!['text'];

    return Padding(
      padding: _styles.pickerTileVerticalPadding,
      child: Column(
        children: <Widget>[
          _pickerHeader(),
          Row(
            children: <Widget>[
              _textFormField(text: dateText),
              _datePickerButton(type: type),
              _hoursDropdown(type: type),
              _minutesDropdown(type: type),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hoursDropdown({required DateType type}) {
    int? hours;
    if ((selectedDate[type]!['date'] as DateTime?)?.hour != null)
      hours = (selectedDate[type]!['date'] as DateTime).hour;

    return Expanded(
      flex: 2,
      child: Container(
        height: _styles.pickerTileHeight,
        margin: EdgeInsets.only(right: _styles.hoursDropdownMarginRight),
        child: DropdownButton<int>(
          underline: Container(
              height: _styles.pickerTileUnderlineHeight,
              color: Theme.of(context).colorScheme.secondary),
          disabledHint: Text('$hours'.length == 1 ? '0$hours' : locals.hour,
              style: Theme.of(context)
                  .primaryTextTheme
                  .displaySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
          onChanged: !isLoading && selectedDate[type]!['date'] != null
              ? (int? value) {
                  DateTime? _date = selectedDate[type]!['date'] as DateTime?;
                  if (mounted) {
                    setState(() {
                      selectedDate[type]!['date'] = DateTime(
                        _date!.year,
                        _date.month,
                        _date.day,
                        value!,
                        _date.minute,
                      );
                    });
                  }
                }
              : null,
          items: UiFunctions().generateHoursDropdown(),
          iconDisabledColor: Theme.of(context).scaffoldBackgroundColor,
          value: hours,
        ),
      ),
    );
  }

  Widget _minutesDropdown({required DateType type}) {
    int? minutes;
    if ((selectedDate[type]!['date'] as DateTime?)?.minute != null)
      minutes = (selectedDate[type]!['date'] as DateTime).minute;

    return Expanded(
      flex: 2,
      child: Container(
        height: _styles.pickerTileHeight,
        child: DropdownButton<int>(
          underline: Container(
              height: _styles.pickerTileUnderlineHeight,
              color: Theme.of(context).colorScheme.secondary),
          onChanged: !isLoading && selectedDate[type]!['date'] != null
              ? (int? value) {
                  DateTime? _date = selectedDate[type]!['date'] as DateTime?;
                  if (mounted) {
                    setState(() {
                      selectedDate[type]!['date'] = DateTime(
                        _date!.year,
                        _date.month,
                        _date.day,
                        _date.hour,
                        value!,
                      );
                    });
                  }
                }
              : null,
          disabledHint: Text(
              '$minutes'.length == 1 ? '0$minutes' : locals.minutes,
              style: Theme.of(context)
                  .primaryTextTheme
                  .displaySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
          iconDisabledColor: Theme.of(context).scaffoldBackgroundColor,
          items: UiFunctions().generateMinutesDropdown(),
          value: minutes,
        ),
      ),
    );
  }

  Widget _datePickerButton({required DateType type}) {
    return Expanded(
      flex: 1,
      child: Theme(
        data: ThemeData(
          primaryColor: Theme.of(context).scaffoldBackgroundColor,
          colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
        ),
        child: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(Icons.event, size: _styles.datePickerIconSize),
              onPressed: !isLoading
                  ? () async {
                      DateTime now = DateTime.now();
                      DateTime? _selectedDate = await showDatePicker(
                        context: context,
                        initialDate: selectedDate[type]!['date'] ?? now,
                        firstDate: DateTime(1970),
                        lastDate: DateTime(2200),
                      );

                      if (_selectedDate != null) {
                        selectedDate[type] = {
                          'date': _selectedDate,
                          'text': DateHelper.ddmmyyyy.format(_selectedDate)
                        };
                      }
                      if (mounted) setState(() {});
                    }
                  : null,
            );
          },
        ),
      ),
    );
  }

  Widget _textFormField({required String? text}) {
    return Expanded(
      flex: 3,
      child: TextFormField(
        controller: TextEditingController(
          text: text,
        ),
        decoration: InputDecoration(
            hintText: locals.date,
            hintStyle: Theme.of(context)
                .primaryTextTheme
                .displaySmall
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
            border: UnderlineInputBorder(
                borderSide: BorderSide(
                    width: _styles.pickerTileUnderlineHeight,
                    color: Theme.of(context).colorScheme.secondary))),
        autovalidateMode: AutovalidateMode.always,
        readOnly: true,
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: _styles.headerPaddingVertical,
      child: Row(
        children: <Widget>[
          Text(
            locals.slideSchedule,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
        ],
      ),
    );
  }

  Widget _saveButton() {
    bool enableSaveButton = selectedDate[DateType.Start]!['date'] != null &&
        selectedDate[DateType.End]!['date'] != null &&
        !endDateIsLessThanStartDate;
    return Padding(
      padding: _styles.saveButtonTopPadding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            child: !isLoading
                ? TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.secondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: _styles.saveButtonBorderRadius,
                      ),
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                    child: Padding(
                      padding: _styles.saveButtonPadding,
                      child: Text(
                        locals.save,
                        style: Theme.of(context)
                            .primaryTextTheme
                            .labelLarge
                            ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_REGULAR),
                      ),
                    ),
                    onPressed: enableSaveButton
                        ? () async {
                            if (mounted) {
                              setState(() {
                                isLoading = true;
                              });
                            }

                            // Update slide.
                            await AppModel().slide.updateSlide(
                                slide: widget.slide,
                                slideTypeId: widget.slide.slideType!.id,
                                slideName: widget.slide.slideName,
                                playlistId: widget.slide.parentPlaylist!['id'],
                                durationInSeconds:
                                    widget.slide.durationInSeconds,
                                disabledTimestamp:
                                    (selectedDate[DateType.End]!['date']
                                            as DateTime)
                                        .millisecondsSinceEpoch,
                                enabledTimestamp:
                                    (selectedDate[DateType.Start]!['date']
                                            as DateTime)
                                        .millisecondsSinceEpoch);
                            if (mounted) {
                              setState(() {
                                isLoading = false;
                              });
                            }

                            Navigator.of(context).pop();
                          }
                        : null,
                  )
                : CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation(Theme.of(context).primaryColor),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _pickerHeader() {
    return Row(
      children: <Widget>[
        Expanded(flex: 3, child: Text(locals.date)),
        Container(
            width:
                _styles.datePickerIconSize * _styles.pickerHeaderSpaceFactor),
        Expanded(flex: 2, child: Text(locals.hour)),
        Expanded(flex: 2, child: Text(locals.minutes)),
      ],
    );
  }

  void initializeDateObjects() {
    // Start date object.
    Map<String, dynamic> startDateObject = {};
    // If milliseconds is exists.
    if (widget.slide.enabledTimestamp != null) {
      // Milliseconds convert to Date.
      DateTime _startDate = DateTime.fromMillisecondsSinceEpoch(
          widget.slide.enabledTimestamp!.toInt());

      // Create date object.
      startDateObject = {
        'date': _startDate,
        'text': DateHelper.ddmmyyyy.format(_startDate)
      };
    }
    // End date object.
    Map<String, dynamic> endDateObject = {};

    // If milliseconds is exists.
    if (widget.slide.enabledTimestamp != null) {
      // Milliseconds convert to Date.
      DateTime _endDate = DateTime.fromMillisecondsSinceEpoch(
          widget.slide.disabledTimestamp!.toInt());
      // Create date object.
      endDateObject = {
        'date': _endDate,
        'text': DateHelper.ddmmyyyy.format(_endDate)
      };
    }
    if (mounted) {
      setState(() {
        selectedDate = {
          DateType.Start: startDateObject,
          DateType.End: endDateObject,
        };
      });
    }
  }
}

enum DateType { Start, End }
