import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/ui/pages/schedules/assign_schedule/assign_schedule.dart';
import 'package:boldcast_v3/ui/pages/schedules/schedule_options/schedule_options_styles.dart';

class ScheduleOptions extends StatefulWidget {
  final Schedule? schedule;
  final Function(bool) isLoading;
  ScheduleOptions({required this.schedule, required this.isLoading});

  @override
  _ScheduleOptionsState createState() => _ScheduleOptionsState();
}

class _ScheduleOptionsState extends State<ScheduleOptions> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  late StreamSubscription permissionsStreamSubscription;
  WorkspacePermission? _permission;
  late TextStyle _buttonTextStyle;
  final ScheduleOptionsStyles _styles = ScheduleOptionsStyles();

  @override
  void initState() {
    _buttonTextStyle = Theme.of(GlobalContext.context)
        .primaryTextTheme
        .bodyLarge
        ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD) ?? TextStyle(
        fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD);
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.schedules];
      if (mounted) setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    permissionsStreamSubscription.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _header(),
        _edit(),
        _assignADevice(),
        _delete(),
      ],
    );
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles. headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.schedule,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.time_table,
            size:  _styles.scheduleIconSize,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget _delete() {
    bool _enabled = _permission?.delete ?? false;
    return Builder(
      builder: (context) => Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListTile(
          leading: Image.asset(
            AppImages.delete,
            width:  _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary,
          ),
          title: Text(
            locals.delete,
            style: _buttonTextStyle?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary,
            ),
          ),
          onTap: _enabled
              ? () async {
                  // Close schedule options dialog.
                  Navigator.of(context).pop();

                  // Show confirmation dialog and get status.
                  bool confirmed = await Dialogs().showConformationDialog(
                    title: locals.deleteSchedule,
                    description: locals.youAreAboutToDeleteYourSchedule,
                  );

                  // If request confirmed delete schedule
                  if (confirmed) {
                    widget.isLoading(true);
                    await AppModel()
                        .schedules
                        .deleteSchedule(schedule: widget.schedule!);
                    widget.isLoading(false);
                  }
                }
              : null,
        ),
      ),
    );
  }

  Widget _edit() {
    bool _enabled = _permission?.update ?? false;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(CustomIcons.edit,
            size:  _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary),
        title: Text(
          locals.edit,
          style: _buttonTextStyle?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled
            ? () {
                Navigator.of(context)
                    .push(AppRoutes.editSchedule(schedule: widget.schedule));
              }
            : null,
      ),
    );
  }

  Widget _assignADevice() {
    bool _enabled = _permission?.update ?? false;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(CustomIcons.time_table,
            size:  _styles.tileIconWidth,
            color: _enabled
                ? Theme.of(context).secondaryHeaderColor
                : Theme.of(context).colorScheme.secondary),
        title: Text(
          locals.assignToPlayer,
          style: _buttonTextStyle?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled
            ? () async {
                Navigator.of(context).pop();
                Dialogs().showMainDialog(
                  expandedByHeight: false,
                  content: AssignSchedule(schedule: widget.schedule),
                );
              }
            : null,
      ),
    );
  }
}
