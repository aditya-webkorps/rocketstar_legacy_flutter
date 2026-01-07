import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device_group.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_device_group_styles.dart';

class EditDeviceGroup extends StatefulWidget {
  final DeviceGroup? deviceGroup;
  final Function(bool)? isLoading;

  EditDeviceGroup({
    required this.deviceGroup,
    this.isLoading,
  });
  @override
  _EditDeviceGroupState createState() => _EditDeviceGroupState();
}

class _EditDeviceGroupState extends State<EditDeviceGroup> {
  // Loacalization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading status.
  bool isLoading = false;
  int? id;

  StreamSubscription? devicesGroupsSubscription;
  StreamSubscription? devicesSubscription;

  final TextEditingController groupNameTextEditingController =
      TextEditingController();
  late StreamSubscription permissionsStreamSubscription;

  WorkspacePermission? _permission;
  final EditDeviceGroupStyles _styles = EditDeviceGroupStyles();

  @override
  void initState() {
    super.initState();

    groupNameTextEditingController.text = widget.deviceGroup?.groupName ?? '';

    devicesGroupsSubscription =
        AppModel().devicesGroups.devicesGroupsStream.listen((_) {
      if (mounted) setState(() {});
    });

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.players];
      if (mounted) setState(() {});
    });

    devicesSubscription = AppModel().devices.devicesStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    devicesGroupsSubscription?.cancel();
    devicesSubscription?.cancel();
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: _styles.headerPaddingHorizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    flex: 3,
                    child: Text(
                      '${locals.group}: ${widget.deviceGroup!.groupName}',
                      style: Theme.of(context).primaryTextTheme.headlineLarge
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Image.asset(
                      AppImages.folder,
                      width: _styles.uploadIconSize,
                      height: _styles.uploadIconSize,
                      color: Theme.of(context).primaryColorDark,
                    ),
                  )
                ],
              ),
            ),
            _styles.divider,
            _startAllDevices(),
            _stopAllDevices(),
            _groupSettings(),
            _deleteGroup(),
          ],
        ),
      ],
    );
  }

  Widget _startAllDevices() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(AppImages.rocket, width: _styles.iconWidth),
        title: Text(
          locals.startAllPlayers,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () async {
          Navigator.of(context).pop();
          bool confirmed = await Dialogs().showConformationDialog(
              title: locals.startPlayerGroup,
              description: locals.youAreAboutToStartAllPlayersFromPlayerGroup);
          if (confirmed) {
            widget.isLoading!(true);
            await AppModel().devicesGroups.changeStatus(
                  statusId: 1,
                  deviceGroupId: widget.deviceGroup!.id,
                );
            widget.isLoading!(false);
          }
        },
      ),
    );
  }

  Widget _stopAllDevices() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(AppImages.stopDevices, width: _styles.iconWidth),
        title: Text(
          locals.stopPlayerGroup,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () async {
          Navigator.of(context).pop();
          bool confirmed = await Dialogs().showConformationDialog(
              title: locals.stopPlayerGroup,
              description: locals.youAreAboutToStopAllPlayersFromPlayerGroup);
          if (confirmed) {
            widget.isLoading!(true);
            await AppModel().devicesGroups.changeStatus(
                statusId: 2, deviceGroupId: widget.deviceGroup!.id);

            widget.isLoading!(false);
          }
        },
      ),
    );
  }

  Widget _groupSettings() {
    final bool _enabled = (_permission?.update ?? false);
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(AppImages.settings, width: _styles.iconWidth),
        title: Text(
          locals.groupSettings,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled
            ? () {
                widget.isLoading!(true);
                Navigator.of(context).pop();
                Dialogs().showMainDialog(
                    content: groupSettingsDialog(), expandedByHeight: false);
                widget.isLoading!(false);
              }
            : null,
      ),
    );
  }

  Widget _deleteGroup() {
    final bool _enabled = (_permission?.delete ?? false);
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(AppImages.deleteLight, width: _styles.iconWidth),
        title: Text(
          locals.delete,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                color: _enabled
                    ? Theme.of(context).secondaryHeaderColor
                    : Theme.of(context).colorScheme.secondary,
              ),
        ),
        onTap: _enabled
            ? () async {
                Navigator.of(context).pop();
                bool confirmed = await Dialogs().showConformationDialog(
                    title: locals.deleteGroup,
                    description: locals.youAreAboutToDeleteYourGroup);
                if (confirmed && widget.deviceGroup?.id != null) {
                  widget.isLoading!(true);

                  await AppModel()
                      .devicesGroups
                      .deleteDeviceGroup(deviceGroupId: widget.deviceGroup!.id);
                  widget.isLoading!(false);
                }
              }
            : null,
      ),
    );
  }

  Widget groupSettingsDialog() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: MediaQuery.of(context).size.width,
          padding: _styles.headerPaddingHorizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Text(
                  '${locals.group}: ${widget.deviceGroup!.groupName}',
                  style: Theme.of(context).primaryTextTheme.headlineLarge
                ),
              ),
              Expanded(
                flex: 1,
                child: Image.asset(
                  AppImages.folder,
                  width: _styles.uploadIconSize,
                  height: _styles.uploadIconSize,
                  color: Theme.of(context).primaryColorDark,
                ),
              )
            ],
          ),
        ),
        _styles.divider,
        Row(
          children: <Widget>[
            Image.asset(AppImages.settings, width: _styles.iconWidth),
            Container(
              margin: _styles.groupSettingsMargin,
              child: Text(
                locals.groupSettings,
                textAlign: TextAlign.start,
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    color: Theme.of(context).secondaryHeaderColor,
                    fontWeight: AppThemes.FONTWEIGHT_LIGHT),
              ),
            ),
          ],
        ),
        TextFormField(
          controller: groupNameTextEditingController,
          decoration: InputDecoration(
              labelText: locals.name.toUpperCase(),
              labelStyle: Theme.of(context).primaryTextTheme.bodySmall),
        ),
        Container(
          margin: _styles.createButtonVerticalMargin,
          child: TextButton(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              backgroundColor: Theme.of(context).primaryColor,
            ),
            child: Container(
              child: Text(
                AppLocalizations.of(context)!.save.toUpperCase(),
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).scaffoldBackgroundColor),
              ),
            ),
            onPressed: () {
              AppModel().devicesGroups.updateDeviceGroup(
                    deviceGroupId: widget.deviceGroup!.id,
                    groupName: groupNameTextEditingController.text,
                  );
              AppKeys.navigatorKey.currentState!.pop();
            },
          ),
        ),
      ],
    );
  }

  Widget confirmDialog() {
    return Column(
      children: <Widget>[
        Container(
          alignment: Alignment.centerLeft,
          margin: _styles.deletingContentMarginVertical,
          child: Text(
            locals.deletingContent,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
        ),
        Expanded(
          child: Text(
            locals.areYouSureYouWantToDeleteThisContent,
            textAlign: TextAlign.start,
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
                fontWeight: AppThemes.FONTWEIGHT_LIGHT),
          ),
        ),
        AnimatedCrossFade(
          duration: Duration(milliseconds: 300),
          crossFadeState:
              !isLoading ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          firstChild: Container(
            child: TextButton(
              style: TextButton.styleFrom(
                padding: _styles.createButtonPadding,
                shape: RoundedRectangleBorder(
                    borderRadius: _styles.createButtonBorderRadius),
                backgroundColor: Theme.of(context).primaryColor,
              ),
              onPressed: () {},
              child: Text(
                locals.confirm.toUpperCase(),
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).scaffoldBackgroundColor),
              ),
            ),
          ),
          secondChild: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.secondary),
          ),
        ),
      ],
    );
  }
}
