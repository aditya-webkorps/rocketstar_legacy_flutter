import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/notification/notification_display_type.dart';
import 'package:boldcast_v3/model/notification/notification_priority.dart';
import 'package:boldcast_v3/model/notification/notification_property.dart';
import 'package:boldcast_v3/model/notification/notification_schedule.dart';
import 'package:boldcast_v3/model/notification/notification_type.dart';
import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/model/user_basic.dart';

class Notification {
  int? id;
  String? notificationName;
  DateTime? publishTimestamp;
  DateTime? createdTimestamp;
  DateTime? modifiedTimestamp;
  NotificationType? notificationType;
  NotificationPriority? priority;
  bool? isLocked;
  List? tags;
  List<Location?>? recipientGroups;
  List<RecipientBrief?>? recipients;
  List<NotificationProperty>? properties;
  List<NotificationSchedule>? schedules;
  Location? workspace;
  UserBasic? author;
  NotificationDisplayType? displayType;
  NotificationDeliveryType? deliveryType;

  Notification({
    this.id,
    this.notificationName,
    this.createdTimestamp,
    this.modifiedTimestamp,
    this.publishTimestamp,
    this.workspace,
    this.author,
    this.isLocked = false,
    this.tags = const [],
    this.notificationType,
    this.recipientGroups = const [],
    this.priority,
    this.displayType,
    this.deliveryType,
    this.recipients = const [],
    this.properties = const [],
    this.schedules = const [],
  });

  /// Creates Notification object from given Map object
  Notification.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    if (map['createdTimestamp'] != null)
      createdTimestamp =
          DateTime.fromMillisecondsSinceEpoch(map['createdTimestamp'].toInt());
    if (map['modifiedTimestamp'] != null)
      modifiedTimestamp =
          DateTime.fromMillisecondsSinceEpoch(map['modifiedTimestamp'].toInt());
    if (map['publishTimestamp'] != null)
      publishTimestamp =
          DateTime.fromMillisecondsSinceEpoch(map['publishTimestamp'].toInt());
    workspace = Location.fromMap(map['workspace']);
    notificationType = NotificationType.fromMap(map['notificationType']);
    priority = NotificationPriority.fromMap(map['priority']);
    isLocked = map['isLocked'];
    notificationName = map['notificationName'];
    tags = map['tags'];
    recipientGroups = <Location>[];
    recipients = <RecipientBrief>[];
    properties = <NotificationProperty>[];
    schedules = <NotificationSchedule>[];
    if (map['recipientGroups'] != null) {
      for (var item in map['recipientGroups']) {
        recipientGroups!.add(Location.fromMap(item));
      }
    }
    if (map['recipients'] != null) {
      for (var item in map['recipients']) {
        recipients!.add(RecipientBrief.fromMap(item));
      }
    }
    if (map['properties'] != null) {
      List? _data;
      if (map['properties'] is Map) {
        _data = map['properties']?.values?.toList() ?? [];
      } else if (map['properties'] is List) {
        _data = map['properties'];
      }
      for (var item in _data!) {
        properties!.add(NotificationProperty.fromMap(item));
      }
    }
    if (map['schedules'] != null) {
      for (var item in map['schedules']) {
        schedules!.add(NotificationSchedule.fromMap(item));
      }
    }
    displayType = NotificationDisplayType.fromMap(map['displayType']);
    author = UserBasic.fromMap(map['author']);
    if (schedules!.isNotEmpty) {
      deliveryType = NotificationDeliveryType.Repeating;
    }
    if (publishTimestamp != null) {
      int now = DateTime.now().millisecondsSinceEpoch;

      if (publishTimestamp!.millisecondsSinceEpoch < now) {
        deliveryType = NotificationDeliveryType.Delivered;
      } else {
        deliveryType = NotificationDeliveryType.Scheduled;
      }
    }
  }

  Notification copyWith({
    String? notificationName,
    DateTime? publishTimestamp,
    DateTime? createdTimestamp,
    DateTime? modifiedTimestamp,
    NotificationType? notificationType,
    NotificationPriority? priority,
    bool? isLocked,
    List<String>? tags,
    List<Location>? recipientGroups,
    List<RecipientBrief>? recipients,
    List<NotificationProperty>? properties,
    List<NotificationSchedule>? schedules,
    Location? workspace,
    UserBasic? author,
    NotificationDisplayType? displayType,
  }) {
    Notification notification = Notification(
      id: this.id,
      notificationName: notificationName ?? this.notificationName,
      createdTimestamp: createdTimestamp ?? this.createdTimestamp,
      modifiedTimestamp: modifiedTimestamp ?? this.modifiedTimestamp,
      publishTimestamp: publishTimestamp ?? this.publishTimestamp,
      isLocked: isLocked ?? this.isLocked,
      tags: tags ?? List<String>.from(this.tags ?? []),
      notificationType: notificationType ?? this.notificationType!?.copyWith(),
      workspace: workspace ?? this.workspace,
      schedules:
          schedules ?? List<NotificationSchedule>.from(this.schedules ?? []),
      author: author ?? this.author,
      priority: priority ?? this.priority,
      properties:
          properties ?? List<NotificationProperty>.from(this.properties ?? []),
      displayType: displayType ?? this.displayType,
      recipientGroups:
          recipientGroups ?? List<Location>.from(this.recipientGroups ?? []),
      recipients:
          recipients ?? List<RecipientBrief>.from(this.recipients ?? []),
    );

    NotificationDeliveryType _deliveryType = NotificationDeliveryType.Delivered;

    if (notification.schedules?.isNotEmpty ?? false) {
      _deliveryType = NotificationDeliveryType.Repeating;
    }
    if (notification.publishTimestamp != null) {
      int now = DateTime.now().millisecondsSinceEpoch;

      if (notification.publishTimestamp!.millisecondsSinceEpoch < now) {
        _deliveryType = NotificationDeliveryType.Delivered;
      } else {
        _deliveryType = NotificationDeliveryType.Scheduled;
      }
    }

    notification.deliveryType = _deliveryType;

    return notification;
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.notificationName != null)
      data['notificationName'] = this.notificationName;
    if (this.notificationType != null)
      data['notificationType'] = this.notificationType!.toMap();
    if (this.createdTimestamp != null)
      data['createdTimestamp'] = this.createdTimestamp!.millisecondsSinceEpoch;
    if (this.modifiedTimestamp != null)
      data['modifiedTimestamp'] =
          this.modifiedTimestamp!.millisecondsSinceEpoch;
    if (this.publishTimestamp != null)
      data['publishTimestamp'] = this.publishTimestamp!.millisecondsSinceEpoch;
    if (this.workspace != null) data['workspace'] = this.workspace!.toMap();
    if (this.isLocked != null) data['isLocked'] = this.isLocked;
    if (this.tags != null) data['tags'] = this.tags;
    if (this.author != null) data['author'] = this.author;
    if (this.priority != null) data['priority'] = this.priority!.toMap();
    if (this.properties != null) data['properties'] = this.properties;
    if (this.recipientGroups != null)
      data['recipientGroups'] = this.recipientGroups;
    if (this.recipients != null) data['recipients'] = this.recipients;
    if (this.schedules != null) data['schedules'] = this.schedules;
    if (this.workspace != null) data['workspace'] = this.workspace;
    return data;
  }

  /// Get Map
  Map<String, dynamic> getMapForAPI() {
    final Map<String, dynamic> data = {
      "notificationName": this.notificationName,
      "publishTimestamp": this.publishTimestamp?.millisecondsSinceEpoch,
      "priorityId": this.priority?.id ?? 1,
      "recipientGroups": List.generate(this.recipientGroups!.length,
          (index) => this.recipientGroups![index]!.id),
      "recipients": List.generate(
          this.recipients!.length, (index) => this.recipients![index]!.id),
      "tags": List.generate(this.tags!.length, (index) => this.tags![index]),
      "schedules": List.generate(
        this.schedules?.length ?? 0,
        (index) => {
          "publishTimestamp": this.schedules![index].publishTimestamp,
          "publishDay": this.schedules![index].publishDay,
        },
      ),
      "displayTypeId": this.displayType!.id,
      "notificationTypeId": this.notificationType!.id
    };

    return data;
  }
}
