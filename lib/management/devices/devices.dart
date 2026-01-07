import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/device_orientation.dart';
import 'package:boldcast_v3/model/device_status.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contains actions specific for `Devices`.
/// `Devices` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Devices {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();
  final BehaviorSubject<List<Device?>?> devicesStream =
      BehaviorSubject<List<Device?>?>();

  Future<List<Device?>> getDevicesByWorkspaceId({String? workspaceId}) async {
    // Devices.
    List<Device?> devices = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null) return devices;
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get devices bu workspace id.
      UsersResponse<List> response =
          await _api.devices.getDevicesByWorkspaceId(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((_device) {
          // Object convert to Device model.
          Device device = Device.fromMap(_device);

          // Each device add to devices.
          devices.add(device);
        });
        devices
            .sort((a, b) => a!.positionNumber!.compareTo(b!.positionNumber!));
        if (currentWorkspaceId.toString() == workspaceId) {
          devicesStream.sink.add(devices);
        }
      }
    } else {
      // Show message.
      Dialogs().showMessage(title: AppLocalizations().pleaserSelectWorkspace);
    }
    return devices;
  }

  Future<void> assignSchedule({required Device device}) async {
    List<Map<String, int?>> schedules = [];
    device.assignedSchedules!.forEach((_schedule) {
      if (_schedule.id is int) schedules.add({'id': (_schedule.id as int)});
    });

    // Delete schedule.
    UsersResponse<bool> response = await _api.devices
        .assignSchedule(deviceId: device.id, schedules: schedules);

    if (response.response!) {
      List<Device?>? _devices = devicesStream.stream.value ?? [];
      for (Device? _device in _devices) {
        if (_device!.id == device.id) {
          _devices.remove(_device);
          _devices.add(device);
          break;
        }
      }

      // Changed stream.
      devicesStream.sink.add(_devices);
      AppModel().schedules.updateStream();
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);

      // Get device in API.
      getDevice(deviceId: device.id);
    }
  }

  Future<Device?> getDevice({int? deviceId}) async {
    // Devices.
    List<Device?>? devices = [];

    // Updated device object.
    Device? device;

    // Get devices bu workspace id.
    UsersResponse<Map> response =
        await _api.devices.getDevice(deviceId: deviceId);

    // If response have a data.
    if (response.response != null) {
      device = Device.fromMap(response.response as Map<String, dynamic>);
      devices = devicesStream.value?.map((_device) {
        if (_device!.id == deviceId) return device;
        return _device;
      }).toList();
      devices?.sort((a, b) => a!.positionNumber!.compareTo(b!.positionNumber!));
      devicesStream.sink.add([]);
      devicesStream.sink.add(devices);
      AppModel().schedules.updateStream();
    }

    return device;
  }

  Future<void> lockDevice({
    int? deviceId,
    bool? isLocked,
  }) async {
    List<Device?> devices = AppModel().devices.devicesStream.value ?? [];
    for (Device? _device in devices) {
      if (_device!.id == deviceId) {
        int index = devices.indexOf(_device);
        devices[index] = _device?.copyWith(isLocked: isLocked);
        break;
      }
    }
    devicesStream.sink.add(devices);
    UsersResponse<Map> response = await _api.devices.lockDevice(
      deviceId: deviceId,
    );

    if (response.error?.message != null) {
      Dialogs().showMessage(title: response.error?.message);

      // Get device in API.
      getDevice(deviceId: deviceId);
    }
  }

  Future<UsersResponse<Map>?> createDevice({
    required String deviceName,
    required String? code,
    int? workspaceId,
    int? deviceGroupId,
    int? playlistId,
    int? typeId,
    List? sources,
    List schedules = const [],
    File? image,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    UsersResponse<Map>? response;

    // If stored workspace Id is exists
    if (currentWorkspaceId != null) {
      response = await _api.devices.createDevice(
        workspaceId: currentWorkspaceId,
        code: code,
        deviceName: deviceName,
        deviceGroupId: deviceGroupId,
        playlistId: playlistId,
        typeId: typeId,
        sources: sources,
        schedules: schedules,
      );

      if (response.response != null) {
        final Device device =
            Device.fromMap(response.response as Map<String, dynamic>);
        devicesStream.sink.add(devicesStream.value?..add(device));
        // await Future.wait([
        await AppModel().devicesGroups.getDevicesGroupsByWorkspaceId();
        //  await AppModel().devices.getDevicesByWorkspaceId();
        await changeDeviceImage(deviceId: device.id, image: image);
        // ]);
        // await AppModel().devices.getDevicesByWorkspaceId();
        // AppModel().devicesGroups.devicesGroupsStream.sink.add(
        //     AppModel().devicesGroups.devicesGroupsStream.value ??
        //         []);
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return response;
  }

  Future<Device?> updateDevice({
    required int? deviceId,
    String? deviceName,
    String? timezoneKey,
    bool? notificationsEnabled,
    int? deviceOrientation,
    int? statusId,
    int? groupId,
    bool updateStream = true,
    bool? isLocked,
    int? playlistId,
    List? sources,
  }) async {
    Device? device;

    List<Device?> devices = AppModel().devices.devicesStream.value ?? [];
    for (Device? _device in devices) {
      if (_device!.id == deviceId) {
        int index = devices.indexOf(_device);
        device = _device?.copyWith(
          isLocked: isLocked ?? _device.isLocked,
          deviceName: deviceName ?? _device.deviceName,
          timezoneKey: timezoneKey ?? _device.timezoneKey,
          playlist: Location(id: playlistId, location: playlistId.toString()),
          notificationsEnabled:
              notificationsEnabled ?? _device.notificationsEnabled,
          deviceOrientation: DeviceOrientation(
            id: deviceOrientation ?? _device.deviceOrientation!.id,
          ),
          deviceStatus: DeviceStatus(id: statusId ?? _device.deviceStatus!.id),
          sources: sources,
        );
        devices[index] = device;
        if (updateStream) devicesStream.sink.add(devices);

        if (playlistId != null && _device.playlist?.id != playlistId) {
          AppModel().schedules.updateStream();
        }
        break;
      }
    }

    UsersResponse<Map> response = await _api.devices.updateDevice(
      deviceId: deviceId,
      deviceName: deviceName,
      timezoneKey: timezoneKey,
      notificationsEnabled: notificationsEnabled,
      deviceOrientation: deviceOrientation,
      statusId: statusId,
      isLocked: isLocked,
      playlistId: playlistId,
      groupId: groupId,
      sources: sources,
    );

    if (response.response?.isNotEmpty ?? false) {
      device = Device.fromMap(response.response as Map<String, dynamic>);

      List<Device?> _devices = AppModel().devices.devicesStream.value ?? [];
      for (int index = 0; index < _devices.length; index++) {
        if (_devices[index]!.id == deviceId) {
          devices[index] = device;
          devicesStream.sink.add(_devices);
          break;
        }
      }
    } else if (response.error?.message != null) {
      Dialogs().showMessage(title: response.error!.message);
      await getDevice(deviceId: deviceId);
    }
    AppModel().schedules.updateStream();

    return device;
  }

  Future<Device?> updateDeviceGroup({
    required int? deviceId,
    int? groupId,
    bool updateStream = true,
    required bool isLocked,
  }) async {
    if (isLocked) return null;
    UsersResponse<Map<dynamic, dynamic>> response = await _api.devices
        .updateDevice(deviceId: deviceId, isLocked: isLocked, groupId: groupId);
    Device? updatedDevice;
    if (response.response?.isNotEmpty ?? false) {
      // if (response.response == null || !updateStream) return;
      updatedDevice = Device.fromMap(response.response as Map<String, dynamic>);

      List<Device?> devices = AppModel().devices.devicesStream.value ?? [];
      if (updateStream) {
        for (int index = 0; index < devices.length; index++) {
          if (devices[index]!.id == deviceId) {
            devices[index] = updatedDevice;

            devicesStream.sink.add(devices);
            break;
          }
        }
      }
    } else if (response.error?.message != null) {
      Dialogs().showMessage(title: response.error!.message);

      // When has error, get last modified data in API.
      getDevice(deviceId: deviceId);
      AppModel().devicesGroups.getDevicesGroupsByWorkspaceId();
    }

    return updatedDevice;
  }

  Future<UsersResponse<Map>?> createVirtualDevice({
    required String deviceName,
    int? workspaceId,
    int? deviceGroupId,
    int? playlistId,
    File? image,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    UsersResponse<Map>? response;

    // If stored workspace Id is exists
    if (currentWorkspaceId != null) {
      response = await _api.devices.createVirtualDevice(
          workspaceId: currentWorkspaceId,
          deviceName: deviceName,
          deviceGroupId: deviceGroupId,
          playlistId: playlistId,
          image: image);

      if (response.response != null) {
        Device device =
            Device.fromMap(response.response as Map<String, dynamic>);

        await Future.wait([
          AppModel().devicesGroups.getDevicesGroupsByWorkspaceId(),
          AppModel().devices.getDevicesByWorkspaceId(),
        ]);
        if (image?.path != null)
          await changeDeviceImage(deviceId: device.id, image: image);
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return response;
  }

  Future<void> changeStatus({
    required int statusId,
    required int deviceId,
  }) async {
    UsersResponse<bool> response = await _api.devicesGroups.changeStatus(
      deviceGroupId: deviceId,
      statusId: statusId,
    );

    // If response have a data.
    if (response.response ?? false) {
      List<Device?> devices = devicesStream.stream.value ?? [];
      for (int index = 0;
          index < (devicesStream.stream.value ?? []).length;
          index++) {
        if (devices[index]!.id == deviceId && !devices[index]!.isLocked!) {
          List<int?> deviceIdentifiers = [];
          Device device = devices[index]!;
          deviceIdentifiers.add(device.id);

          List<Device?> _devices = AppModel().devices.devicesStream.value ?? [];
          for (var item in devices) {
            if (deviceIdentifiers.contains(item!.id)) {
              _devices[index] = item?.copyWith(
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
    } else if (response.error?.message != null) {
      Dialogs().showMessage(title: response.error!.message);
      getDevice(deviceId: deviceId);
    }
  }

  Future<void> reorderDevices({
    List<Map<String, int?>>? reorderedData,
  }) async {
    UsersResponse<bool> response =
        await _api.devices.reorderDevices(reorderedData: reorderedData);

    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  static StreamTransformer devicesStreamSort =
      StreamTransformer<List<Device>, List<Device>>.fromHandlers(
          handleData: (devices, sink) {
    List<Device> sortedData = devices
      ..sort(
        (device1, device2) {
          return device1.createdTimestamp!.compareTo(device2.createdTimestamp!);
        },
      );

    sink.add(sortedData);
  });

  Future<void> deleteDevice({
    required int? deviceId,
  }) async {
    UsersResponse<bool> response =
        await _api.devices.deleteDevice(deviceId: deviceId);
    // If response have a data.
    if (response.response!) {
      for (int index = 0;
          index < (devicesStream.stream.value ?? []).length;
          index++) {
        if (devicesStream.stream.value?[index]!.id == deviceId) {
          List<Device?> deviceGroups = devicesStream.stream.value ?? [];
          deviceGroups.removeAt(index);
          devicesStream.sink.add(deviceGroups);
          break;
        }
      }
    }
  }

  Future<void> changeDeviceImage({
    required int? deviceId,
    required File? image,
  }) async {
    UsersResponse<bool> response =
        await _api.devices.changeDeviceImage(deviceId: deviceId, image: image);
    if (response.response ?? false) await getDevice(deviceId: deviceId);
  }
}
