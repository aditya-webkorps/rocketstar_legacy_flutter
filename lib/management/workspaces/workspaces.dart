import 'dart:io';
import 'dart:async';

import 'package:boldcast_v3/model/OAuth_connection_item.dart';
import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:flutter/material.dart';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/users/users.dart' show UsersResponse;
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/OAuth_connection.dart';
import 'package:boldcast_v3/model/user_basic.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';
import 'package:boldcast_v3/model/workspace.dart';

/// Contains actions specific for `Workspaces`.
/// `Workspaces` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Workspaces {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();
  List<Workspace?> _workspaces = [];
  Workspace? _selectedWorkspace;

  static int? selectedWorkspaceId;

  // Stream will provide the workspaces list.
  final BehaviorSubject<List<Workspace?>?> workspacesStream =
      BehaviorSubject<List<Workspace?>?>();

  // Stream will provide the OAuth connections.
  final BehaviorSubject<OAuthConnection?> connections =
      BehaviorSubject<OAuthConnection?>();

  // Stream will provide the OAuth connections.
  final BehaviorSubject<List<OAuthConnectionItem?>?> oauthConnections =
      BehaviorSubject<List<OAuthConnectionItem?>?>();

  // Stream will provide the workspace permissions.
  final BehaviorSubject<Map<String, WorkspacePermission?>?> permissionsStream =
      BehaviorSubject<Map<String, WorkspacePermission?>?>();

  List<Workspace?> get workspaces => _workspaces;
  Workspace? get selectedWorkspace => _selectedWorkspace;

  Future<List<Workspace?>> getWorkspaces({
    bool firstAddAnEmptyStream = true,
  }) async {
    // If adding empty stream is enable.
    if (firstAddAnEmptyStream) {
      // Add empty stream.
      workspacesStream.sink.add(null);
    }

    // Get workspaces.
    UsersResponse<List> response =
        await _boldCastAPI.workspaces.getWorkspaces();

    // If workspaces list is exists.
    if (response.response != null) {
      // Convert data.
      List<Workspace> workspaceList =
          List.generate(response.response!.length, (int index) {
        return Workspace.fromMap(response.response![index]);
      });

      SharedPreferences prefs = await SharedPreferences.getInstance();

      int? selectedId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

      for (Workspace workspace in workspaceList) {
        if (workspace.id == selectedId) {
          selectedWorkspaceId = workspace.id as int?;
          _selectedWorkspace = workspace;
          break;
        }
      }

      // Add workspaces to stream.
      workspacesStream.sink.add(workspaceList);

      _workspaces = workspaceList;
    }
    // Check workspace error.
    if (response.error != null && response.error!.message != null) {
      debugPrint('workspace error - ${response.error!.message}');
    }

    return _workspaces;
  }

  Future<Workspace?> getSelectedWorkspace() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    int? selectedId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    for (Workspace? workspace in workspaces) {
      if (workspace?.id == selectedId) {
        selectedWorkspaceId = workspace?.id as int?;
        _selectedWorkspace = workspace;
        workspacesStream.sink.add(workspaces);
        return workspace;
      }
    }
    return null;
  }

  Future<List<Workspace?>?> getWorkspacesWithAccountId({
    required num id,
  }) async {
    // Get workspaces.
    UsersResponse<List> response =
        await _boldCastAPI.workspaces.getWorkspacesWithAccountId(id: id);

    // If workspaces list is exists.
    if (response.response != null) {
      // Convert data.
      List<Workspace> workspaceList =
          List.generate(response.response!.length, (int index) {
        // Map data convert to model.
        return Workspace.fromMap(response.response![index]);
      });

      _workspaces = workspaceList;
    }
    return _workspaces;
  }

  Future<Workspace?> updateWorkspace({
    required num? workspaceId,
    required Map<String, String> data,
  }) async {
    Workspace? _workspace;
    // Update workspace.
    UsersResponse<Map> response = await _boldCastAPI.workspaces.updateWorkspace(
      data: data,
      workspaceId: workspaceId,
    );

    // If workspace is exists.
    if (response.response != null) {
      // Convert data.
      _workspace = Workspace.fromMap(response.response as Map<String, dynamic>);
      await getWorkspaces();
    }
    return _workspace;
  }

  Future<Workspace?> deleteWorkspace({
    required num? workspaceId,
  }) async {
    // Workspace object.
    Workspace? _workspace;

    // Delete workspace.
    UsersResponse<bool> response =
        await _boldCastAPI.workspaces.deleteWorkspace(workspaceId: workspaceId);

    // Check error.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    } else if (response.response!) {
      await getWorkspaces();
    }
    return _workspace;
  }

  Future<Workspace?> addWorkspace({
    required String workspaceName,
    required num? accountId,
    required UserBasicWithGroup? member,
  }) async {
    // Workspace object.
    Workspace? _workspace;

    // Delete workspace.
    UsersResponse<Map> response = await _boldCastAPI.workspaces.addWorkspace(
        workspaceName: workspaceName, accountId: accountId, member: member);

    // If workspace is exists.
    if (response.response != null) {
      // Convert data.
      _workspace = Workspace.fromMap(response.response as Map<String, dynamic>);

      // Fetch workspaces..
      await getWorkspaces();
    }
    return _workspace;
  }

  Future<List<UserBasic>> getWorkspaceMembers({
    required num? workspaceId,
  }) async {
    // Workspace object.
    List<UserBasic> users = [];

    // Get members.
    UsersResponse<List> response = await _boldCastAPI.workspaces
        .getWorkspaceMembers(workspaceId: workspaceId);

    // If workspace is exists.
    if (response.response != null) {
      // Convert data.
      response.response?.forEach((user) {
        UserBasic _userBasic = UserBasic.fromMap(user);
        users.add(_userBasic);
      });
    }
    // Check error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return users;
  }

  Future<OAuthConnection?> getConnections({
    String? workspaceId,
  }) async {
    // Connection object.
    OAuthConnection? oauthConnection;

    if (workspaceId == null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID).toString();
    }
    // Get members.
    UsersResponse<List> response =
        await _boldCastAPI.workspaces.getConnections(workspaceId: workspaceId);

    // If workspace is exists.
    if (response.response != null) {
      // Convert data.
      oauthConnection = OAuthConnection.fromList(response.response!);

      if (response.response is List) {
        List<OAuthConnectionItem?> _oauthConnections = [];

        for (var item in response.response!) {
          if (item is Map) {
            _oauthConnections.add(OAuthConnectionItem.fromMap(item));
          }
        }
        oauthConnections.sink.add([]);
        oauthConnections.sink.add(_oauthConnections);
      }

      connections.sink.add(oauthConnection);
    }
    // Check error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return oauthConnection;
  }

  Future<Map<String?, WorkspacePermission?>> getPermissions({
    String? workspaceId,
  }) async {
    // Permission object.
    Map<String, WorkspacePermission> _permissions = {};

    if (workspaceId == null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID).toString();
    }
    // Get members.
    UsersResponse<Map> response =
        await _boldCastAPI.workspaces.getPermissions(workspaceId: workspaceId);

    // If workspace is exists.
    if (response.response != null && response.response is Map) {
      // Iterate and make models.
      response.response!.forEach((key, item) {
        WorkspacePermission _item = WorkspacePermission.fromMap(item);
        switch (key) {
          case 'Channels':
            _permissions[AppRoutes.playlists] = _item;
            break;
          case 'Content':
            _permissions[AppRoutes.content] = _item;
            break;
          case 'Devices':
            _permissions[AppRoutes.players] = _item;
            break;
          case 'Recipients':
            _permissions[AppRoutes.recipients] = _item;
            break;
          case 'Schedules':
            _permissions[AppRoutes.schedules] = _item;
            break;
          case 'Notifications':
            _permissions[AppRoutes.streams] = _item;
            break;
        }
      });

      // Update srream.
      permissionsStream.sink.add({});
      permissionsStream.sink.add(_permissions);
    }
    // Check error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return _permissions;
  }

  Future addMember({
    required Map data,
    required num? workspaceId,
  }) async {
    UsersResponse<bool> memberHasBeenAdded =
        await _boldCastAPI.workspaces.addMember(
      workspaceId: workspaceId,
      data: data,
    );

    if (memberHasBeenAdded.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: memberHasBeenAdded.error!.message);
    }
    return;
  }

  Future removeMember({
    required num? memberId,
    required num? workspaceId,
  }) async {
    UsersResponse<bool> memberHasBeenAdded =
        await _boldCastAPI.workspaces.removeMember(
      workspaceId: workspaceId,
      memberId: memberId,
    );

    if (memberHasBeenAdded.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: memberHasBeenAdded.error!.message);
    }
    return;
  }

  Future updateWorkspaceLogo({
    required Workspace? workspace,
    required File? file,
  }) async {
    if (file == null) {
      return;
    }

    // Update workspace.
    UsersResponse<bool> response =
        await _boldCastAPI.workspaces.updateWorkspaceLogo(
      file: file,
      workspaceId: workspace!.id,
    );

    DefaultCacheManager().removeFile(
        '${BoldcastUrls().workspacesUrl}${workspace.id}${BoldcastUrls().logo}');

    // Check error.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return;
  }
}
