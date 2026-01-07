import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/device.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contains actions specific for `Player`.
/// `Player` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Player {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();

  BehaviorSubject<Map<String?, List<Device>?>> playersStatusStream =
      BehaviorSubject<Map<String?, List<Device>?>>();

  // Clear virtual device session.
  Future<void> clearVirtualDeviceSession({
    required String? virtualDeviceKey,
  }) async {
    await _api.player
        .clearVirtualDeviceSession(virtualDeviceKey: virtualDeviceKey);
  }

  Future<List<Device>> getPlayerStatusByWorkspaceId({
    num? workspaceId,
  }) async {
    String? _workspaceId;

    List<Device> _devices = [];

    if (workspaceId != null) _workspaceId = workspaceId.toString();

    if (_workspaceId == null) {
      SharedPreferences _prefs = await SharedPreferences.getInstance();

      int? storedWorkspaceId = _prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

      if (storedWorkspaceId != null)
        _workspaceId = storedWorkspaceId.toString();
    }

    // Get account.
    UsersResponse<List>? response = await _api.player
        .getPlayerStatusByWorkspaceId(workspaceId: _workspaceId);

    Map<String?, List<Device>?> _coordinates = {};
    // If response is not null.
    if (response.response?.isNotEmpty ?? false) {
      // Get Devices
      for (var item in response.response ?? []) {
        Device _device = Device.fromMap(item);
        _devices.add(_device);
        _coordinates[_device.latlng.toString()] ??= [];
        _coordinates[_device.latlng.toString()]?.add(_device);
      }
    }
    // If response have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    playersStatusStream.sink.add(_coordinates);
    return _devices;
  }
}
