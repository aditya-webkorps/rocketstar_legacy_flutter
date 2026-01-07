import 'dart:async';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_device_group_styles.dart';

class EditDevice extends StatefulWidget {
  final Device? device;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final Function(bool)? isLoading;

  EditDevice({
    this.device,
    this.isLoading,
    this.scaffoldKey,
  });

  @override
  _EditDeviceState createState() => _EditDeviceState();
}

class _EditDeviceState extends State<EditDevice> {
  // Loacalization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading status.
  bool isLoading = false;

  late StreamSubscription permissionsStreamSubscription;

  WorkspacePermission? _permission;
  final EditDeviceGroupStyles _styles = EditDeviceGroupStyles();

  @override
  void dispose() {
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.players];
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Container(
          child: Column(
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
                        '${locals.player}: ${widget.device!.deviceName}',
                        style: Theme.of(context).primaryTextTheme.headlineLarge
                      ),
                    ),
                    Expanded(
                      child: Image.asset(
                        AppImages.tv,
                        width: _styles.uploadIconSize,
                        height: _styles.uploadIconSize,
                        color: Theme.of(context).primaryColorDark,
                      ),
                    )
                  ],
                ),
              ),
              _styles.divider,
              _editDevice(),
              if (widget.device?.deviceType?.id == 3) _copyPlayerURL(),
              _deleteDevice()
            ],
          ),
        ),
        if (isLoading) Dialogs().showLoading(),
      ],
    );
  }

  Widget _editDevice() {
    final bool _enabled = (_permission?.update ?? false) &&
        !isLoading &&
        !(widget.device?.isLocked ?? false);

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.edit,
          color: _enabled
              ? Theme.of(context).secondaryHeaderColor
              : Theme.of(context).colorScheme.secondary,
        ),
        title: Text(
          locals.editPlayer,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled
            ? () async {
                Navigator.of(context).pop();
                Navigator.of(context)
                    .push(AppRoutes.editDevice(device: widget.device));
              }
            : null,
      ),
    );
  }

  Widget _deleteDevice() {
    final bool _enabled = (_permission?.delete ?? false) &&
        !isLoading &&
        !(widget.device?.isLocked ?? false);
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(
          AppImages.deleteLight,
          width: _styles.iconWidth,
          color: _enabled
              ? Theme.of(context).secondaryHeaderColor
              : Theme.of(context).disabledColor,
        ),
        title: Text(
          locals.deletePlayer,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: _enabled
                  ? Theme.of(context).secondaryHeaderColor
                  : Theme.of(context).colorScheme.secondary),
        ),
        onTap: _enabled
            ? () async {
                Navigator.of(context).pop();
                bool confirmed = await Dialogs().showConformationDialog(
                    title: locals.deletePlayer,
                    description: locals.youAreAboutToDeleteYourPlayer);
                if (confirmed) {
                  await AppModel()
                      .devices
                      .deleteDevice(deviceId: widget.device!.id);
                }
              }
            : null,
      ),
    );
  }

  Widget _openVirtualPlayer() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(
          AppImages.redirect,
          width: _styles.iconWidth,
          color: Theme.of(context)
              .secondaryHeaderColor
              .withOpacity(AppThemes.OPACITY_MIDDLE),
        ),
        title: Text(
          locals.openVirtualPlayer,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
        onTap: () async {
          setState(() {
            isLoading = true;
          });
          UsersResponse<String> data = await AppModel().auth.getToken();
          String url =
              '${BoldcastUrls().playerDeviceUrl}${widget.device!.secretCode}';

          if (data.error?.message == null &&
              (data.response?.trim().isNotEmpty ?? false)) {
            url += '?token=${data.response}';
          }

          setState(() {
            isLoading = false;
          });
          Navigator.of(context).pop();
          await launch(
            url,
            headers: {"Authorization": ApiHeaders.authorization},
            forceSafariVC: false,
            forceWebView: false,
          );
        },
      ),
    );
  }

  Widget _releaseSession() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Image.asset(
          AppImages.stopButton,
          width: _styles.iconWidth,
          color: Theme.of(context).secondaryHeaderColor.withOpacity(0.6),
        ),
        title: Text(
          locals.clearSession,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
        onTap: () async {
          Navigator.of(context).pop();
          bool confirmed = await showConformationDialog(
              title: locals.clearSession,
              description: locals.youAreAboutToClearTheSessionOfVirtualPlayer);

          if (confirmed) {
            AppModel().player.clearVirtualDeviceSession(
                virtualDeviceKey: widget.device!.secretCode);
          }
        },
      ),
    );
  }

  Widget _copyPlayerURL() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
        leading: Icon(
          CustomIcons.copy,
          color: Theme.of(context).secondaryHeaderColor,
        ),
        title: Text(
          locals.copyPlayerURL,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: () {
          Navigator.of(context).pop();

          Clipboard.setData(
            ClipboardData(
              text:
                  '${BoldcastUrls().playerDeviceUrl}${widget.device!.secretCode}',
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(locals.playerURLCopied),
              duration: Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }

  Future<bool> showConformationDialog({
    required String title,
    String? description,
  }) {
    BuildContext context = AppKeys.navigatorKey.currentState!.overlay!.context;
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);
    Completer<bool> completer = Completer<bool>();

    showDialog(
      context: context,
      builder: (context) => Container(
        width: MediaQuery.of(context).size.width,
        child: SimpleDialog(
          contentPadding: _styles.confirmationDialogPadding,
          shape: _styles.confirmationDialogBorder,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(title,
                    style: theme.primaryTextTheme.headlineLarge
                        ?.copyWith(color: Theme.of(context).primaryColor)),
                Padding(
                  padding: _styles.confirmationDialogTitlePadding,
                  child: description != null
                      ? Text(
                          description,
                          textAlign: TextAlign.center,
                          style: theme.primaryTextTheme.titleMedium?.copyWith(
                              color: Theme.of(context).secondaryHeaderColor),
                        )
                      : Container(),
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          side: BorderSide(
                              color: Theme.of(context).primaryColor, width: 1),
                        ),
                        child: Container(
                          child: Text(
                            AppLocalizations.of(context)!.yes.toUpperCase(),
                            style: Theme.of(context)
                                .primaryTextTheme
                                .titleLarge
                                ?.copyWith(
                                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                                    color: Theme.of(context).primaryColor),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          completer.complete(true);
                        },
                      ),
                    ),
                    _styles.divider,
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          shape: _styles.confirmationDialogButtonBorder,
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.no.toUpperCase(),
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleLarge
                              ?.copyWith(
                                  fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                                  color: Theme.of(context)
                                      .scaffoldBackgroundColor),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          completer.complete(false);
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );

    return completer.future;
  }
}
