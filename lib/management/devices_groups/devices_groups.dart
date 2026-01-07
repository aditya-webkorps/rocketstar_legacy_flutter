import 'dart:async';

import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/device_group.dart';
import 'package:boldcast_v3/model/device_status.dart';

/// Contains actions specific for `DevicesGroups`.
/// `DevicesGroups` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class DevicesGroups {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();
  final BehaviorSubject<List<DeviceGroup?>> devicesGroupsStream =
      BehaviorSubject<List<DeviceGroup?>>();

  Future<List<DeviceGroup?>> getDevicesGroupsByWorkspaceId({
    String? workspaceId,
    bool generateKeys = false,
    bool checkPositionNumbers = false,
  }) async {
    // Devices.
    List<DeviceGroup?> devicesGroups = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (workspaceId == null && currentWorkspaceId == null) return devicesGroups;
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get devices bu workspace id.
      UsersResponse<List> response = await _api.devicesGroups
          .getDevicesGroupsByWorkspaceId(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((_deviceGroup) {
          // Object convert to DeviceGroup model.
          DeviceGroup deviceGroup = DeviceGroup.fromMap(_deviceGroup);

          // Each device add to devices.
          devicesGroups.add(deviceGroup);
        });
        if (currentWorkspaceId.toString() == workspaceId) {
          List<DeviceGroup?> sortedData = devicesGroups
            ..sort(
              (deviceGroup1, deviceGroup2) {
                return deviceGroup1!.positionNumber!
                    .compareTo(deviceGroup2!.positionNumber!);
              },
            );
          devicesGroupsStream.sink.add(sortedData);
        }
      }
    } else {
      // Show message.
      Dialogs().showMessage(title: AppLocalizations().pleaserSelectWorkspace);
    }

    return devicesGroups;
  }

  Future<void> createDeviceGroup({
    required String groupName,
    int? deviceGroupId,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    // If stored workspace Id is exists
    if (currentWorkspaceId != null) {
      UsersResponse<Map> response = await _api.devicesGroups.createDeviceGroup(
          workspaceId: currentWorkspaceId, groupName: groupName);

      if (response.response != null) {
        DeviceGroup deviceGroup =
            DeviceGroup.fromMap(response.response as Map<String, dynamic>);
        // _deviceGroupsKeys.insert(0, GlobalKey());

        await updateDeviceGroup(
            groupName: groupName, deviceGroupId: deviceGroup.id, statusId: 1);

        await AppModel().devicesGroups.getDevicesGroupsByWorkspaceId();
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
  }

  Future<DeviceGroup?> updateDeviceGroup({
    int? statusId,
    required String groupName,
    required int? deviceGroupId,
  }) async {
    DeviceGroup? deviceGroup;

    UsersResponse<Map> response = await _api.devicesGroups.updateDeviceGroup(
      groupName: groupName,
      deviceGroupId: deviceGroupId,
      statusId: statusId,
    );
    // If response have a data.
    if (response.response != null) {
      deviceGroup =
          DeviceGroup.fromMap(response.response as Map<String, dynamic>);

      for (int index = 0;
          index < (devicesGroupsStream.stream.value ?? []).length;
          index++) {
        if (devicesGroupsStream.stream.value?[index]!.id == deviceGroupId) {
          List<DeviceGroup?> deviceGroups =
              devicesGroupsStream.stream.value ?? [];
          deviceGroups[index] = deviceGroup;
          devicesGroupsStream.sink.add(deviceGroups);
          break;
        }
      }
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return deviceGroup;
  }

  Future<void> changeStatus({
    required int statusId,
    required int? deviceGroupId,
  }) async {
    List<DeviceGroup?> groups = devicesGroupsStream.stream.value ?? [];
    for (int index = 0;
        index < (devicesGroupsStream.stream.value ?? []).length;
        index++) {
      if (groups[index]!.id == deviceGroupId) {
        List<int?> deviceIdentifiers = [];
        for (var device in groups[index]!.devices) {
          deviceIdentifiers.add(device?.id as int?);
        }
        List<Device?> devices = AppModel().devices.devicesStream.value ?? [];
        for (var item in devices) {
          if (deviceIdentifiers.contains(item!.id)) {
            int deviceIndex = devices.indexOf(item);
            devices[deviceIndex] = item?.copyWith(
              deviceStatus: DeviceStatus(
                id: statusId,
                statusName: item.deviceStatus!.statusName,
                location: item.deviceStatus!.location,
              ),
            );
          }
        }

        AppModel().devices.devicesStream.sink.add(devices);
        break;
      }
    }
    UsersResponse<bool> response = await _api.devicesGroups.changeStatus(
      deviceGroupId: deviceGroupId,
      statusId: statusId,
    );

    if (response.error?.message != null) {
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> reorderDeviceGroup({
    List<Map<String, int?>>? reorderedData,
  }) async {
    UsersResponse<bool> operationIsSucceeded = await _api.devicesGroups
        .reorderDeviceGroups(reorderedData: reorderedData);

    if (operationIsSucceeded.error?.message != null) {
      Dialogs().showMessage(title: operationIsSucceeded.error!.message);
      getDevicesGroupsByWorkspaceId();
    }
  }

  Future<void> deleteDeviceGroup({
    required int? deviceGroupId,
  }) async {
    UsersResponse<bool> response = await _api.devicesGroups.deleteDeviceGroup(
      deviceGroupId: deviceGroupId,
    );
    // If response have a data.
    if (response.response!) {
      for (int index = 0;
          index < (devicesGroupsStream.stream.value ?? []).length;
          index++) {
        if (devicesGroupsStream.stream.value?[index]!.id == deviceGroupId) {
          List<DeviceGroup?> deviceGroups =
              devicesGroupsStream.stream.value ?? [];
          deviceGroups.removeAt(index);
          // _deviceGroupsKeys.removeAt(index);
          devicesGroupsStream.sink.add(deviceGroups);
          break;
        }
      }
    }
  }
}
