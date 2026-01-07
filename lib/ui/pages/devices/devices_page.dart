import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/billing/billing_info.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/web_player.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:boldcast_v3/ui/widgets/permission/permissionMessage.dart';
import 'package:boldcast_v3/ui/widgets/badges.dart';
import 'package:boldcast_v3/ui/pages/devices/draggable_device_tile.dart';
import 'package:boldcast_v3/ui/pages/devices/draggable_device_tile_style.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/register_device.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/register_virtual_device.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/model/device_group.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/widgets/expansion_tile.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/devices/devices_page_styles.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_device_group.dart';

class DevicesPage extends StatefulWidget {
  final int? deviceGroupId;

  const DevicesPage({this.deviceGroupId});

  @override
  _DevicesPageState createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage>
    with TickerProviderStateMixin {
  bool accepted = false;
  List<Device?> devices = [];
  List<DeviceGroup?> deviceGroups = [];
  bool expandedTiles = true;
  bool isLoading = false;
  Map<int?, bool?> groupsExpansionState = {};

  List<Map<String, int?>> orderedDeviceGroups = [];
  List<Map<String, int?>> orderedDevices = [];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<GlobalKey> _deviceGroupsKeys = [];
  List<GlobalKey> get getDevicesKeys => _deviceGroupsKeys;
  WorkspacePermission? _permission;

  BillingInfo? _billingInfo;
  StreamSubscription? _billingInfoStream;
  final DevicePageStyles _styles = DevicePageStyles();
  final DraggableDeviceTileStyles _tileStyles = DraggableDeviceTileStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: DrawerMenu(),
      floatingActionButton: fab(),
      endDrawer: EndDrawer(),
      appBar: PreferredSize(
        preferredSize: Size(
          MediaQuery.of(context).size.width,
          _styles.appbarPreferredSize +
              _styles.expandAndCollapseButtonsHeight +
              4,
        ),
        child: Column(
          children: [
            topBar(),
            expandAndCollapseButtons(),
          ],
        ),
      ),
      body: Stack(
        children: <Widget>[
          if (!(_permission?.read ?? false)) PermissionMessage(),
          if (_permission?.read ?? false) body(),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  Widget body() {
    String _title = locals.itLooksLikeYouDontHaveAnyItemsInYourWorkspaces;
    _title = _title.replaceFirst('%%%', locals.players);
    String _subTitle = locals.wantSomeHelpSettingUpYourFirstItem;
    _subTitle = _subTitle.replaceFirst(
        '%%%', locals.players.substring(0, locals.players.length - 1));
    return deviceGroups.isNotEmpty
        ? ReorderableListView(
            padding: EdgeInsets.zero,
            onReorder: _onReorder,
            children: List.generate(
              deviceGroups.length,
              (expansionTileIndex) => deviceGroupExpansionTile(
                deviceGroup: deviceGroups[expansionTileIndex]!,
                expansionTileIndex: expansionTileIndex,
              ),
            ),
          )
        : NoItems(
            title: _title,
            subtitle: _subTitle,
          );
  }

  Widget topBar() {
    return TopBar(
      child: TextField(
        style: Theme.of(context)
            .primaryTextTheme
            .bodySmall
            ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: locals.searchPlayers,
            hintStyle: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
            prefixIcon: Icon(Icons.search, color: Colors.white)),
        controller: _searchController,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget fab() {
    return AddButton(
      onPressed: (_permission?.create ?? false)
          ? () {
              Dialogs().showMainDialog(
                expandedByHeight: false,
                content: createPlayer(),
              );
            }
          : null,
    );
  }

  Widget createPlayer() {
    Text title = Text(
      locals.newPlayer,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_EXTRA_BOLD,
          ),
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [title]..add(
            Column(
                children: List.generate(3, (index) => createPlayerItem(index))),
          ),
      ),
    );
  }

  Widget createPlayerItem(int type) {
    String _title = '';
    String _description = '';
    String _image = '';
    bool needsEnable = true;

    if (type == 2) {
      needsEnable = (_billingInfo?.subscription?.id == 3 ||
          _billingInfo?.subscription?.id == 4);
    }

    Function _onTap = () {};
    switch (type) {
      case 0:
        _title = locals.physicalPlayer;
        _description = locals.forFireTVAndroidAndOtherPhysicalDevices;
        _image = AppImages.physicalPlayer;
        _onTap = () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(content: RegisterDevice());
        };
        break;
      case 1:
        _title = locals.virtualPlayer;
        _description = locals.forWindowsAndMacDesktop;
        _image = AppImages.virtualPlayer;
        _onTap = () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(content: RegisterVirtualDevice());
        };
        break;
      case 2:
        _title = locals.webPlayer;
        _description = locals.forWebsitesIntranetsAndWebPages;
        _image = AppImages.webPlayer;
        _onTap = () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(content: WebPlayer());
        };
        break;
    }

    return Padding(
      padding: _styles.createPlayerItemPadding,
      child: Stack(children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    width: _styles.createPlayerItemBorderWidth,
                    color: Theme.of(context)
                        .disabledColor
                        .withOpacity(AppThemes.OPACITY_LOW),
                  ),
                  shape: _styles.createPlayerItemShape,
                ),
                onPressed: needsEnable ? _onTap as void Function()? : null,
                child: Opacity(
                  opacity: needsEnable ? 1 : AppThemes.OPACITY_MIDDLE,
                  child: Container(
                    alignment: Alignment.center,
                    padding: _styles.createPlayerItemImagePadding,
                    decoration: BoxDecoration(
                      borderRadius: _styles.createPlayerItemBorderRadius,
                      color: needsEnable
                          ? Colors.transparent
                          : Theme.of(context)
                              .disabledColor
                              .withOpacity(AppThemes.OPACITY_MIDDLE),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          _title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleLarge
                              ?.copyWith(
                                color: Theme.of(context).secondaryHeaderColor,
                                fontWeight: AppThemes.FONTWEIGHT_BOLD,
                              ),
                        ),
                        Container(
                          margin: _styles.createPlayerItemImagePadding,
                          child: Image.asset(
                            _image,
                            height: DynamicSize.size(
                              screenWidth: MediaQuery.of(context).size.width,
                              size: _styles.createPlayerImageSize,
                            ),
                            width: DynamicSize.size(
                              screenWidth: MediaQuery.of(context).size.width,
                              size: _styles.createPlayerImageSize,
                            ),
                            alignment: Alignment.center,
                          ),
                        ),
                        Text(
                          _description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleLarge
                              ?.copyWith(
                                color: Theme.of(context).secondaryHeaderColor,
                                fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (!needsEnable) const StarBadge(),
      ]),
    );
  }

  void findObject({
    required double position,
    required Location device,
    required int expansionTileIndex,
    required Device selectedDevice,
  }) async {
    // When position is negative or device is locked, break function.
    if (selectedDevice.isLocked! || position.isNegative) return;

    // Get each device key.
    for (GlobalKey _key in getDevicesKeys) {
      // final List<GlobalKey> keys = getDevicesKeys;
      // Get selected group index.
      int _targetExpansionTileIndex = getDevicesKeys.indexOf(_key);

      // Get each key's box.
      final RenderBox? box =
          _key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) return;

      // get each group global size.
      final Offset offset = box.localToGlobal(Offset.zero);

      // Compare and change initial index.
      if (offset.dy <= position + (_tileStyles.deviceTileHeight / 2) &&
          box.size.height + offset.dy >= position) {
        int intialIndex = 0;
        intialIndex =
            ((position - offset.dy) / _tileStyles.deviceTileHeight).floor();
        if (intialIndex.isNegative) intialIndex = 0;
        if (deviceGroups[_targetExpansionTileIndex]!.devices.length <
            intialIndex) {
          if (deviceGroups[_targetExpansionTileIndex]!.devices.length > 0) {
            intialIndex =
                deviceGroups[_targetExpansionTileIndex]!.devices.length - 1;
          } else if (deviceGroups[_targetExpansionTileIndex]!.devices.length ==
              0) {
            intialIndex = 0;
          }
        }

        // Remove selected group.
        deviceGroups[expansionTileIndex]!
            .devices
            .removeWhere((_) => _?.id == selectedDevice.id);

        // Insert selected group dragged position.
        if (intialIndex <
            deviceGroups[_targetExpansionTileIndex]!.devices.length) {
          deviceGroups[_targetExpansionTileIndex]!.devices.insert(
                intialIndex,
                selectedDevice.getLocation(),
              );
        } else if (intialIndex >=
            deviceGroups[_targetExpansionTileIndex]!.devices.length) {
          deviceGroups[_targetExpansionTileIndex]!.devices.insert(
                deviceGroups[_targetExpansionTileIndex]!.devices.length,
                selectedDevice.getLocation(),
              );
        }

        // Change ordersing.
        orderedDevices = [];

        // Iterate and change devices and groups ordering≥
        for (int deviceGroupIndex = 0;
            deviceGroupIndex < deviceGroups.length;
            deviceGroupIndex++) {
          for (int deviceIndex = 0;
              deviceIndex < deviceGroups[deviceGroupIndex]!.devices.length;
              deviceIndex++) {
            for (Device? _device in devices) {
              if (_device!.id ==
                  deviceGroups[deviceGroupIndex]!.devices[deviceIndex]!.id) {
                int index = devices.indexOf(_device);
                orderedDevices.add({
                  "id": deviceGroups[deviceGroupIndex]!.devices[deviceIndex]!.id
                      as int,
                  "positionNumber": deviceIndex + 1,
                });
                devices[index] = _device?.copyWith(
                  positionNumber: deviceIndex,
                  deviceGroup:
                      deviceGroups[_targetExpansionTileIndex]!.getLocation(),
                );
                break;
              }
            }
          }
        }

        if (mounted) setState(() {});

        // Update Device group and ordering.
        await AppModel().devices.updateDeviceGroup(
            deviceId: device.id as int?,
            groupId: deviceGroups[_targetExpansionTileIndex]!.id,
            updateStream: false,
            isLocked: selectedDevice.isLocked!);

        AppModel().devices.reorderDevices(reorderedData: orderedDevices);

        break;
      }
    }
  }

  Widget deviceGroupExpansionTile({
    required DeviceGroup deviceGroup,
    required int expansionTileIndex,
  }) {
    Key key = ValueKey(
        '$expansionTileIndex ${deviceGroup.id}${deviceGroup.location}');
    groupsExpansionState[deviceGroup.id] ??= false;

    if (getDevicesKeys != null) {
      if (getDevicesKeys.length > expansionTileIndex &&
          groupsExpansionState.length > expansionTileIndex) {
        key = getDevicesKeys[expansionTileIndex];
      }
    }

    List<Device?> _devices = [];
    List<int?> locations = List.generate(deviceGroup.devices.length,
        (int index) => deviceGroup.devices[index]?.id as int?);

    for (Device? item in devices) {
      if (locations.contains(item!.id)) _devices.add(item);
    }

    _devices.sort((a, b) => a!.positionNumber!.compareTo(b!.positionNumber!));

    List<Location> _locations = _devices.map((_) => _!.getLocation()).toList();
    deviceGroups[expansionTileIndex]!.devices = _locations;

    return Container(
      key: key,
      margin: EdgeInsets.only(top: _styles.expansionTileMargin),
      child: CustomExpansionTile(
        onExpansionChanged: (val) {
          groupsExpansionState[deviceGroup.id] = val;
        },
        initiallyExpanded: groupsExpansionState[deviceGroup.id]!,
        leading: Icon(Icons.menu),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    ' ${deviceGroup.groupName}',
                    style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor) ?? TextStyle(
                        color: Theme.of(context).secondaryHeaderColor),
                  ),
                  Text(
                    '${AppLocalizations.of(context)!.players}: ${deviceGroup.devices.length}',
                    style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).secondaryHeaderColor) ?? TextStyle(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).secondaryHeaderColor),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IconButton(
                icon: Icon(Icons.more_vert),
                onPressed: () {
                  Dialogs().showMainDialog(
                    content: EditDeviceGroup(
                      deviceGroup: deviceGroups[expansionTileIndex],
                      isLoading: (bool value) {
                        if (mounted) setState(() => isLoading = value);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        children: List.generate(
          _devices.length,
          (index) {
            final GlobalKey _tileKey = GlobalKey();
            if (_devices[index] == null) return Container();

            return Column(
              children: <Widget>[
                Container(
                  key: _tileKey,
                  child: DraggableDeviceTile(
                    scaffoldKey: _scaffoldKey,
                    device: _devices[index],
                    disabled: _searchController.text.isEmpty ||
                        deviceGroup.devices[index] != null ||
                        _devices[index] != null,
                    onDragEnd: (double position) async {
                      if (_searchController.text.isEmpty &&
                          deviceGroup.devices[index] != null &&
                          _devices[index] != null &&
                          index >= 0) {
                        // Get current tile box info.
                        final RenderBox box = _tileKey.currentContext!
                            .findRenderObject() as RenderBox;

                        // Get current box Global size.
                        double devicePositon =
                            box.localToGlobal(Offset.zero).dy;

                        // Get size difference.
                        double _difference =
                            (devicePositon - position).toDouble();

                        if (_difference.isNegative) _difference *= -1;

                        if (_difference > _tileStyles.deviceTileHeight / 2) {
                          findObject(
                            device: deviceGroup.devices[index]!,
                            position: position,
                            expansionTileIndex: expansionTileIndex,
                            selectedDevice: _devices[index]!,
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget expandAndCollapseButtons({int? index}) {
    String text = locals.collapseAll;
    if (!expandedTiles) text = locals.expandAll;

    return Container(
      margin: EdgeInsets.only(top: _styles.expandAndCollapseButtonsTopMargin),
      height: _styles.expandAndCollapseButtonsHeight,
      child: MaterialButton(
        onPressed: () {
          animation.isCompleted
              ? animationController.reverse()
              : animationController.forward();
          expandedTiles = !expandedTiles;
          for (var _deviceGroup in AppModel()
                  .devicesGroups
                  .devicesGroupsStream
                  .value ??
              []) {
            groupsExpansionState[_deviceGroup!.id] = expandedTiles;
          }
          if (mounted) setState(() {});
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: _styles.expandAndCollapseIconHorizontalPadding),
              child: AnimatedBuilder(
                animation: animationController,
                builder: (context, child) => Transform.rotate(
                  angle: animation.value,
                  child: Icon(
                    CustomIcons.collapse,
                    color: Theme.of(context).colorScheme.secondary,
                    size: _styles.expandAndCollapseIconSize,
                  ),
                ),
              ),
            ),
            Text(text, style: Theme.of(context).primaryTextTheme.headlineLarge),
          ],
        ),
      ),
    );
  }

  void _searchFieldHandler() {
    if (mounted) {
      final String _query = _searchController.text.trim().toLowerCase();

      if (_query.isEmpty) return;

      final List<DeviceGroup?> _allGroups =
          AppModel().devicesGroups.devicesGroupsStream.value ??
              [];
      final List<Device?> _allDevices =
          AppModel().devices.devicesStream.value ?? [];

      if (_query.isEmpty) {
        deviceGroups = _allGroups;
        devices = _allDevices;
      } else if (_query.isNotEmpty) {
        List<DeviceGroup?> _deviceGroup = [];
        List<Device?> _devices = [];

        for (DeviceGroup? group in _allGroups) {
          bool hasMatchWithDeviceGroupName =
              group!.groupName!.toLowerCase().contains(_query) ||
                  _query.contains(group.groupName!.toLowerCase());
          if (hasMatchWithDeviceGroupName) {
            _deviceGroup.add(group);

            final List<int?> identifiers = List.generate(group.devices.length,
                (index) => group.devices[index]?.id as int?);

            _allDevices.forEach((device) {
              if (identifiers.contains(device!.id) &&
                  _devices.contains(device)) {
                _devices.add(device);
              }
            });
          }
        }

        for (Device? item in _allDevices) {
          bool hasMatchingWithDeviceName =
              item!.deviceName!.toLowerCase().contains(_query);
          final List<int?> identifiers = List.generate(
              _deviceGroup.length, (index) => _deviceGroup[index]!.id);
          if (hasMatchingWithDeviceName) {
            if (!_devices.contains(item)) _devices.add(item);

            for (var _group in _allGroups) {
              if (_group!.id == item.deviceGroup!.id &&
                  !identifiers.contains(_group.id)) {
                _deviceGroup.add(_group);

                break;
              }
            }
          }
        }
        deviceGroups = _deviceGroup;
        devices = _devices;
      }
      if (mounted) setState(() {});
    }
  }

  Future<void> getData() async {
    if (mounted) setState(() => isLoading = true);

    await Future.wait([
      AppModel()
          .devicesGroups
          .getDevicesGroupsByWorkspaceId(generateKeys: true),
      AppModel().devices.getDevicesByWorkspaceId(),
      AppModel().playlist.getPlaylistsByWorkspaceId(),
    ]);

    for (var _deviceGroup
        in AppModel().devicesGroups.devicesGroupsStream.value ??
            []) {
      if (!groupsExpansionState.keys.contains(_deviceGroup.id)) {
        groupsExpansionState[_deviceGroup.id] = false;
      }
    }

    if (mounted) setState(() => isLoading = false);
  }

  void _onReorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;

    // Selected device group.
    DeviceGroup? deviceGroup = deviceGroups[oldIndex];

    // Remove at old index.
    deviceGroups.removeAt(oldIndex);

    // Insert at new index.
    deviceGroups.insert(newIndex, deviceGroup);

    // Emptying order numbers.
    orderedDeviceGroups = [];

    deviceGroups.forEach((_deviceGroup) {
      // Get index.
      int index = deviceGroups.indexOf(_deviceGroup);
      // Added reordered schedule into reorder object.
      orderedDeviceGroups
          .add({"id": _deviceGroup!.id, "positionNumber": index});
    });

    // Reorder device groups
    AppModel()
        .devicesGroups
        .reorderDeviceGroup(reorderedData: orderedDeviceGroups);
    if (mounted) setState(() {});
  }

  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  late Animation<double> animation;
  final Animatable<double> curveAnimation = CurveTween(curve: Curves.linear);
  late AnimationController animationController;
  final Animatable<double> angleAnimation = Tween<double>(begin: 0.0, end: pi);
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription? deviceStreamSubscription;
  StreamSubscription? devicesGroupsStreamSubscription;
  StreamSubscription? permissionsStreamSubscription;

  void init() {
    _billingInfoStream = AppModel().accounts.billingInfoStream.listen((_) {
      if (mounted) setState(() => _billingInfo = _);
    });

    devicesGroupsStreamSubscription =
        AppModel().devicesGroups.devicesGroupsStream.listen((_groups) {
      deviceGroups = _groups;
      _deviceGroupsKeys = [];
      for (var _deviceGroup
          in AppModel().devicesGroups.devicesGroupsStream.value ??
              []) {
        _deviceGroupsKeys.add(GlobalKey());
        if (!groupsExpansionState.keys.contains(_deviceGroup!.id)) {
          groupsExpansionState[_deviceGroup.id] = true;
        }
      }
      _searchFieldHandler();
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

    AppModel().ui.changePage(newPage: AppRoutes.players);

    getData();

    deviceStreamSubscription = AppModel().devices.devicesStream.listen((_) {
      if (mounted)
        setState(() {
          devices = _ ?? [];
          _searchFieldHandler();
        });
    });

    _searchController.addListener(_searchFieldHandler);

    // Initial animation controller.
    animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );

    // Combine animation objects.
    animation = animationController.drive(angleAnimation.chain(curveAnimation));
  }

  @override
  void dispose() {
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.players);
    _searchController.removeListener(_searchFieldHandler);
    _searchController.clear();
    deviceStreamSubscription?.cancel();
    permissionsStreamSubscription?.cancel();
    _billingInfoStream?.cancel();
    devicesGroupsStreamSubscription?.cancel();
    super.dispose();
  }
}
