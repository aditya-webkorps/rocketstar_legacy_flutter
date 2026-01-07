import 'dart:async';

import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/ui/pages/schedules/assign_schedule/assign_schedule_styles.dart';

class AssignSchedule extends StatefulWidget {
  final Schedule? schedule;
  AssignSchedule({this.schedule});

  @override
  _AssignScheduleState createState() => _AssignScheduleState();
}

class _AssignScheduleState extends State<AssignSchedule> {
  List<DropdownMenuItem<Schedule>> scheduleDropdownItems = [];
  StreamSubscription? schedulesStreamSubscription;
  Schedule? selectedSchedule;
  List<Schedule?> _schedules = [];
  List<Schedule?>? allSchedules = [];
  final AssignAScheduleStyles _styles = AssignAScheduleStyles();

  @override
  void initState() {
    if (widget.schedule == null || widget.schedule?.id == null) {
      if (mounted) {
        schedulesStreamSubscription =
            AppModel().schedules.schedulesStream.listen((list) {
          setState(() {
            allSchedules = list;
            _schedules = list ?? [];
            scheduleDropdownItems = getSchedulesDropdowns();
          });
        });
      }
    } else {
      selectedSchedule = widget.schedule;
    }
    super.initState();
  }

  List<DropdownMenuItem<Schedule>> getSchedulesDropdowns() {
    List<DropdownMenuItem<Schedule>> _scheduleDropdownItems = List.generate(
      _schedules.length,
      (index) => DropdownMenuItem<Schedule>(
        child: Text(_schedules[index]!.scheduleName!),
        value: _schedules[index],
      ),
    );
    return _scheduleDropdownItems;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        header(),
        schedules(),
        devices(),
        buttons(),
      ],
    );
  }

  Widget buttons() {
    return Padding(
      padding: _styles.buttonsVerticalPadding,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: _styles.buttonsBorderRadius),
                foregroundColor: selectedSchedule != null ? null : Theme.of(context).disabledColor,
                backgroundColor: selectedSchedule != null ? Theme.of(context).primaryColor : null,
              ),
              child: Container(
                child: Text(
                  AppLocalizations.of(context)!.assign.toUpperCase(),
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                      color: Theme.of(context).scaffoldBackgroundColor),
                ),
              ),
              onPressed: selectedSchedule != null
                  ? () {
                      AppModel().schedules.assign(schedule: selectedSchedule!);
                      Navigator.of(context).pop();
                    }
                  : null,
            ),
          ),
          Container(width: _styles.buttonsSpace),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: _styles.buttonsBorderRadius,
                ),
                side: BorderSide(
                    color: Theme.of(context).primaryColor,
                    width: _styles.buttonsBorderWidth),
              ),
              child: Text(
                AppLocalizations.of(context)!.cancel.toUpperCase(),
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).primaryColor),
              ),
              onPressed: () {
                AppModel().schedules.getSchedulesByWorkspaceId();
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget schedules() {
    return Padding(
      padding: _styles.scheduleSectionPaddingVertical,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.selectSchedule),
          DropdownButton<Schedule>(
            isExpanded: true,
            items: scheduleDropdownItems,
            value: selectedSchedule,
            disabledHint: Text(
              widget.schedule?.scheduleName ?? '',
              style: TextStyle(color: Theme.of(context).secondaryHeaderColor),
            ),
            onChanged: widget.schedule == null
                ? (value) {
                    if (mounted) setState(() => selectedSchedule = value);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget devices() {
    List<Device?> _devices = [];
    List<int?> assignedDevicesIdentifiers = [];
    if (selectedSchedule != null) {
      assignedDevicesIdentifiers =
          List.generate(selectedSchedule!.assignedDevices!.length, (int index) {
        return selectedSchedule!.assignedDevices![index].id as int?;
      });
    }

    for (Device? item
        in AppModel().devices.devicesStream.value ?? []) {
      if (assignedDevicesIdentifiers.contains(item!.id)) {
        _devices.add(item);
      }
    }

    return Padding(
      padding: _styles.scheduleSectionPaddingVertical,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.assignPlayer),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                if (selectedSchedule == null) return;

                List<Device?>? _selecetedDevices = await showDialog(
                  context: context,
                  builder: (_) => MultiselectDialogContent(
                    selected: _devices,
                  ),
                );
                _selecetedDevices ??= [];
                if (mounted) {
                  List<Location> _locations = [];
                  for (Device? item in _selecetedDevices) {
                    if (item != null) _locations.add(item.getLocation());
                  }
                  setState(() {
                    selectedSchedule = selectedSchedule!?.copyWith(
                      assignedDevices: _locations,
                    );
                    for (int i = 0; i < _schedules.length; i++) {
                      if (selectedSchedule!.id == _schedules[i]!.id) {
                        _schedules[i] = selectedSchedule;
                        scheduleDropdownItems = getSchedulesDropdowns();
                        break;
                      }
                    }
                  });
                }
              },
              child: Container(
                constraints:
                    BoxConstraints(minHeight: _styles.deviceSectionMinHeight),
                padding: _styles.deviceSectionVerticalPadding,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                        color: Theme.of(context).secondaryHeaderColor,
                        width: _styles.deviceSectionBottomBorderWidth),
                  ),
                ),
                child: Wrap(
                  spacing: _styles.tagsSpacing,
                  runSpacing: _styles.tagsSpacing,
                  alignment: WrapAlignment.start,
                  children: List.generate(
                    _devices.length,
                    (int index) {
                      return Container(
                        height: _styles.deviceButtonHeight,
                        margin: EdgeInsets.symmetric(
                            horizontal: _styles.tagsSpacing),
                        padding: _styles.actionChipPaddingHorizontal,
                        decoration: BoxDecoration(
                            color: Theme.of(context).primaryColorDark,
                            borderRadius: BorderRadius.circular(
                                _styles.actionBUttonBorderRadius)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                _devices[index]!.deviceName!,
                                maxLines: _styles.tagActionButtonMaxLine,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .titleMedium
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .scaffoldBackgroundColor),
                              ),
                            ),
                            Padding(
                              padding:
                                  _styles.actionButtonRemoveIconPaddingLeft,
                              child: GestureDetector(
                                child: Icon(
                                  Icons.highlight_off,
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                ),
                                onTap: () {
                                  for (Location item
                                      in selectedSchedule!.assignedDevices!) {
                                    if (item.id == _devices[index]!.id) {
                                      selectedSchedule!.assignedDevices!
                                          .remove(item);
                                      break;
                                    }
                                  }
                                  if (mounted) setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.assignSchedule,
          style: Theme.of(context).primaryTextTheme.headlineLarge?.copyWith(
                color: Theme.of(context).primaryColorDark,
              ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    schedulesStreamSubscription?.cancel();
    _schedules = [];
    super.dispose();
  }
}

class MultiselectDialogContent extends StatefulWidget {
  final List<Device?>? selected;

  MultiselectDialogContent({this.selected});

  @override
  _MultiselectDialogContentState createState() =>
      _MultiselectDialogContentState();
}

class _MultiselectDialogContentState extends State<MultiselectDialogContent> {
  List<Device?>? selectedDevices;

  @override
  void initState() {
    super.initState();
    selectedDevices = [];
    if (widget.selected != null)
      (selectedDevices ?? [])..addAll(widget.selected!);
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: (AppModel().devices.devicesStream.value ?? [])
              .map((item) {
            bool contains = false;
            for (var _selected in selectedDevices!) {
              if (_selected!.id == item!.id) {
                contains = true;
                break;
              }
            }
            return CheckboxListTile(
              value: contains,
              title: Text(item!.deviceName!),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() => selectedDevices!.add(item));
                } else if (!status && mounted) {
                  setState(() => selectedDevices!.remove(item));
                }
              },
            );
          }).toList(),
        ),
        Padding(
          padding: AssignAScheduleStyles().multiselectDialogPaddingVertical,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.cancel),
                onPressed: () => Navigator.of(context).pop(null),
              ),
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.save),
                onPressed: () => Navigator.of(context).pop(selectedDevices),
              ),
            ],
          ),
        )
      ],
    );
  }
}
