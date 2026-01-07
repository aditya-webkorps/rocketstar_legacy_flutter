import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/notification/notification.dart';

class RecipientGroup {
  int? id;
  String? groupName;
  DateTime? createdTimestamp;
  DateTime? modifiedTimestamp;
  Location? workspace;
  Location? playlist;
  List<Location>? notifications;
  bool? isLocked;
  List? tags;

  RecipientGroup({
    this.id,
    this.groupName,
    this.createdTimestamp,
    this.workspace,
    this.playlist,
    this.isLocked,
    this.tags,
    this.notifications,
    this.modifiedTimestamp,
  });

  /// Creates RecipientGroup object from given Map object
  RecipientGroup.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    createdTimestamp =
        DateTime.fromMillisecondsSinceEpoch(map['createdTimestamp'].toInt());
    modifiedTimestamp =
        DateTime.fromMillisecondsSinceEpoch(map['modifiedTimestamp'].toInt());
    workspace = Location.fromMap(map['workspace']);
    notifications = <Location>[];
    if (map['notifications'] != null) {
      for (var item in map['notifications']) {
        notifications!.add(Location.fromMap(item));
      }
    }
    isLocked = map['isLocked'];
    groupName = map['groupName'];
    tags = map['tags'];
    if (map['playlist'] != null) {
      playlist = Location.fromMap(map['playlist']);
    }
  }
  RecipientGroup copyWith({
    String? groupName,
    DateTime? createdTimestamp,
    DateTime? modifiedTimestamp,
    Location? workspace,
    Location? playlist,
    Notification? notifications,
    bool? isLocked,
    List<String>? tags,
  }) {
    return RecipientGroup(
      id: this.id,
      groupName: groupName ?? this.groupName,
      createdTimestamp: createdTimestamp ?? this.createdTimestamp,
      modifiedTimestamp: modifiedTimestamp ?? this.modifiedTimestamp,
      notifications: notifications as List<Location>? ?? this.notifications,
      isLocked: isLocked ?? this.isLocked,
      tags: tags ?? this.tags,
      playlist: playlist ?? this.playlist,
      workspace: workspace ?? this.workspace,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.groupName != null) data['groupName'] = this.groupName;
    if (this.playlist != null) data['playlist'] = this.playlist;
    if (this.createdTimestamp != null)
      data['createdTimestamp'] = this.createdTimestamp;
    if (this.modifiedTimestamp != null)
      data['modifiedTimestamp'] = this.modifiedTimestamp;
    if (this.workspace != null) data['workspace'] = this.workspace;
    if (this.isLocked != null) data['isLocked'] = this.isLocked;
    if (this.tags != null) data['tags'] = this.tags;
    if (this.notifications != null) data['notifications'] = this.notifications;

    return data;
  }
}
