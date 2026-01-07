import 'dart:async';

import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/notification/notification.dart' as model;
import 'package:boldcast_v3/model/notification/notification_display_type.dart';
import 'package:boldcast_v3/model/notification/notification_read_confirmation.dart';
import 'package:boldcast_v3/model/notification/notification_type.dart';
import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';

class Notifications {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();

  /// Object for RecipientGroup data.
  /// Key is `recipient_group_id`, value is `RecipientGroup`
  Map<int?, model.Notification?> _notifications = {};
  Map<int?, model.Notification?> get notifications => _notifications;

  /// Object for `NotificationDisplayType`s data.
  /// Key is `display_type_id`, value is `NotificationDisplayType`
  Map<int?, NotificationDisplayType?> _displayTypes = {};
  Map<int?, NotificationDisplayType?> get displayTypes => _displayTypes;

  /// Object for `NotificationType`s data.
  /// Key is `type_id`, value is `NotificationType`
  Map<int?, NotificationType?> _notificationTypes = {};
  Map<int?, NotificationType?> get notificationTypes => _notificationTypes;

  /// Object for `NotificationReadConfirmation`s data.
  /// Key is `notification_id`, value is `List<NotificationReadConfirmation>`
  Map<int?, List<NotificationReadConfirmation?>> _notificationsRecords = {};
  Map<int?, List<NotificationReadConfirmation?>> get notificationsRecords =>
      _notificationsRecords;

  model.Notification? selectedNotification;

  int? get selectedNotificationId => selectedNotification?.id;

  final BehaviorSubject<Map<int?, NotificationType?>> notificationTypesStream =
      BehaviorSubject<Map<int?, NotificationType?>>();

  final BehaviorSubject<Map<int?, model.Notification?>> notificationsStream =
      BehaviorSubject<Map<int?, model.Notification?>>();

  final BehaviorSubject<Map<int?, NotificationDisplayType?>>
      displayTypesStream =
      BehaviorSubject<Map<int?, NotificationDisplayType?>>();
  final BehaviorSubject<Map<int?, List<NotificationReadConfirmation?>>>
      notificationsRecordsStream =
      BehaviorSubject<Map<int?, List<NotificationReadConfirmation?>>>();

  void setSelectedNotification(
    model.Notification? item, {
    bool addNewObject = false,
  }) {
    if (!addNewObject) {
      selectedNotification = item?.copyWith();
    } else {
      selectedNotification = model.Notification(
          displayType: NotificationDisplayType(),
          notificationType: NotificationType(),
          tags: []);
    }
  }

  ///
  /// [lockGroup] for getting `lock` or `unlock` recipientGroup.
  ///
  /// Function gets an argumenet:
  /// `@required` `String` `recipientGroupsId`.
  /// `@required` `bool` `isLocked`.
  ///
  /// Function calls `API` and change lock value,
  /// after then change local streams for UI updating.
  ///
  /// Function is void.
  ///
  Future<void> lock({
    required int? notificationId,
    required bool isLocked,
  }) async {
    if (AppModel().notifications.notifications.containsKey(notificationId)) {
      // Change local value.
      notifications[notificationId] = AppModel()
          .notifications
          .notifications[notificationId]!
          ?.copyWith(isLocked: isLocked);

      // update stream.
      notificationsStream.sink.add(notifications);
    }

    UsersResponse<Map> response =
        await _api.notifications.lock(notificationId: notificationId);

    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);

      // Get notification.
      getNotification(notificationId: notificationId);
    }
  }

  ///
  /// Function for getting `Notification` in API.
  ///
  /// Function gets an argument:
  /// `@required` `String` `notificationId`.
  ///
  /// When respone has data, function creates data model in type
  /// [model.Notification] and update `notificationsStream`
  /// and `notifications` getter.
  ///
  /// Function returns updated notification  as type `Notification`.
  ///
  Future<model.Notification?> getNotification({
    required int? notificationId,
  }) async {
    model.Notification? notification;

    // If notificationId is not null.
    if (notificationId != null) {
      // Get playlists bu workspace id.
      UsersResponse<Map> response = await _api.notifications
          .getNotification(notificationId: notificationId);

      // If response have a data.
      if (response.response != null) {
        // Convert map to model.
        notification = model.Notification.fromMap(
            response.response as Map<String, dynamic>);

        // Change value.
        _notifications[notification.id] = notification;

        // Update stream.
        notificationsStream.sink.add({}..addAll(_notifications));
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return notification;
  }

  ///
  /// Function for edit `Notification` in API.
  ///
  /// Function gets an argument:
  /// `@required` ` model.Notification` `notification`.
  ///
  /// When respone has data, function creates data model in type
  /// [model.Notification] and update `notificationsStream`
  /// and `notifications` getter.
  ///
  /// Function returns updated notification  as type `Notification`.
  ///
  Future<model.Notification> editNotification({
    required Map properties,
  }) async {
    model.Notification notification = selectedNotification!;

    Map _data = notification.getMapForAPI();
    _data['properties'] = properties;

    // If notificationId is not null.
    if (notification.id != null) {
      // Get playlists bu workspace id.
      UsersResponse<Map> response = await _api.notifications.editNotification(
        notificationId: notification.id,
        notificationObject: _data,
      );

      // If response have a data.
      if (response.response != null) {
        // Convert map to model.
        notification = model.Notification.fromMap(
            response.response as Map<String, dynamic>);

        // Change value.
        _notifications[notification.id] = notification;

        // Update stream.
        notificationsStream.sink.add(_notifications);
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return notification;
  }

  ///
  /// Function for add new `Notification`.
  ///
  /// Function gets an argument:
  /// `@required` ` Map` `properties`.
  ///
  /// When respone has data, function creates data model in type
  /// [model.Notification] and update `notificationsStream`
  /// and `notifications` getter.
  ///
  /// Function returns updated notification  as type `Notification`.
  ///
  Future<model.Notification?> addNotification({
    required Map properties,
  }) async {
    model.Notification? notification;

    // Get playlists bu workspace id.
    UsersResponse<Map> response = await _api.notifications.addNotification(
      notificationObject: properties,
    );

    // If response have a data.
    if (response.response != null) {
      // Convert map to model.
      notification =
          model.Notification.fromMap(response.response as Map<String, dynamic>);

      // Change value.
      _notifications[notification.id] = notification;

      // Update stream.
      notificationsStream.sink.add(_notifications);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return notification;
  }

  ///
  /// Function for getting `List` of `NotificationDisplayType` in API.
  ///
  /// When respone has data, function creates data model in type
  /// [NotificationDisplayType] and update `displayTypesStream`
  /// and `displayTypes` getter.
  ///
  /// Function returns updated notification as type `NotificationDisplayType`.
  ///
  Future<List<NotificationDisplayType>> getDisplayTypes() async {
    List<NotificationDisplayType> types = [];

    // Get displat types in API.
    UsersResponse<List> response = await _api.notifications.getDisplayTypes();

    // If response have a data.
    if (response.response != null) {
      for (var item in response.response!) {
        // Convert map to model.
        NotificationDisplayType _type = NotificationDisplayType.fromMap(item);

        // Change value.
        _displayTypes[_type.id] = _type;

        types.add(_type);
      }

      // Update stream.
      displayTypesStream.sink.add(_displayTypes);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return types;
  }

  ///
  /// Function for getting `List` of `NotificationType` in API.
  ///
  /// When respone has data, function creates data model in type
  /// [NotificationType] and update `notificationTypesStream`
  /// and `notificationTypes` getter.
  ///
  /// Function returns updated notification as type `NotificationType`.
  ///
  Future<List<NotificationType>> getTypes() async {
    List<NotificationType> types = [];

    // Get displat types in API.
    UsersResponse<List> response = await _api.notifications.getTypes();

    // If response have a data.
    if (response.response != null) {
      for (var item in response.response!) {
        // Convert map to model.
        NotificationType _type = NotificationType.fromMap(item);

        // Change value.
        _notificationTypes[_type.id] = _type;

        types.add(_type);
      }

      // Update stream.
      notificationTypesStream.sink.add(_notificationTypes);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return types;
  }

  ///
  /// Function for getting `Notifications` in API.
  ///
  /// Function gets an argument:
  /// `String` `workspaceId`.
  ///
  /// If there is no argument, the function gets the
  /// `workpace_id` from the local storage
  ///
  /// When respone has data, function creates data model in type
  /// [model.Notification] and update `notificationsStream`
  /// and `notifications` getter.
  ///
  /// Function returns notifications list as type `Map<int, model.Notification>`,
  /// where `key` is `notification_id`, value is data model.
  ///
  Future<List<model.Notification>> getNotifications({
    String? workspaceId,
  }) async {
    // Playlists.
    List<model.Notification> listOfNotifications = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null) {
      return listOfNotifications;
    }
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get playlists bu workspace id.
      UsersResponse<List> response =
          await _api.notifications.getNotifications(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((data) {
          // Object convert to RecipientGroup model.
          model.Notification recipientGroup = model.Notification.fromMap(data);

          _notifications[recipientGroup.id] = recipientGroup;

          // Each listOfNotifications add to recipientGroup.
          listOfNotifications.add(recipientGroup);
        });

        // Update stream.
        notificationsStream.sink.add(_notifications);
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return listOfNotifications;
  }

  ///
  /// [deleteRecipientGroup] for deleting `Notification` from API.
  ///
  /// Function gets an argumenet:
  ///  `@required` `int` `notificationId`,
  ///
  /// Function calls `API` and update stream set changed values.
  /// When response is successfully, change local streams for UI updating.
  ///
  /// Function returns deleting status as type `bool`.
  ///
  Future<bool> deleteNotification({
    required int? notificationId,
  }) async {
    bool deleted = false;

    // API call.
    UsersResponse<Map> _data = await _api.notifications.deleteNotification(
      notificationId: notificationId,
    );

    // If response has data.
    if (_data.response?.isNotEmpty != null) {
      // Remove notification in list.
      notifications.remove(notificationId);

      // Update stream.
      notificationsStream.sink.add(notifications);

      // Change mode.
      deleted = true;
    }
    // If response has error message.
    else if (_data.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: _data.error!.message);
    }

    return deleted;
  }

  ///
  /// [resendNotification] for resend Stream to all Recipients.
  ///
  /// Function gets an argumenet:
  /// `@required` `int` `notificationId`,
  ///
  /// Function returns send status as type `bool`.
  ///
  Future<bool> resendNotification({
    required int? notificationId,
  }) async {
    bool _sent = false;

    // API call.
    UsersResponse<Map> _data = await _api.notifications.resendNotification(
      notificationId: notificationId,
    );

    // If response has data.
    if (_data.response?.isNotEmpty != null) {
      // Change mode.
      _sent = true;
    }
    // If response has error message.
    else if (_data.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: _data.error!.message);
    }

    return _sent;
  }

  ///
  /// [getNotificationRecords] for getting `Notification` records from API.
  ///
  /// Function gets an argumenet:
  ///  `@required` `int` `notificationId`,
  ///
  /// Function calls `API` and update stream set changed values.
  /// When response is successfully, change local streams for UI updating.
  ///
  /// Function returns `List` of `NotificationReadConfirmation`.
  ///
  Future<List<NotificationReadConfirmation>> getNotificationRecords({
    required int? notificationId,
  }) async {
    List<NotificationReadConfirmation> _listOfRecords = [];

    // API call.
    UsersResponse<List> _data = await _api.notifications.getRecords(
      notificationId: notificationId,
    );

    // If response has data.
    if (_data.response?.isNotEmpty != null) {
      // Get notification records.
      for (var item in _data.response!) {
        _listOfRecords.add(NotificationReadConfirmation.fromMap(item));
      }

      // Change local value.
      notificationsRecords[notificationId] = _listOfRecords;

      // Update stream.
      notificationsRecordsStream.sink.add(notificationsRecords);
    }
    // If response has error message.
    else if (_data.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: _data.error!.message);
    }

    return _listOfRecords;
  }
}
