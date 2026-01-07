import 'dart:async';

import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/notification/notification.dart' as model;

class RecipientsGroups {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();

  /// Object for RecipientGroup data.
  /// Key is `recipient_group_id`, value is `RecipientGroup`
  Map<int?, RecipientGroup?> _recipientGroups = {};
  Map<int?, RecipientGroup?> get recipientGroups => _recipientGroups;

  RecipientGroup? _selectedRecipientGroup;
  RecipientGroup? get selectedRecipientGroup => _selectedRecipientGroup;

  final BehaviorSubject<Map<int?, RecipientGroup?>> recipientsGroupsStream =
      BehaviorSubject<Map<int?, RecipientGroup?>>();
  final BehaviorSubject<Map<int?, List<model.Notification?>>>
      groupNotificationsStream =
      BehaviorSubject<Map<int?, List<model.Notification?>>>();

  ///
  /// [getGroupNotification] for getting `RecipientGroup` notifications in API.
  ///
  /// Function gets an argumenet:
  /// `` `int` `groupId`.
  ///
  /// When respone has data, function creates data model in type
  /// `List<>Notification` and update `groupNotificationsStream`.
  ///
  /// Function returns notifications list as type `List<Notification>`,
  /// where `key` is `recipient_group_id`, value is data model.
  ///
  Future<List<model.Notification>> getGroupNotification({
    required int? groupId,
  }) async {
    // notifications list.
    List<model.Notification> _notifications = [];

    if (groupId == null) return [];

    // Get playlists bu workspace id.
    UsersResponse<List> response =
        await _api.recipientsGroups.getGroupsNotifications(groupId: groupId);

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((data) {
        // Object convert to RecipientGroup model.
        model.Notification _notification = model.Notification.fromMap(data);

        _notifications.add(_notification);
      });

      Map<int, List<model.Notification>> _streamValue =
          Map.from(groupNotificationsStream.value ?? {});
      _streamValue[groupId] = _notifications;

      // Update notifications stream.
      groupNotificationsStream.add(_streamValue);
    }

    return _notifications;
  }

  ///
  /// [getRecipientsGroups] for getting `RecipientGroup`s in API.
  ///
  /// Function gets an argumenet:
  /// `String` `workspaceId`.
  ///
  /// If there is no argument, the function gets the
  /// `workpace_id` from the local storage
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientGroup] and update `recipientsGroupsStream`
  /// and `recipientGroups` getter.
  ///
  /// Function returns notifications list as type `Map<int, RecipientGroup>`,
  /// where `key` is `recipient_group_id`, value is data model.
  ///
  Future<List<RecipientGroup>> getRecipientsGroups({
    String? workspaceId,
  }) async {
    // Playlists.
    List<RecipientGroup> listOfRecipientGroup = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null)
      return listOfRecipientGroup;
    workspaceId ??= currentWorkspaceId.toString();


    // If stored workspace Id is exists
    if (workspaceId != null) {
      // Get playlists bu workspace id.
      UsersResponse<List> response = await _api.recipientsGroups
          .getRecipientsGroups(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((data) {
          // Object convert to RecipientGroup model.
          RecipientGroup recipientGroup = RecipientGroup.fromMap(data);

          _recipientGroups[recipientGroup.id] = recipientGroup;

          // Each listOfRecipientGroup add to recipientGroup.
          listOfRecipientGroup.add(recipientGroup);
        });

        recipientsGroupsStream.sink.add(_recipientGroups);
      }
    } else {
      // Show dialog.
      Dialogs().showMessage(
        title: AppLocalizations().pleaserSelectWorkspace,
      );
    }
    return listOfRecipientGroup;
  }

  ///
  /// [deleteRecipientGroup] for deleting `RecipientGroup` from API.
  ///
  /// Function gets an argumenet:
  ///  `@required` `int` `recipientGroupId`,
  ///
  /// Function calls `API` and update stream set changed values.
  /// When response is successfully, change local streams for UI updating.
  ///
  /// Function returns changed group as type `RecipientGroup`.
  ///
  Future<RecipientGroup?> deleteRecipientGroup({
    required int? recipientGroupId,
  }) async {
    // New Group.
    RecipientGroup? _newGroup;

    // API call.
    UsersResponse<Map> _data = await _api.recipientsGroups.deleteRecipientGroup(
      recipientGroupId: recipientGroupId,
    );

    // If response has data.
    if (_data.response?.isNotEmpty != null) {
      // Remove group in groups list.
      recipientGroups.remove(recipientGroupId);

      // Update stream.
      recipientsGroupsStream.sink.add(recipientGroups);
    }
    // If response has error message.
    else if (_data.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: _data.error!.message);
    }
    return _newGroup;
  }

  ///
  /// [addRecipientGroup] for adding `RecipientGroup`.
  ///
  /// Function gets an argumenet:
  ///  `String` `groupName`,
  ///  `List<String> ``tags`,
  ///  `int` `playlistId`,
  ///
  /// Function calls `API` and update stream set changed values.
  /// When response is successfully, change local streams for UI updating.
  ///
  /// Function returns changed group as type `RecipientGroup`.
  ///
  Future<RecipientGroup?> addRecipientGroup({
    String? groupName,
    List<String>? tags,
    int? playlistId,
  }) async {
    // New Group.
    RecipientGroup? _newGroup;

    // API call.
    UsersResponse<Map> _data = await _api.recipientsGroups.addRecipientGroup(
        groupName: groupName,
        tags: tags,
        playlistId: playlistId,
        workspaceId: AppModel().workspaces.selectedWorkspace?.id as int?);

    // If response has data.
    if (_data.response?.isNotEmpty != null) {
      // Convert data to model.
      _newGroup = RecipientGroup.fromMap(_data.response as Map<String, dynamic>);

      // Add created group in groups list.
      recipientGroups[_newGroup.id] = _newGroup;

      // Update stream.
      recipientsGroupsStream.sink.add(recipientGroups);
    }
    // If response has error message.
    else if (_data.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: _data.error?.message);
    }

    return _newGroup;
  }

  ///
  /// [updateRecipientGroup] for updating `RecipientGroup`s in API.
  ///
  /// Function gets an argumenet:
  ///  `@required` `int` `recipientGroupId`,
  ///  `String` `groupName`,
  ///  `List<String> ``tags`,
  ///  `int` `playlistId`,
  ///
  /// Function calls `API` and update stream set changed values.
  /// When response is successfully, change local streams for UI updating.
  ///
  /// Function returns changed group as type `RecipientGroup`.
  ///
  Future<RecipientGroup?> updateRecipientGroup({
    int? recipientGroupId,
    String? groupName,
    List<String>? tags,
    int? playlistId,
  }) async {
    // Change local data.
    recipientGroups[recipientGroupId] =
        recipientGroups[recipientGroupId]!?.copyWith(
      groupName: groupName,
      tags: tags,
      playlist: Location(id: playlistId, location: null),
    );

    // Update Stream.
    recipientsGroupsStream.sink.add(recipientGroups);

    // Call api
    UsersResponse<Map> _data = await _api.recipientsGroups.updateRecipientGroup(
      recipientGroupId: recipientGroupId,
      groupName: groupName,
      tags: tags,
      playlistId: playlistId,
    );

    if (_data.response?.isNotEmpty != null) {
      recipientGroups[recipientGroupId] =
          RecipientGroup.fromMap(_data.response as Map<String, dynamic>);
      recipientsGroupsStream.sink.add(recipientGroups);
    } else if (_data.error?.message != null) {
      Dialogs().showMessage(title: _data.error?.message);
    }

    return recipientGroups[recipientGroupId];
  }

  ///
  /// [lockGroup] for getting `lock` or `unlock` recipientGroup.
  ///
  /// Function gets an argumenet:
  ///   `String` `recipientGroupsId`.
  ///   `bool` `isLocked`.
  ///
  /// Function calls `API` and change lock value,
  /// after then change local streams for UI updating.
  ///
  /// Function is void.
  ///
  Future<void> lockGroup({
    required int? recipientGroupsId,
    required bool isLocked,
  }) async {
    if (AppModel()
        .recipientsGroups
        .recipientGroups
        .containsKey(recipientGroupsId)) {
      AppModel().recipientsGroups.recipientGroups[recipientGroupsId] =
          AppModel()
              .recipientsGroups
              .recipientGroups[recipientGroupsId]!
              ?.copyWith(isLocked: isLocked);
    }

    recipientsGroupsStream.sink
        .add(AppModel().recipientsGroups.recipientGroups);

    UsersResponse<Map> response =
        await _api.recipientsGroups.lockRecipientGroups(
      recipientGroupId: recipientGroupsId,
    );

    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  void setRecipientGroup({required RecipientGroup? group}) {
    this._selectedRecipientGroup = group;
  }
}
