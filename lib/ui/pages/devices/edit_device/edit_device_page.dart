import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/model/timeline_report.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/assign_schedule/assign_schedule.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/base/images.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_device_group_styles.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_individual_device/edit_individual_device.dart';
import 'package:boldcast_v3/ui/pages/schedules/calendar_view/calendar_view.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';

class EditDevicePage extends StatefulWidget {
  final Device? device;

  const EditDevicePage({required this.device});

  @override
  _EditDevicePageState createState() => _EditDevicePageState(device: device);
}

class _EditDevicePageState extends State<EditDevicePage> {
  _EditDevicePageState({required this.device});

  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  Device? device;
  late bool isPlaying;
  bool isLoading = false;
  bool isLocked = true;
  List<DropdownMenuItem<int>> playlistDropdownMenu = [];
  int? selectedPlaylistDropdown;
  Icon lockOpen = Icon(Icons.lock_open);
  Icon lock = Icon(Icons.lock);
  final TextEditingController nameController = TextEditingController();
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  Timer? timer;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  TimelineReport? report;
  List<Playlist?> playlists = [];
  List<int?> locations = [];
  final FocusNode _nameFieldFocusNode = FocusNode();
  WorkspacePermission? _permission;
  final EditDeviceGroupStyles _styles = EditDeviceGroupStyles();

  @override
  void initState() {
    device = widget.device;

    isPlaying = device?.deviceStatus?.id == 2 ? true : false;

    if (device?.playlist?.id != null) {
      selectedPlaylistDropdown = device?.playlist?.id as int?;
    }

    locations = List.generate(widget.device?.assignedSchedules?.length ?? 0,
        (int index) => widget.device?.assignedSchedules![index].id as int?);

    initializeListeners();
    getDevices();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    isLocked = device?.isLocked ?? true;
    isPlaying = device?.deviceStatus!.id == 2 ? true : false;
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: DrawerMenu(),
        endDrawer: EndDrawer(),
        appBar: PreferredSize(
          preferredSize:
              Size(MediaQuery.of(context).size.width, _styles.topBarHeight),
          child: TopBar(),
        ),
        body: Stack(
          children: [
            body(),
            if (isLoading) Dialogs().showLoading(),
          ],
        ),
      ),
    );
  }

  Widget body() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          backToDevicesButton(),
          deviceWidget(),
          nameSection(),
          playlistDropdown(),
          buttonsSection(),
          Divider(color: Theme.of(context).scaffoldBackgroundColor),
          CalendarView(
            report: report,
            device: device,
            onTap: (_) {},
            height: MediaQuery.of(context).size.height *
                _styles.calendarViewHeightFactor,
          )
        ],
      ),
    );
  }

  Widget buttonsSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: <Widget>[
        preview(),
        _assignScheduleButton(),
      ],
    );
  }

  Widget backToDevicesButton() {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          if ((AppModel().ui.routes.length) > 1 &&
              AppModel().ui.routes[AppModel().ui.routes.length - 2] ==
                  AppRoutes.players) {
            Navigator.of(context).pop();
          } else {
            Navigator.of(context).pushNamed(AppRoutes.players);
          }
        },
        child: Padding(
          padding: _styles.backToDevicesBottonPaddingHorizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.arrow_back_ios,
                  size: _styles.backToDevicesBottonIconSize),
              Text(locals.backToPlayers)
            ],
          ),
        ),
      ),
    );
  }

  Widget _assignScheduleButton() {
    return Padding(
      padding: _styles.assignScheduleButtonPaddingHorizontal,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.previewButtonBorderRadius,
          ),
          side: BorderSide(
            color: Theme.of(context).primaryColorLight,
            width: _styles.previewButtonBorderWidth,
          ),
          backgroundColor: Theme.of(context).primaryColorDark,
        ),
        onPressed: () {
          Dialogs().showMainDialog(
            expandedByHeight: false,
            content: AssignSchedule(device: widget.device),
          );
        },
        child: Text(
          AppLocalizations.of(context)!.assignSchedule.toUpperCase(),
          textAlign: TextAlign.center,
          style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).primaryColorLight) ?? TextStyle(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).primaryColorLight),
        ),
      ),
    );
  }

  Widget nameSection() {
    return Row(
      children: [
        Expanded(child: nameTextField()),
        editChannelButton(),
      ],
    );
  }

  Widget editChannelButton() {
    return Padding(
      padding: _styles.editChannelPaddingHorizontal,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.editChannelButtonBorderRadius,
          ),
          side: BorderSide(
            color: Theme.of(context).primaryColor,
            width: _styles.editChannelButtonBorderWidth,
          ),
          backgroundColor: Theme.of(context).primaryColorDark,
        ),
        onPressed: () async {
          Playlist? _selectedPlaylist;
          for (Playlist? _playlist
              in AppModel().playlist.playlistsStream.value ??
                  []) {
            if (_playlist!.id == selectedPlaylistDropdown) {
              _selectedPlaylist = _playlist;
              break;
            }
          }

          if (_selectedPlaylist != null) {
            AppModel().ui.changePage(newPage: AppRoutes.playlists);
            await Navigator.of(context).push(
              AppRoutes.editPlaylist(playlist: _selectedPlaylist),
            );
            AppModel()
                .ui
                .changePage(remove: true, currentPage: AppRoutes.playlists);
          }
        },
        child: Text(
          AppLocalizations.of(context)!.editChannel.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).primaryColor,
              ) ?? TextStyle(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).primaryColor,
              ),
        ),
      ),
    );
  }

  Widget preview() {
    Playlist? playlist;
    for (Playlist? _playlist
        in AppModel().playlist.playlistsStream.value ?? []) {
      if (device?.playlist?.id != null &&
          _playlist?.id == device?.playlist?.id) {
        playlist = _playlist;
        break;
      }
    }
    return Padding(
      padding: _styles.previewButtonPaddingHorizontal,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.previewButtonBorderRadius,
          ),
          side: BorderSide(
            color: Theme.of(context).primaryColor,
            width: _styles.previewButtonBorderWidth,
          ),
          backgroundColor: Theme.of(context).primaryColorDark,
        ),
        onPressed: playlist?.urlPlayerKey != null
            ? () async {
                setState(() {
                  isLoading = true;
                });
                UsersResponse<String> data = await AppModel().auth.getToken();
                String url =
                    '${BoldcastUrls().playerUrl}${playlist!.urlPlayerKey}';
                if (data.error?.message == null &&
                    (data.response?.trim().isNotEmpty ?? false)) {
                  url += '?token=${data.response}';
                }
                setState(() {
                  isLoading = false;
                });
                await launch(
                  url,
                  headers: {"Authorization": ApiHeaders.authorization},
                  forceSafariVC: false,
                  forceWebView: false,
                );
              }
            : null,
        child: Text(
          AppLocalizations.of(context)!.previewChannel.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: playlist?.urlPlayerKey != null
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).primaryColor.withOpacity(
                          AppThemes.OPACITY_MIDDLE,
                        ),
              ),
        ),
      ),
    );
  }

  Widget deviceWidget() {
    return Card(
      elevation: _styles.cardElevation,
      child: Padding(
        padding: _styles.cardPadding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _deviceImage(),
            _playButton(),
            _deviceDetails(),
            _lockDevice(),
            _trailingIconButton()
          ],
        ),
      ),
    );
  }

  Widget _deviceImage() {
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
              isPlaying = !isPlaying;
              if (mounted) setState(() {});
              AppModel().devices.updateDevice(
                    statusId: !isPlaying ? 1 : 2,
                    deviceId: device?.id,
                  );
            }
          : null,
    );
  }

  Widget _deviceDetails() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            device?.deviceName ?? '',
            style: Theme.of(context)
                .primaryTextTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          Text(
            device?.model ?? '',
            style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).secondaryHeaderColor) ?? TextStyle(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).secondaryHeaderColor),
          )
        ],
      ),
    );
  }

  Widget _lockDevice() {
    Color buttonBorderColor = Theme.of(context).secondaryHeaderColor;
    Color buttonColor = Theme.of(context).scaffoldBackgroundColor;
    Icon lockOpen =
        Icon(Icons.lock_open, color: Theme.of(context).disabledColor);
    Icon lock =
        Icon(Icons.lock, color: Theme.of(context).scaffoldBackgroundColor);
    return Container(
        height: _styles.outlineButtonsHeight,
        width: _styles.outlineButtonsWidth,
        decoration: BoxDecoration(
            color: isLocked ? Theme.of(context).primaryColor : buttonColor,
            borderRadius: _styles.deviceSectionButtonBorderRadius),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: _styles.deviceSectionButtonBorderRadius,
            ),
            side: BorderSide(
              width: _styles.deviceSectionButtonBorderWidth,
              color: isLocked
                  ? Theme.of(context)
                      .primaryColor
                      .withOpacity(AppThemes.OPACITY_MIDDLE)
                  : Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          onPressed: () {
            isLocked = !isLocked;
            if (mounted) setState(() {});

            AppModel()
                .devices
                .lockDevice(deviceId: device?.id, isLocked: isLocked);
          },
          child: isLocked ? lock : lockOpen,
        ));
  }

  Widget _trailingIconButton() {
    return IconButton(
      alignment: Alignment.centerRight,
      icon: Icon(Icons.more_vert),
      onPressed: () {
        Dialogs().showMainDialog(
          content: EditIndividualDevice(
            isLoading: (bool value) {},
            deleted: () => Future.delayed(
              Duration(milliseconds: 700),
              () => Navigator.of(context).pop(),
            ),
            device: device,
            scaffoldKey: _scaffoldKey,
            nameChanged: (String _name) {
              nameController.text = _name;
              if (mounted) setState(() {});
            },
          ),
        );
      },
    );
  }

  Widget playlistDropdown() {
    Widget disabledWidget = Container();
    if ((AppModel().playlist.playlistsStream.value ?? [])
        .isNotEmpty) {
      List<int?> playlistIdentifiers = [];
      for (var item
          in AppModel().playlist.playlistsStream.value ?? []) {
        playlistIdentifiers.add(item!.id);
        if (selectedPlaylistDropdown == item.id) {
          disabledWidget = Text(
            item.playlistName!,
            style: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).disabledColor),
          );
        }
      }

      if (!playlistIdentifiers.contains(selectedPlaylistDropdown))
        selectedPlaylistDropdown = null;

      playlistDropdownMenu = AppModel().ui.generatePlaylistDropdownItems(
            playlist:
                AppModel().playlist.playlistsStream.value ?? [],
          );
    }

    return Container(
      margin: _styles.dropdownMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.defaultChannel,
            style: Theme.of(context).primaryTextTheme.bodySmall,
          ),
          DropdownButton(
            value: selectedPlaylistDropdown,
            items: playlistDropdownMenu,
            disabledHint: disabledWidget,
            style: !(device?.isLocked ?? false)
                ? Theme.of(context)
                    .primaryTextTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).secondaryHeaderColor)
                : Theme.of(context)
                    .primaryTextTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).disabledColor),
            underline: Container(
              height: _styles.dropdownUnderlineHeight,
              color: Theme.of(context).colorScheme.secondary,
            ),
            isExpanded: true,
            onChanged: !(device?.isLocked ?? true)
                ? (dynamic _data) {
                    selectedPlaylistDropdown = _data;
                    if (mounted) setState(() {});
                    Playlist? playlist;
                    for (var _playlist in AppModel()
                            .playlist
                            .playlistsStream
                            .value ??
                        []) {
                      if (_playlist!.id == selectedPlaylistDropdown) {
                        playlist = _playlist;
                        break;
                      }
                    }

                    // webViewController?.loadUrl(
                    //     '${BoldcastUrls().playerUrl}${playlist.urlPlayerKey}');
                    if (timer != null) timer!.cancel();

                    timer = Timer(Duration(seconds: 1), () {
                      AppModel()
                          .devices
                          .updateDevice(
                            deviceId: widget.device?.id,
                            playlistId: selectedPlaylistDropdown,
                          )
                          .then((value) => AppModel()
                              .reports
                              .getDeviceTimeline(device: device));

                      FocusScope.of(context).requestFocus(FocusNode());
                      timer?.cancel();
                    });
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget nameTextField() {
    return Container(
      margin: _styles.textFieldsMargin,
      child: Form(
        key: _formKey,
        child: TextFormField(
          enabled: !(device?.isLocked ?? true),
          validator: (_) =>
              nameController.text.isEmpty ? locals.playerNameCantBeEmpty : null,
          controller: nameController,
          focusNode: _nameFieldFocusNode,
          decoration: InputDecoration(
            labelText: locals.name,
            labelStyle: Theme.of(context).primaryTextTheme.bodySmall,
          ),
        ),
      ),
    );
  }

  StreamSubscription? playlistStreamSubscription;
  StreamSubscription? devicesStreamSubscription;
  StreamSubscription? devicesGroupsSubscription;
  StreamSubscription? permissionsStreamSubscription;
  StreamSubscription? schedulesStreamSubscription;

  @override
  void dispose() {
    devicesGroupsSubscription?.cancel();
    devicesStreamSubscription?.cancel();
    playlistStreamSubscription?.cancel();
    schedulesStreamSubscription?.cancel();
    permissionsStreamSubscription?.cancel();
    nameController.removeListener(nameTextFieldListener);
    super.dispose();
  }

  void initializeListeners() {
    nameController.text = device?.deviceName ?? '';
    nameController.addListener(nameTextFieldListener);

    playlistStreamSubscription =
        AppModel().playlist.playlistsStream.listen((List<Playlist?>? _) {
      if (mounted) setState(() => playlists = _ ?? []);
    });

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.players];
      if (mounted) setState(() {});
    });

    devicesStreamSubscription = AppModel().devices.devicesStream.listen(
      (_devices) {
        if (mounted) {
          for (Device? _device in _devices ?? []) {
            if (_device?.id != null && device?.id == _device?.id) {
              device = _device;
              selectedPlaylistDropdown = device?.playlist?.id as int?;
              if (!_nameFieldFocusNode.hasFocus) {
                nameController.text = device?.deviceName ?? '';
              }
              if (mounted) setState(() {});
              break;
            }
          }
        }
      },
    );

    devicesGroupsSubscription =
        AppModel().reports.deviceTimelineReportsStream.listen((_) {
      if (mounted && device?.id != null)
        setState(() => report = _[device!.id!]);
    });

    // schedulesStreamSubscription =
    //     AppModel().schedules.schedulesStream.listen((_schedules) {
    //   _scheduledPlaylists = [];
    //   for (var _schedule in _schedules ?? []) {
    //     if (locations.contains(_schedule?.id) && mounted) {
    //       setState(() {
    //         _scheduledPlaylists.addAll(_schedule!.scheduledPlaylists!);
    //       });
    //     }
    //   }
    // });
  }

  void nameTextFieldListener() {
    if (timer != null) timer!.cancel();

    timer = Timer(Duration(seconds: 1), () {
      if (nameController.text.isNotEmpty) {
        AppModel().devices.updateDevice(
              deviceId: widget.device?.id,
              deviceName: nameController.text,
              updateStream: false,
            );
      }
      FocusScope.of(context).requestFocus(FocusNode());

      timer!.cancel();
    });
  }

  Future<void> getDevices() async {
    if (mounted) setState(() => isLoading = true);
    SharedPreferences sharedPreference = await SharedPreferences.getInstance();
    int? workspaceId =
        sharedPreference.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    await AppModel()
        .devices
        .getDevicesByWorkspaceId(workspaceId: workspaceId.toString());

    if (device?.id != null)
      report = await AppModel().reports.getDeviceTimeline(device: device);

    AppModel().devicesGroups.getDevicesGroupsByWorkspaceId();
    if (mounted) setState(() => isLoading = false);
  }
}
