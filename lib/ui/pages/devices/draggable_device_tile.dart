import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/images.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/ui/pages/devices/draggable_device_tile_style.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_device_dialog_widget.dart';

class DraggableDeviceTile extends StatefulWidget {
  final Device? device;
  final bool disabled;
  final Function(double) onDragEnd;
  final GlobalKey<ScaffoldState> scaffoldKey;

  DraggableDeviceTile({
    required this.device,
    required this.onDragEnd,
    required this.disabled,
    required this.scaffoldKey,
  });

  @override
  _DraggableDeviceTileState createState() =>
      _DraggableDeviceTileState(disabled: disabled);
}

class _DraggableDeviceTileState extends State<DraggableDeviceTile> {
  late bool isPlaying;
  Device? device;
  bool? isLocked;
  bool disabled;
  late bool enableColumnView = false;
  StreamSubscription? devicesStreamSubscription;
  StreamSubscription? permissionsStreamSubscription;
  final DraggableDeviceTileStyles _styles = DraggableDeviceTileStyles();
  WorkspacePermission? _permission;

  _DraggableDeviceTileState({this.disabled = false});

  @override
  void initState() {
    device = widget.device;
    isLocked = device!.isLocked;
    isPlaying = device!.deviceStatus!.id == 2 ? true : false;

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.players];
      if (mounted) setState(() {});
    });

    devicesStreamSubscription = AppModel().devices.devicesStream.listen(
      (List<Device?>? _devices) {
        for (var _device in _devices ?? []) {
          if (device!.id == _device!.id) {
            device = _device;
            break;
          }
        }
        if (mounted) setState(() {});
      },
    );
    super.initState();
  }

  @override
  void dispose() {
    devicesStreamSubscription?.cancel();
    permissionsStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(DraggableDeviceTile oldWidget) {
    device = widget.device;
    disabled = widget.disabled;
    if (mounted) setState(() {});
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    enableColumnView =
        MediaQuery.of(context).size.width < DynamicSize.smallScreenWidth;
    isPlaying = device!.deviceStatus!.id == 2 ? true : false;

    bool isLandcapeMode =
        MediaQuery.of(context).orientation == Orientation.landscape;
    _styles.deviceTileHeight = _styles.deviceTileMinHeight;

    if (isLandcapeMode || enableColumnView)
      _styles.deviceTileHeight = _styles.deviceTileMaxHeight;

    return GestureDetector(
      onTap: _permission?.update ?? false
          ? () {
              if (device != null)
                Navigator.of(context)
                    .push(AppRoutes.editDevice(device: device));
            }
          : null,
      child: Container(
        height: _styles.deviceTileHeight,
        child: LongPressDraggable<Device>(
          axis: Axis.vertical,
          maxSimultaneousDrags: device!.isLocked!
              ? _styles.minSimultaneousDrags
              : _styles.maxSimultaneousDrags,
          data: device,
          child: draggableItem(),
          feedback: !device!.isLocked! ? draggableItem() : Container(),
          childWhenDragging: Container(),
          onDragEnd: (details) => widget.onDragEnd(details.offset.dy),
        ),
      ),
    );
  }

  Widget draggableItem() {
    List<Widget> _children = [
      _menuIcon(),
      _deviceImage(),
      _playButton(),
      _deviceDetails(),
      _lockDevice(),
      _trailingIconButton(),
    ];

    // When needs change layout for small screens.
    if (enableColumnView) {
      _children = [
        Expanded(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _menuIcon(),
                  _deviceImage(),
                  _playButton(),
                  _trailingIconButton(),
                ],
              ),
              Padding(
                padding: _styles.columnViewPaddingHorizontalInDetailsView,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _deviceDetails(),
                    _channelDetails(),
                    _lockDevice(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ];
    }
    // When needs change layout in Landscape orientation.
    else if (MediaQuery.of(context).orientation == Orientation.landscape) {
      _children = [
        _menuIcon(),
        _deviceImage(),
        _playButton(),
        _deviceDetails(),
        Expanded(child: _channelDetails()),
        _lockDevice(),
        _trailingIconButton(),
      ];
    }

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      width: MediaQuery.of(context).size.width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _children,
      ),
    );
  }

  Widget _deviceImage() {
    final DraggableDeviceTileStyles _styles = DraggableDeviceTileStyles();
    return Container(
      margin: _styles.deviceItemIconMarginAll,
      width: _styles.deviceImageSize,
      height: _styles.deviceImageSize,
      decoration: BoxDecoration(
        borderRadius: _styles.deviceImageBorderRadius,
      ),
      child: Image.network(
        '${device!.location}${BoldcastUrls().deviceImage}?time=${device?.modifiedTimestamp}',
        width: _styles.deviceImageSize,
        height: _styles.deviceImageSize,
        fit: BoxFit.fitWidth,
        key: ValueKey(
            '${device!.location}${BoldcastUrls().deviceImage}?time=${device?.modifiedTimestamp}'),
        headers: {'Authorization': ApiHeaders.authorization},
      ),
    );
  }

  Widget _menuIcon() {
    return Container(
      margin: _styles.deviceItemIconMarginAll,
      child: Icon(Icons.menu),
    );
  }

  Widget _lockDevice() {
    final Color buttonBorderColor = Theme.of(context).secondaryHeaderColor;
    final Color buttonColor = Theme.of(context).scaffoldBackgroundColor;
    final Icon lockOpen =
        Icon(Icons.lock_open, color: Theme.of(context).disabledColor);
    final Icon lock =
        Icon(Icons.lock, color: Theme.of(context).scaffoldBackgroundColor);
    return Container(
        height: _styles.outlineButtonsHeight,
        width: _styles.outlineButtonsWidth,
        decoration: BoxDecoration(
            color: isLocked! ? Theme.of(context).primaryColor : buttonColor,
            borderRadius: _styles.deviceSectionButtonBorderRadius),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
                borderRadius: _styles.deviceSectionButtonBorderRadius),
            side: BorderSide(
              width: _styles.deviceSectionButtonBorderWidth,
              color: isLocked!
                  ? Theme.of(context)
                      .primaryColor
                      .withOpacity(AppThemes.OPACITY_MIDDLE)
                  : Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          onPressed: () {
            if (mounted) setState(() => isLocked = !isLocked!);
            AppModel()
                .devices
                .lockDevice(deviceId: device!.id, isLocked: isLocked);
          },
          child: isLocked! ? lock : lockOpen,
        ));
  }

  Widget _playButton() {
    final bool _disabled =
        !(_permission?.update ?? false) || (device?.isLocked ?? false);
    return IconButton(
      disabledColor: Theme.of(context).disabledColor,
      icon: isPlaying
          ? Image.asset(
              AppImages.stopButton,
              color: _disabled ? Theme.of(context).disabledColor : null,
            )
          : Image.asset(
              AppImages.playButton,
              color: _disabled ? Theme.of(context).disabledColor : null,
            ),
      onPressed: !_disabled
          ? () {
              if (mounted) setState(() => isPlaying = !isPlaying);
              AppModel().devices.updateDevice(
                  statusId: !isPlaying ? 1 : 2,
                  deviceId: device!.id,
                  isLocked: device!.isLocked);
            }
          : null,
    );
  }

  Widget _deviceDetails() {
    Widget child = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          '${widget.device?.deviceName}',
          overflow: TextOverflow.ellipsis,
          maxLines: 3,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .primaryTextTheme
              .bodyMedium
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        Text(
          widget.device?.model ?? '',
          // widget.device.positionNumber.toString() + '    ' +  widget.device.id.toString(),
          style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).secondaryHeaderColor),
        )
      ],
    );

    if (!enableColumnView ||
        MediaQuery.of(context).orientation != Orientation.landscape) {
      child = Expanded(child: child);
    }
    return child;
  }

  Widget _channelDetails() {
    String? playlistName = AppLocalizations.of(context)!.noChannel;
    for (var _playlist
        in AppModel().playlist.playlistsStream.value ?? []) {
      if (widget.device?.playlist?.id != null &&
          _playlist?.id == widget.device?.playlist?.id) {
        playlistName = _playlist.playlistName;
        break;
      }
    }
    if (playlistName == null) return Container();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          AppLocalizations.of(context)!.currentChannel,
          style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).secondaryHeaderColor),
        ),
        Text(
          playlistName,
          style: Theme.of(context)
              .primaryTextTheme
              .bodyMedium
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        )
      ],
    );
  }

  Widget _trailingIconButton() {
    return IconButton(
      alignment: Alignment.centerRight,
      icon: Icon(Icons.more_vert),
      onPressed: () {
        if (device != null)
          Dialogs().showMainDialog(
            content:
                EditDevice(device: device, scaffoldKey: widget.scaffoldKey),
          );
      },
    );
  }
}
