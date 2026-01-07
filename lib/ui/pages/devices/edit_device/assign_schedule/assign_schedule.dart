import 'dart:async';

import 'package:boldcast_v3/ui/pages/devices/edit_device/assign_schedule/assign_schedule_styles.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/schedule.dart';

class AssignSchedule extends StatefulWidget {
  final Device? device;
  AssignSchedule({this.device});

  @override
  _AssignScheduleState createState() => _AssignScheduleState();
}

class _AssignScheduleState extends State<AssignSchedule> {
  late StreamSubscription schedulesStreamSubscription;
  late StreamSubscription devicesStreamSubscription;
  List<Schedule?> schedules = [];
  Device? selectedDevice;
  final AssignAScheduleStyles _styles = AssignAScheduleStyles();

  @override
  void initState() {
    selectedDevice = widget.device;

    schedulesStreamSubscription =
        AppModel().schedules.schedulesStream.listen((data) {
      schedules = data ?? [];
      if (mounted) setState(() {});
    });
    devicesStreamSubscription =
        AppModel().devices.devicesStream.listen((List<Device?>? data) {
      if (mounted) {
        for (Device? item in data ?? []) {
          if (item!.id == widget.device!.id) {
            selectedDevice = item;
            break;
          }
        }

        setState(() {});
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        header(),
        selectedDeviceWidget(),
        schedulesWidget(),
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
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: selectedDevice != null ? Theme.of(context).scaffoldBackgroundColor : Theme.of(context).disabledColor,
              ),
              child: Container(
                child: Text(
                  AppLocalizations.of(context)!.assign.toUpperCase(),
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                      color: Theme.of(context).scaffoldBackgroundColor),
                ),
              ),
              onPressed: selectedDevice != null
                  ? () {
                      AppModel()
                          .devices
                          .assignSchedule(device: selectedDevice!)
                          .then((value) => AppModel()
                              .reports
                              .getDeviceTimeline(device: selectedDevice));

                      Navigator.of(context).pop();
                    }
                  : null,
            ),
          ),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: _styles.buttonsBorderRadius),
                side: BorderSide(
                    color: Theme.of(context).primaryColor,
                    width: _styles.buttonsBorderWidth),
              ),
              child: Container(
                child: Text(
                  AppLocalizations.of(context)!.cancel.toUpperCase(),
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                      color: Theme.of(context).primaryColor),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget selectedDeviceWidget() {
    return Padding(
      padding: _styles.scheduleSectionPaddingVertical,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.playerName),
          TextField(
            controller:
                TextEditingController(text: selectedDevice?.deviceName ?? ''),
            enabled: false,
          )
        ],
      ),
    );
  }

  Widget schedulesWidget() {
    List<Schedule?> _selectedSchedlues = [];
    List<int?> assignedSchedulesIdentifiers = [];
    if (selectedDevice != null) {
      assignedSchedulesIdentifiers =
          List.generate(selectedDevice!.assignedSchedules!.length, (int index) {
        return selectedDevice!.assignedSchedules![index].id as int?;
      });
    }

    for (Schedule? item in schedules) {
      if (assignedSchedulesIdentifiers.contains(item!.id))
        _selectedSchedlues.add(item);
    }

    return Padding(
      padding: _styles.scheduleSectionPaddingVertical,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.selectSchedule),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                if (selectedDevice == null) return;

                final List<Schedule?> _selecetedSchedules = await showDialog(
                      context: context,
                      builder: (_) => MultiselectDialogContent(
                          selected: _selectedSchedlues),
                    ) ??
                    _selectedSchedlues;

                if (mounted) {
                  List<Location> _locations = [];
                  for (Schedule? item in _selecetedSchedules) {
                    if (item != null)
                      _locations
                          .add(Location(id: item.id, location: item.location));
                  }
                  setState(() {
                    selectedDevice = selectedDevice!?.copyWith(
                      assignedSchedules: _locations,
                    );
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
                    _selectedSchedlues.length,
                    (int index) {
                      return Container(
                        height: _styles.deviceButtonHeight,
                        margin: EdgeInsets.symmetric(
                            horizontal: _styles.tagsSpacing),
                        padding: _styles.actionChipPaddingHorizontal,
                        decoration: BoxDecoration(
                            color: Theme.of(context).primaryColorDark,
                            borderRadius: _styles.actionButtonBorderRadius),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                _selectedSchedlues[index]!.scheduleName!,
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
                                  _selectedSchedlues.remove(index);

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
    schedulesStreamSubscription.cancel();
    devicesStreamSubscription.cancel();
    super.dispose();
  }
}

class MultiselectDialogContent extends StatefulWidget {
  final List<Schedule?>? selected;

  MultiselectDialogContent({this.selected});

  @override
  _MultiselectDialogContentState createState() =>
      _MultiselectDialogContentState();
}

class _MultiselectDialogContentState extends State<MultiselectDialogContent> {
  List<Schedule?> selectedSchedules = [];
  List<Schedule?> allSchedules = [];
  StreamSubscription? schedulesStreamSubscription;

  @override
  void initState() {
    super.initState();
    if (widget.selected != null) selectedSchedules..addAll(widget.selected!);
    schedulesStreamSubscription =
        AppModel().schedules.schedulesStream.listen((data) {
      allSchedules = data ?? [];
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: allSchedules.map((item) {
            bool contains = false;
            for (Schedule? _selected in selectedSchedules) {
              if (_selected!.id == item!.id) {
                contains = true;
                break;
              }
            }
            return CheckboxListTile(
              value: contains,
              title: Text(item!.scheduleName!),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() {
                    selectedSchedules.add(item);
                  });
                } else if (!status && mounted) {
                  setState(() {
                    selectedSchedules.remove(item);
                  });
                }
              },
            );
          }).toList(),
        ),
        Container(
          padding: AssignAScheduleStyles().multiselectDialogPaddingVertical,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.cancel),
                onPressed: () => Navigator.of(context).pop(),
              ),
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.save),
                onPressed: () => Navigator.of(context).pop(selectedSchedules),
              ),
            ],
          ),
        )
      ],
    );
  }

  @override
  void dispose() {
    schedulesStreamSubscription?.cancel();
    super.dispose();
  }
}
